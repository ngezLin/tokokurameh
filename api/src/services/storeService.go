package services

import (
	"errors"
	"kd-api/src/config"
	"kd-api/src/dtos"
	"kd-api/src/models"
)

type StoreService interface {
	GetStores() ([]models.Store, error)
	GetStoreByID(id uint) (*models.Store, error)
	CreateStore(input dtos.CreateStoreInput) (*models.Store, error)
	UpdateStore(id uint, input dtos.UpdateStoreInput) (*models.Store, error)
	DeleteStore(id uint) error
}

type storeService struct{}

func NewStoreService() StoreService {
	return &storeService{}
}

func (s *storeService) GetStores() ([]models.Store, error) {
	var stores []models.Store
	if err := config.DB.Find(&stores).Error; err != nil {
		return nil, err
	}
	return stores, nil
}

func (s *storeService) GetStoreByID(id uint) (*models.Store, error) {
	var store models.Store
	if err := config.DB.First(&store, id).Error; err != nil {
		return nil, errors.New("store not found")
	}
	return &store, nil
}

func (s *storeService) CreateStore(input dtos.CreateStoreInput) (*models.Store, error) {
	isCashSessionEnabled := true
	if input.IsCashSessionEnabled != nil {
		isCashSessionEnabled = *input.IsCashSessionEnabled
	}

	tier := "free"
	if input.Tier != nil && *input.Tier != "" {
		tier = *input.Tier
	}
	maxItems := 100
	if tier == "pro" || tier == "max" {
		maxItems = 10000
	}
	if input.MaxItems != nil && *input.MaxItems > 0 {
		maxItems = *input.MaxItems
	}

	store := models.Store{
		Name:                 input.Name,
		Address:              input.Address,
		Phone:                input.Phone,
		IsCashSessionEnabled: isCashSessionEnabled,
		Tier:                 tier,
		SubscriptionStatus:   "active",
		MaxItems:             maxItems,
	}

	if err := config.DB.Create(&store).Error; err != nil {
		return nil, err
	}

	return &store, nil
}

func (s *storeService) UpdateStore(id uint, input dtos.UpdateStoreInput) (*models.Store, error) {
	var store models.Store
	if err := config.DB.First(&store, id).Error; err != nil {
		return nil, errors.New("store not found")
	}

	if input.Name != nil {
		store.Name = *input.Name
	}
	if input.Address != nil {
		store.Address = input.Address
	}
	if input.Phone != nil {
		store.Phone = input.Phone
	}
	if input.IsCashSessionEnabled != nil {
		store.IsCashSessionEnabled = *input.IsCashSessionEnabled
	}
	if input.Tier != nil {
		store.Tier = *input.Tier
	}
	if input.SubscriptionStatus != nil {
		store.SubscriptionStatus = *input.SubscriptionStatus
	}
	if input.SubscriptionExpiresAt != nil {
		store.SubscriptionExpiresAt = input.SubscriptionExpiresAt
	}
	if input.MaxItems != nil {
		store.MaxItems = *input.MaxItems
	}
	if input.BillingCycle != nil {
		store.BillingCycle = input.BillingCycle
	}
	if input.BillingNote != nil {
		store.BillingNote = input.BillingNote
	}

	if err := config.DB.Save(&store).Error; err != nil {
		return nil, err
	}

	return &store, nil
}

func (s *storeService) DeleteStore(id uint) error {
	if id == 1 {
		return errors.New("cannot delete the primary default store")
	}
	var store models.Store
	if err := config.DB.First(&store, id).Error; err != nil {
		return errors.New("store not found")
	}

	return config.DB.Delete(&store).Error
}
