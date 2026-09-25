package services

import (
	"errors"
	"os"
	"time"

	"kd-api/src/config"
	"kd-api/src/dtos"
	"kd-api/src/models"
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

	maxUsers := 2
	if store.Tier == "pro" {
		maxUsers = 5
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
			MaxUsers:      2,
			Features: []string{
				"Maksimal 100 item produk",
				"Maksimal 2 akun kasir/staff",
				"Kasir POS & sesi kas dasar",
				"Cetak struk thermal bluetooth",
			},
		},
		{
			Tier:          "pro",
			Name:          "Tokoku Rameh Pro",
			MonthlyPrice:  99000,
			SixMonthPrice: 540000,
			AnnualPrice:   990000,
			MaxItems:      10000,
			MaxUsers:      5,
			Features: []string{
				"Hingga 10.000 item produk",
				"Hingga 5 akun staf & kasir",
				"Riwayat & audit kartu stok",
				"Purchase Order (PO) & tagihan supplier",
				"Absensi staf & rekap kehadiran",
				"Ekspor data CSV & laporan lengkap",
			},
		},
		{
			Tier:          "max",
			Name:          "Tokoku Rameh Max",
			MonthlyPrice:  249000,
			SixMonthPrice: 1350000,
			AnnualPrice:   2490000,
			MaxItems:      50000,
			MaxUsers:      100,
			Features: []string{
				"Item produk & stok tanpa batas",
				"Akun staf & kasir tanpa batas",
				"Multi-cabang toko terintegrasi",
				"Dukungan prioritas 24/7",
				"Semua fitur Pro tanpa batas",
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
		Plans:                 plans,
		BankAccounts:          bankAccounts,
		AdminWhatsApp:         adminWA,
	}, nil
}
