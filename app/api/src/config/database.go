package config

import (
	"fmt"
	"log"
	"os"
	"time"

	"tokokurameh-api/src/models"

	"gorm.io/driver/mysql"
	"gorm.io/gorm"
)

var DB *gorm.DB
var StartTime time.Time

func ConnectDatabase() {
	StartTime = time.Now()
	user := os.Getenv("DB_USER")
	pass := os.Getenv("DB_PASS")
	host := os.Getenv("DB_HOST")
	port := os.Getenv("DB_PORT")
	name := os.Getenv("DB_NAME")

	dsn := fmt.Sprintf("%s:%s@tcp(%s:%s)/%s?charset=utf8mb4&parseTime=True&loc=Local",
		user, pass, host, port, name)

	db, err := gorm.Open(mysql.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatal("Failed to connect to database: ", err)
	}

	// Retrieve the underlying sql.DB to set connection pool settings
	sqlDB, err := db.DB()
	if err != nil {
		log.Fatal("Failed to get underlying sql.DB: ", err)
	}

	// SetMaxIdleConns sets the maximum number of connections in the idle connection pool.
	sqlDB.SetMaxIdleConns(5)

	// SetMaxOpenConns sets the maximum number of open connections to the database.
	sqlDB.SetMaxOpenConns(25)

	// SetConnMaxLifetime sets the maximum amount of time a connection may be reused.
	sqlDB.SetConnMaxLifetime(30 * time.Minute)

	// SetConnMaxIdleTime sets the maximum amount of time a connection may be idle before being closed.
	sqlDB.SetConnMaxIdleTime(5 * time.Minute)

	// Drop legacy single-column unique indexes that conflict with new composite indexes.
	// GORM AutoMigrate never drops existing indexes, so these would block same-name
	// items/categories/attendances across different stores.
	db.Exec("ALTER TABLE items DROP INDEX IF EXISTS idx_items_name")
	db.Exec("ALTER TABLE items DROP INDEX IF EXISTS uni_items_name")
	db.Exec("ALTER TABLE categories DROP INDEX IF EXISTS idx_categories_name")
	db.Exec("ALTER TABLE categories DROP INDEX IF EXISTS uni_categories_name")
	db.Exec("ALTER TABLE attendances DROP INDEX IF EXISTS unique_user_date")
	db.Exec("ALTER TABLE attendances DROP INDEX IF EXISTS idx_attendances_user_date")

	err = db.AutoMigrate(
		&models.Store{},
		&models.Category{},
		&models.Item{},
		&models.Transaction{},
		&models.TransactionItem{},
		&models.User{},
		&models.Attendance{},
		&models.CashSession{},
		&models.InventoryLog{},
		&models.POBill{},
		&models.POBillItem{},
		&models.Image{},
	)
	if err != nil {
		log.Fatal("Failed to migrate database: ", err)
	}
	if err := migrateStoreActivation(db); err != nil {
		log.Fatal("Failed to migrate store activation: ", err)
	}
	if err := dropObsoleteSubscriptionColumns(db); err != nil {
		log.Fatal("Failed to remove obsolete subscription columns: ", err)
	}
	if err := migrateLegacyImages(db); err != nil {
		log.Fatal("Failed to migrate legacy images: ", err)
	}
	// Recover cashier attribution where old sale inventory logs identify exactly one user.
	if err := db.Exec(`
		UPDATE transactions t
		JOIN (
			SELECT CAST(SUBSTRING(reference_id, 4) AS UNSIGNED) AS transaction_id, MIN(user_id) AS cashier_id
			FROM inventory_logs
			WHERE type = 'sale' AND user_id IS NOT NULL AND reference_id REGEXP '^TX-[0-9]+$'
			GROUP BY reference_id
			HAVING COUNT(DISTINCT user_id) = 1
		) sales ON sales.transaction_id = t.id
		SET t.cashier_id = sales.cashier_id
		WHERE t.cashier_id IS NULL
	`).Error; err != nil {
		log.Fatal("Failed to backfill transaction cashier attribution: ", err)
	}

	// Forcibly update users role ENUM to include 'dev' because GORM AutoMigrate doesn't modify existing ENUMs
	db.Exec("ALTER TABLE users MODIFY COLUMN role ENUM('admin','cashier','owner','dev') DEFAULT 'cashier';")

	// Forcibly update transactions payment_type ENUM to include 'kasbon', 'qris', and 'transfer'
	db.Exec("ALTER TABLE transactions MODIFY COLUMN payment_type ENUM('cash','qris','transfer','debit','credit','kasbon') NULL;")

	// Multi-store migration: ensure default store exists and assign orphaned data
	var defaultStore models.Store
	if err := db.First(&defaultStore).Error; err != nil {
		// No stores exist yet — create the default
		defaultStore = models.Store{Name: "Klampis Depo"}
		db.Create(&defaultStore)
		fmt.Println("🏪 Default store 'Klampis Depo' created")
	}

	// Always backfill unscoped records to the default store (safe to re-run)
	// Internal developer accounts are platform-level and must never be attached
	// to a customer store — otherwise they show up in that store's staff list.
	// Detach any previously backfilled dev accounts first.
	db.Exec("UPDATE users SET store_id = NULL WHERE role = 'dev'")
	db.Exec("UPDATE users SET store_id = ? WHERE (store_id IS NULL OR store_id = 0) AND role <> 'dev'", defaultStore.ID)
	db.Exec("UPDATE items SET store_id = ? WHERE store_id = 0 OR store_id IS NULL", defaultStore.ID)
	db.Exec("UPDATE categories SET store_id = ? WHERE store_id = 0 OR store_id IS NULL", defaultStore.ID)
	db.Exec("UPDATE transactions SET store_id = ? WHERE store_id = 0 OR store_id IS NULL", defaultStore.ID)
	db.Exec("UPDATE cash_sessions SET store_id = ? WHERE store_id = 0 OR store_id IS NULL", defaultStore.ID)
	db.Exec("UPDATE attendances SET store_id = ? WHERE store_id = 0 OR store_id IS NULL", defaultStore.ID)
	db.Exec("UPDATE inventory_logs SET store_id = ? WHERE store_id = 0 OR store_id IS NULL", defaultStore.ID)
	db.Exec("UPDATE po_bills SET store_id = ? WHERE store_id = 0 OR store_id IS NULL", defaultStore.ID)

	// CI-only: seed test user (only when SEED_TEST_USER=true)
	SeedTestUser(db)

	// Seed multi-store demo data (only when SEED_DEMO=true)
	if os.Getenv("SEED_DEMO") == "true" {
		SeedDemoData(db)
	}

	DB = db
	fmt.Println("✅ Database connected & migrated successfully")
}

func migrateStoreActivation(db *gorm.DB) error {
	if !db.Migrator().HasColumn("stores", "is_active") {
		if err := db.Migrator().AddColumn(&models.Store{}, "IsActive"); err != nil {
			return err
		}
	}

	return db.Exec("UPDATE stores SET is_active = TRUE WHERE is_active IS NULL").Error
}

func dropObsoleteSubscriptionColumns(db *gorm.DB) error {
	for _, column := range []string{
		"tier",
		"subscription_status",
		"subscription_expires_at",
		"max_items",
		"billing_cycle",
		"billing_note",
	} {
		if db.Migrator().HasColumn(&models.Store{}, column) {
			if err := db.Migrator().DropColumn(&models.Store{}, column); err != nil {
				return err
			}
		}
	}
	return nil
}
