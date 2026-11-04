package services

import (
	"errors"
	"os"
	"time"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
)

type SubscriptionService interface {
	GetSubscriptionStatus(storeID uint) (*dtos.StoreSubscriptionStatusResponse, error)
}

type subscriptionService struct{}

func NewSubscriptionService() SubscriptionService {
	return &subscriptionService{}
}

func (s *subscriptionService) GetSubscriptionStatus(storeID uint) (*dtos.StoreSubscriptionStatusResponse, error) {
	var store models.Store
	if err := config.DB.First(&store, storeID).Error; err != nil {
		return nil, errors.New("Toko tidak ditemukan")
	}

	var itemCount int64
	config.DB.Model(&models.Item{}).Where("store_id = ?", storeID).Count(&itemCount)

	var userCount int64
	config.DB.Model(&models.User{}).Where("store_id = ?", storeID).Count(&userCount)

	now := time.Now()
	daysRemaining := 0
	isExpired := false

	if store.SubscriptionExpiresAt != nil {
		if store.SubscriptionExpiresAt.After(now) {
			daysRemaining = int(store.SubscriptionExpiresAt.Sub(now).Hours() / 24)
		} else {
			isExpired = true
		}
	} else if store.Tier == "free" {
		daysRemaining = 9999
	}

	maxUsers := 3
	if store.Tier == "pro" {
		maxUsers = 10
	} else if store.Tier == "max" {
		maxUsers = 100
	}

	plans := []dtos.SubscriptionPlan{
		{
			Tier:          "free",
			Name:          "Tokoku Rameh Free",
			MonthlyPrice:  0,
			SixMonthPrice: 0,
			AnnualPrice:   0,
			MaxItems:      100,
			MaxUsers:      3,
			Features: []string{
				"Maksimal 100 item produk",
				"Maksimal 3 akun kasir/staff",
				"Kasir POS & sesi kas dasar",
				"Cetak struk thermal bluetooth",
			},
		},
		{
			Tier:          "pro",
			Name:          "Tokoku Rameh Pro",
			MonthlyPrice:  200000,
			SixMonthPrice: 0,
			AnnualPrice:   1800000,
			MaxItems:      10000,
			MaxUsers:      10,
			Features: []string{
				"Hingga 10.000 item produk",
				"Hingga 10 akun staf & kasir",
				"Riwayat & audit kartu stok",
				"Purchase Order (PO) & tagihan supplier",
				"Absensi staf & rekap kehadiran",
				"Ekspor data CSV & laporan lengkap",
				"Kustomisasi footer struk",
			},
		},
	}

	adminWA := os.Getenv("ADMIN_WHATSAPP")
	if adminWA == "" {
		adminWA = "6281234567890"
	}

	bankAccounts := []dtos.BankAccountInfo{
		{
			BankName:      "BCA",
			AccountNumber: "1234567890",
			AccountHolder: "PT Tokoku Rameh Indonesia",
		},
		{
			BankName:      "Mandiri",
			AccountNumber: "9876543210123",
			AccountHolder: "PT Tokoku Rameh Indonesia",
		},
	}

	historyLimit := 14
	if store.Tier == "pro" || store.Tier == "max" {
		historyLimit = 0 // 0 = unlimited
	}

	return &dtos.StoreSubscriptionStatusResponse{
		StoreID:               store.ID,
		StoreName:             store.Name,
		Tier:                  store.Tier,
		SubscriptionStatus:    store.SubscriptionStatus,
		SubscriptionExpiresAt: store.SubscriptionExpiresAt,
		DaysRemaining:         daysRemaining,
		IsExpired:             isExpired,
		CurrentItemCount:      itemCount,
		MaxItems:              store.MaxItems,
		CurrentUserCount:      userCount,
		MaxUsers:              maxUsers,
		CanCustomizeReceipt:   store.Tier == "pro" || store.Tier == "max",
		HistoryLimitDays:      historyLimit,
		Plans:                 plans,
		BankAccounts:          bankAccounts,
		AdminWhatsApp:         adminWA,
	}, nil
}
