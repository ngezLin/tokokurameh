package config

import (
	"fmt"
	"log"
	"os"
	"time"

	"kd-api/src/models"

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

	err = db.AutoMigrate(
		&models.Category{},
		&models.Item{},
		&models.Transaction{},
		&models.TransactionItem{},
		&models.User{},
		&models.Attendance{},
		&models.CashSession{},
		&models.InventoryLog{},
		&models.POBill{},
		&models.Image{},
	)
	if err != nil {
		log.Fatal("Failed to migrate database: ", err)
	}

	// Forcibly update users role ENUM to include 'dev' because GORM AutoMigrate doesn't modify existing ENUMs
	db.Exec("ALTER TABLE users MODIFY COLUMN role ENUM('admin','cashier','owner','dev') DEFAULT 'cashier';")

	// CI-only: seed test user (only when SEED_TEST_USER=true)
	SeedTestUser(db)

	DB = db
	fmt.Println("✅ Database connected & migrated successfully")
}
