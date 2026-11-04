package config

import (
	"fmt"
	"os"

	"tokokurameh-api/src/models"

	"golang.org/x/crypto/bcrypt"
	"gorm.io/gorm"
)

// SeedTestUser creates a test user for CI/CD E2E tests.
// Only activates when the SEED_TEST_USER env var is set to "true".
// Reads TEST_USERNAME and TEST_PASSWORD from env vars.
func SeedTestUser(db *gorm.DB) {
	if os.Getenv("SEED_TEST_USER") != "true" {
		return
	}

	testUser := os.Getenv("TEST_USERNAME")
	testPass := os.Getenv("TEST_PASSWORD")
	if testUser == "" || testPass == "" {
		fmt.Println("⚠️  SEED_TEST_USER is set but TEST_USERNAME or TEST_PASSWORD is empty")
		return
	}

	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(testPass), bcrypt.DefaultCost)
	if err != nil {
		fmt.Println("❌ Failed to hash test password:", err)
		return
	}

	user := models.User{
		Username: testUser,
		Password: string(hashedPassword),
		Role:     "owner",
	}

	// Assign to first store
	var firstStore models.Store
	if err := db.First(&firstStore).Error; err == nil {
		user.StoreID = &firstStore.ID
	}

	result := db.Where("username = ?", testUser).FirstOrCreate(&user)
	if result.Error != nil {
		fmt.Println("❌ Failed to seed test user:", result.Error)
		return
	}

	fmt.Printf("🧪 Test user '%s' seeded (role: owner)\n", testUser)
}

// SeedDemoData seeds essential multi-store test accounts, stores, categories, and items for demo and local testing.
func SeedDemoData(db *gorm.DB) {
	// 1. Ensure Store 1 (Pusat) exists with cash session enabled
	var store1 models.Store
	if err := db.First(&store1, 1).Error; err != nil {
		store1 = models.Store{
			Name:                 "Klampis Depo (Pusat)",
			IsCashSessionEnabled: true,
		}
		db.Create(&store1)
		fmt.Println("🏪 Created Store 1: Klampis Depo (Pusat)")
	} else {
		if store1.Name == "Klampis Depo" {
			store1.Name = "Klampis Depo (Pusat)"
			db.Save(&store1)
		}
	}

	// 2. Ensure Store 2 (Cabang Timur) exists with cash session disabled
	var store2 models.Store
	if err := db.Where("name = ?", "Klampis Depo (Cabang Timur)").First(&store2).Error; err != nil {
		store2 = models.Store{
			Name:                 "Klampis Depo (Cabang Timur)",
			IsCashSessionEnabled: false,
		}
		db.Create(&store2)
		fmt.Println("🏪 Created Store 2: Klampis Depo (Cabang Timur)")
	}

	// 3. Seed Users with password "password123"
	defaultPassword, _ := bcrypt.GenerateFromPassword([]byte("password123"), bcrypt.DefaultCost)
	passStr := string(defaultPassword)

	users := []models.User{
		{
			Username: "owner",
			Password: passStr,
			Role:     "owner",
			StoreID:  &store1.ID,
		},
		{
			// Developer account is platform-level: no store assignment, so it
			// never appears in any customer store's staff list.
			Username: "dev",
			Password: passStr,
			Role:     "dev",
			StoreID:  nil,
		},
		{
			Username: "admin",
			Password: passStr,
			Role:     "admin",
			StoreID:  &store1.ID,
		},
		{
			Username: "kasir1",
			Password: passStr,
			Role:     "cashier",
			StoreID:  &store1.ID,
		},
		{
			Username: "kasir2",
			Password: passStr,
			Role:     "cashier",
			StoreID:  &store2.ID,
		},
	}

	for _, u := range users {
		var existing models.User
		if err := db.Where("username = ?", u.Username).First(&existing).Error; err != nil {
			db.Create(&u)
			fmt.Printf("👤 Seeded demo user: %s (role: %s)\n", u.Username, u.Role)
		}
	}

	// 4. Seed Categories for Store 1
	catSemen1 := models.Category{Name: "Semen & Mortar", StoreID: store1.ID}
	db.Where("name = ? AND store_id = ?", catSemen1.Name, store1.ID).FirstOrCreate(&catSemen1)

	catCat1 := models.Category{Name: "Cat & Pelapis", StoreID: store1.ID}
	db.Where("name = ? AND store_id = ?", catCat1.Name, store1.ID).FirstOrCreate(&catCat1)

	// 5. Seed Items for Store 1
	items1 := []models.Item{
		{
			StoreID:        store1.ID,
			Name:           "Semen Gresik 40kg",
			Price:          60000,
			BuyPrice:       52000,
			Stock:          50,
			IsStockManaged: boolPtr(true),
		},
		{
			StoreID:        store1.ID,
			Name:           "Cat Dulux Weathershield 5kg",
			Price:          185000,
			BuyPrice:       150000,
			Stock:          20,
			IsStockManaged: boolPtr(true),
		},
		{
			StoreID:        store1.ID,
			Name:           "Paku Kayu 5cm (1kg)",
			Price:          20000,
			BuyPrice:       15000,
			Stock:          100,
			IsStockManaged: boolPtr(true),
		},
		{
			StoreID:        store1.ID,
			Name:           "Pipa PVC 1/2 Inch Rucika",
			Price:          32000,
			BuyPrice:       25000,
			Stock:          45,
			IsStockManaged: boolPtr(true),
		},
	}
	for _, it := range items1 {
		var ex models.Item
		if err := db.Where("name = ? AND store_id = ?", it.Name, store1.ID).First(&ex).Error; err != nil {
			db.Create(&it)
		}
	}

	// 6. Seed Categories for Store 2
	catBahan2 := models.Category{Name: "Bahan Bangunan", StoreID: store2.ID}
	db.Where("name = ? AND store_id = ?", catBahan2.Name, store2.ID).FirstOrCreate(&catBahan2)

	catAlat2 := models.Category{Name: "Alat Pertukangan", StoreID: store2.ID}
	db.Where("name = ? AND store_id = ?", catAlat2.Name, store2.ID).FirstOrCreate(&catAlat2)

	// 7. Seed Items for Store 2
	items2 := []models.Item{
		{
			StoreID:        store2.ID,
			Name:           "Semen Gresik 40kg", // Same product, different store!
			Price:          63000,               // Branch price is 63.000
			BuyPrice:       54000,
			Stock:          8, // Low stock in Branch 2
			IsStockManaged: boolPtr(true),
		},
		{
			StoreID:        store2.ID,
			Name:           "Pasir Silika 1 Sak",
			Price:          25000,
			BuyPrice:       18000,
			Stock:          30,
			IsStockManaged: boolPtr(true),
		},
		{
			StoreID:        store2.ID,
			Name:           "Palu Besi Gagang Karet",
			Price:          45000,
			BuyPrice:       32000,
			Stock:          15,
			IsStockManaged: boolPtr(true),
		},
		{
			StoreID:        store2.ID,
			Name:           "Kuas Cat 3 Inch",
			Price:          12000,
			BuyPrice:       8000,
			Stock:          50,
			IsStockManaged: boolPtr(true),
		},
	}
	for _, it := range items2 {
		var ex models.Item
		if err := db.Where("name = ? AND store_id = ?", it.Name, store2.ID).First(&ex).Error; err != nil {
			db.Create(&it)
		}
	}

	fmt.Println("🌱 Multi-store demo seed data verified/loaded!")
}

func boolPtr(b bool) *bool {
	return &b
}
