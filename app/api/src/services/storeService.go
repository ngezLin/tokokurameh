package services

import (
	"errors"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
)

type StoreService interface {
	GetStores() ([]models.Store, error)
	GetStoreByID(id uint) (*models.Store, error)
	CreateStore(input dtos.CreateStoreInput) (*models.Store, error)
	UpdateStore(id uint, input dtos.UpdateStoreInput) (*models.Store, error)
	SetStoreActivation(id uint, isActive bool) (*models.Store, error)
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

	store := models.Store{
		Name:                 input.Name,
		Address:              input.Address,
		Phone:                input.Phone,
		IsCashSessionEnabled: isCashSessionEnabled,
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
	if input.ReceiptFooter != nil {
		store.ReceiptFooter = input.ReceiptFooter
	}
	if input.ReceiptLogoURL != nil {
		store.ReceiptLogoURL = input.ReceiptLogoURL
	}

	if err := config.DB.Save(&store).Error; err != nil {
		return nil, err
	}

	return &store, nil
}

func (s *storeService) SetStoreActivation(id uint, isActive bool) (*models.Store, error) {
	var store models.Store
	if err := config.DB.First(&store, id).Error; err != nil {
		return nil, errors.New("store not found")
	}

	store.IsActive = isActive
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
