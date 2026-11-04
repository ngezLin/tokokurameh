package services

import (
	"errors"
	"time"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils"

	"golang.org/x/crypto/bcrypt"
	"gorm.io/gorm"
)

type AuthService interface {
	Login(input dtos.LoginInput) (*dtos.AuthResponse, error)
	RegisterTenant(input dtos.RegisterTenantInput) (*dtos.AuthResponse, error)
}

type authService struct{}

func NewAuthService() AuthService {
	return &authService{}
}

func (s *authService) Login(input dtos.LoginInput) (*dtos.AuthResponse, error) {
	var user models.User
	if err := config.DB.Where("username = ?", input.Username).First(&user).Error; err != nil {
		return nil, errors.New("User not found")
	}

	if err := bcrypt.CompareHashAndPassword([]byte(user.Password), []byte(input.Password)); err != nil {
		return nil, errors.New("Incorrect password")
	}

	token, err := utils.GenerateToken(user.ID, user.Username, user.Role, user.StoreID)
	if err != nil {
		return nil, errors.New("Failed to generate token")
	}

	return &dtos.AuthResponse{
		Message: "Login successful",
		Token:   token,
		Role:    user.Role,
		StoreID: user.StoreID,
	}, nil
}

func (s *authService) RegisterTenant(input dtos.RegisterTenantInput) (*dtos.AuthResponse, error) {
	// 1. Check if username is already taken
	var count int64
	if err := config.DB.Model(&models.User{}).Where("username = ?", input.Username).Count(&count).Error; err != nil {
		return nil, errors.New("Gagal memeriksa ketersediaan username")
	}
	if count > 0 {
		return nil, errors.New("Username sudah digunakan. Silakan gunakan username lain.")
	}

	// 2. Hash password
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(input.Password), bcrypt.DefaultCost)
	if err != nil {
		return nil, errors.New("Gagal memproses password")
	}

	var store models.Store
	var user models.User

	// 3. Create Store, Owner User, and Starter Categories within a single Transaction
	err = config.DB.Transaction(func(tx *gorm.DB) error {
		trialExpiresAt := time.Now().Add(14 * 24 * time.Hour) // 14-day Pro Trial
		store = models.Store{
			Name:                  input.StoreName,
			Address:               input.Address,
			Phone:                 input.Phone,
			IsCashSessionEnabled:  true,
			Tier:                  "pro",
			SubscriptionStatus:    "trial",
			SubscriptionExpiresAt: &trialExpiresAt,
			MaxItems:              10000,
		}

		if err := tx.Create(&store).Error; err != nil {
			return err
		}

		user = models.User{
			Username: input.Username,
			Password: string(hashedPassword),
			Role:     "owner",
			StoreID:  &store.ID,
		}

		if err := tx.Create(&user).Error; err != nil {
			return err
		}

		// Starter Categories tailored to business category
		starterCategories := []models.Category{
			{StoreID: store.ID, Name: "Umum"},
			{StoreID: store.ID, Name: "Produk Unggulan"},
		}
		if input.CategoryType == "fnb" {
			starterCategories = append(starterCategories,
				models.Category{StoreID: store.ID, Name: "Makanan"},
				models.Category{StoreID: store.ID, Name: "Minuman"},
			)
		} else if input.CategoryType == "building" {
			starterCategories = append(starterCategories,
				models.Category{StoreID: store.ID, Name: "Semen & Pasir"},
				models.Category{StoreID: store.ID, Name: "Cat & Kuas"},
				models.Category{StoreID: store.ID, Name: "Pipa & Fitting"},
			)
		} else {
			starterCategories = append(starterCategories,
				models.Category{StoreID: store.ID, Name: "Barang Masuk"},
			)
		}

		if err := tx.Create(&starterCategories).Error; err != nil {
			return err
		}

		// Audit Log
		logEntry := models.SubscriptionLog{
			StoreID: store.ID,
			Tier:    "pro",
			Action:  "trial_started",
			Notes:   "14-Day Pro Trial automatically provisioned on self-service signup",
		}
		if err := tx.Create(&logEntry).Error; err != nil {
			return err
		}

		return nil
	})

	if err != nil {
		return nil, errors.New("Pendaftaran toko gagal: " + err.Error())
	}

	// 4. Generate JWT Token
	token, err := utils.GenerateToken(user.ID, user.Username, user.Role, user.StoreID)
	if err != nil {
		return nil, errors.New("Pendaftaran berhasil, tetapi gagal membuat sesi login")
	}

	return &dtos.AuthResponse{
		Message: "Toko berhasil didaftarkan! Selamat datang di Tokoku Rameh Pro (Trial 14 Hari).",
		Token:   token,
		Role:    user.Role,
		StoreID: user.StoreID,
	}, nil
}
