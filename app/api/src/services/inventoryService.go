package services

import (
	"fmt"
	"strings"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"

	"gorm.io/gorm"
)

type InventoryService interface {
	LogStockChange(tx *gorm.DB, storeID uint, itemID uint, change int, logType string, refID string, userID *uint, note string) error
	GetInventoryHistory(storeID uint, filter dtos.InventoryFilter) (*dtos.InventoryListResponse, error)
}

type inventoryService struct{}

func NewInventoryService() InventoryService {
	return &inventoryService{}
}

func (s *inventoryService) GetInventoryHistory(storeID uint, filter dtos.InventoryFilter) (*dtos.InventoryListResponse, error) {
	var logs []models.InventoryLog
	var total int64

	db := config.DB.Model(&models.InventoryLog{})
	if storeID > 0 {
		db = db.Where("store_id = ?", storeID)
	}
	if filter.ItemID != 0 {
		db = db.Where("item_id = ?", filter.ItemID)
	}

	if filter.StartDate != "" {
		db = db.Where("created_at >= ?", filter.StartDate)
	}
	if filter.EndDate != "" {
		db = db.Where("created_at <= ?", filter.EndDate+" 23:59:59")
	}

	if filter.Type != "" {
		filterType := strings.ToLower(filter.Type)
		switch filterType {
		case "in", "restock":
			db = db.Where("type = ?", "restock")
		case "out", "sale":
			db = db.Where("type = ?", "sale")
		case "adjust", "adjustment":
			db = db.Where("type = ?", "adjustment")
		default:
			db = db.Where("type = ?", filterType)
		}
	}

	if err := db.Count(&total).Error; err != nil {
		return nil, err
	}

	if filter.Page < 1 {
		filter.Page = 1
	}
	if filter.Limit < 1 {
		filter.Limit = 10
	}
	offset := (filter.Page - 1) * filter.Limit

	if err := db.Preload("User").Preload("Item").
		Order("created_at DESC").
		Limit(filter.Limit).
		Offset(offset).
		Find(&logs).Error; err != nil {
		return nil, err
	}

	return &dtos.InventoryListResponse{
		Data:       logs,
		Page:       filter.Page,
		Limit:      filter.Limit,
		Total:      total,
		TotalPages: int((total + int64(filter.Limit) - 1) / int64(filter.Limit)),
	}, nil
}

func (s *inventoryService) LogStockChange(tx *gorm.DB, storeID uint, itemID uint, change int, logType string, refID string, userID *uint, note string) error {
	// 1. Get current stock to ensure accuracy (locking row would be ideal but simple read is start)
	var item models.Item
	query := tx
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&item, itemID).Error; err != nil {
		return fmt.Errorf("item not found for inventory log: %w", err)
	}

	// 2. Create Log
	log := models.InventoryLog{
		StoreID:     storeID,
		ItemID:      itemID,
		Change:      change,
		FinalStock:  item.Stock, // This assumes the item.Stock has already been updated in the DB by the caller
		Type:        logType,
		ReferenceID: refID,
		UserID:      userID,
		Note:        note,
	}

	if err := tx.Create(&log).Error; err != nil {
		return fmt.Errorf("failed to create inventory log: %w", err)
	}

	return nil
}
