package services

import (
	"encoding/csv"
	"fmt"
	"io"
	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils/common"
	"tokokurameh-api/src/utils/log"
	"tokokurameh-api/src/utils/pagination"
	"tokokurameh-api/src/utils/response"
	"strings"
	"time"

	"gorm.io/gorm"
)

type ItemService interface {
	GetItems(storeID uint, filter dtos.ItemFilter, role string) (*dtos.ItemListResponse, error)
	SearchItems(storeID uint, filter dtos.ItemFilter, role string) (*dtos.ItemListResponse, error)
	GetItemByID(storeID uint, id string, role string) (any, error)
	CreateItem(storeID uint, input dtos.CreateItemInput, userID *uint, clientIP string, role string) (any, error)
	UpdateItem(storeID uint, id string, input dtos.UpdateItemInput, userID *uint, clientIP string, role string) (any, error)
	DeleteItem(storeID uint, id string, userID *uint, clientIP string) error
	BulkCreateItems(storeID uint, inputs dtos.BulkCreateItemInput, userID *uint, clientIP string, role string) (any, error)
	ExportItems(storeID uint, writer io.Writer, role string) error
}

type itemService struct{}

func NewItemService() ItemService {
	return &itemService{}
}

func (s *itemService) GetItems(storeID uint, filter dtos.ItemFilter, role string) (*dtos.ItemListResponse, error) {
	if filter.Page < 1 {
		filter.Page = 1
	}
	if filter.PageSize < 1 {
		filter.PageSize = 10
	}

	p := pagination.New(filter.Page, filter.PageSize)

	var items []models.Item
	var total int64

	if storeID == 0 {
		storeID = 1
	}
	query := config.DB.Model(&models.Item{}).Where("store_id = ?", storeID)
	if filter.MissingBuyPrice {
		query = query.Where("buy_price IS NULL OR buy_price <= 0")
	}

	if err := query.Count(&total).Error; err != nil {
		return nil, err
	}

	if err := query.
		Preload("Categories").
		Offset(p.Offset).
		Limit(p.PageSize).
		Find(&items).Error; err != nil {
		return nil, err
	}

	meta := dtos.PaginationMeta{
		Page:       p.Page,
		Limit:      p.PageSize,
		Total:      total,
		TotalPages: int((total + int64(p.PageSize) - 1) / int64(p.PageSize)),
	}

	return &dtos.ItemListResponse{
		Data: response.FilterItemsForRole(items, role),
		Meta: meta,
	}, nil
}

func (s *itemService) SearchItems(storeID uint, filter dtos.ItemFilter, role string) (*dtos.ItemListResponse, error) {
	if filter.Page < 1 {
		filter.Page = 1
	}
	if filter.PageSize < 1 {
		filter.PageSize = 10
	}

	p := pagination.New(filter.Page, filter.PageSize)

	var items []models.Item
	var total int64 = 0

	if storeID == 0 {
		storeID = 1
	}
	query := config.DB.Model(&models.Item{}).Where("store_id = ?", storeID)
	if filter.MissingBuyPrice {
		query = query.Where("buy_price IS NULL OR buy_price <= 0")
	}

	if filter.Name != "" {
		for _, term := range strings.Fields(strings.ToLower(strings.TrimSpace(filter.Name))) {
			query = query.Where("LOWER(name) LIKE ?", "%"+term+"%")
		}
	}

	if !filter.SkipCount {
		if err := query.Count(&total).Error; err != nil {
			return nil, err
		}
	}

	if err := query.
		Preload("Categories").
		Offset(p.Offset).
		Limit(p.PageSize).
		Find(&items).Error; err != nil {
		return nil, err
	}

	var meta dtos.PaginationMeta
	if !filter.SkipCount {
		meta = dtos.PaginationMeta{
			Page:       p.Page,
			Limit:      p.PageSize,
			Total:      total,
			TotalPages: int((total + int64(p.PageSize) - 1) / int64(p.PageSize)),
		}
	} else {
		meta = dtos.PaginationMeta{
			Page:       p.Page,
			Limit:      p.PageSize,
			Total:      0,
			TotalPages: p.Page,
		}
	}

	return &dtos.ItemListResponse{
		Data: response.FilterItemsForRole(items, role),
		Meta: meta,
	}, nil
}

func (s *itemService) GetItemByID(storeID uint, id string, role string) (any, error) {
	var item models.Item
	query := config.DB.Preload("Categories")
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&item, id).Error; err != nil {
		return nil, ErrItemNotFound
	}
	return response.FilterItemForRole(item, role), nil
}

func (s *itemService) CreateItem(storeID uint, input dtos.CreateItemInput, userID *uint, clientIP string, role string) (any, error) {
	var existing models.Item
	query := config.DB.Where("name = ?", input.Name)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&existing).Error; err == nil {
		return nil, ErrItemAlreadyExists
	}

	// Enforce item limit based on effective tier (checks expiration)
	var store models.Store
	if storeID > 0 {
		if err := config.DB.Select("tier", "max_items", "subscription_status", "subscription_expires_at").First(&store, storeID).Error; err == nil {
			effectiveTier := store.Tier
			if store.SubscriptionStatus == "expired" {
				effectiveTier = "free"
			} else if store.SubscriptionExpiresAt != nil && time.Now().After(*store.SubscriptionExpiresAt) {
				effectiveTier = "free"
			}

			var limit int64 = 100
			if effectiveTier == "pro" || effectiveTier == "max" {
				limit = 10000
			}
			if effectiveTier != "free" && store.MaxItems > 0 {
				limit = int64(store.MaxItems)
			}
			var currentItemCount int64
			config.DB.Model(&models.Item{}).Where("store_id = ?", storeID).Count(&currentItemCount)
			if currentItemCount >= limit {
				return nil, ErrItemLimitReached
			}
		}
	}

	defaultStockManaged := true
	item := models.Item{
		StoreID:        storeID,
		Name:           input.Name,
		SKU:            input.SKU,
		Description:    input.Description,
		Stock:          input.Stock,
		BuyPrice:       input.BuyPrice,
		Price:          input.Price,
		ImageURL:       input.ImageURL,
		IsStockManaged: &defaultStockManaged,
	}

	if input.IsStockManaged != nil {
		item.IsStockManaged = input.IsStockManaged
	}

	err := config.DB.Transaction(func(tx *gorm.DB) error {
		if err := tx.Create(&item).Error; err != nil {
			return err
		}

		if len(input.CategoryIDs) > 0 {
			var categories []models.Category
			catQuery := tx.Where("id IN ?", input.CategoryIDs)
			if storeID > 0 {
				catQuery = catQuery.Where("store_id = ?", storeID)
			}
			if err := catQuery.Find(&categories).Error; err != nil {
				return err
			}
			if err := tx.Model(&item).Association("Categories").Replace(categories); err != nil {
				return err
			}
			item.Categories = categories
		}

		// Inventory Log (Initial Stock)
		if item.Stock > 0 && item.IsStockManaged != nil && *item.IsStockManaged {
			invService := NewInventoryService()
			if err := invService.LogStockChange(tx, storeID, item.ID, item.Stock, "restock", "INITIAL", userID, "Initial stock"); err != nil {
				return err
			}
		}

		return nil
	})

	if err != nil {
		return nil, err
	}

	return response.FilterItemForRole(item, role), nil
}

func (s *itemService) UpdateItem(storeID uint, id string, input dtos.UpdateItemInput, userID *uint, clientIP string, role string) (any, error) {
	var oldItem models.Item
	query := config.DB.Preload("Categories")
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&oldItem, id).Error; err != nil {
		return nil, ErrItemNotFound
	}

	if input.Name != "" && input.Name != oldItem.Name {
		var existing models.Item
		q := config.DB.Where("name = ? AND id != ?", input.Name, oldItem.ID)
		if storeID > 0 {
			q = q.Where("store_id = ?", storeID)
		}
		if err := q.First(&existing).Error; err == nil {
			return nil, ErrItemAlreadyExists
		}
		oldItem.Name = input.Name
	}

	oldCopy := oldItem

	err := config.DB.Transaction(func(tx *gorm.DB) error {
		if input.SKU != nil {
			oldItem.SKU = input.SKU
		}
		if input.Description != nil {
			oldItem.Description = input.Description
		}
		oldItem.Stock = input.Stock
		if input.IsStockManaged != nil {
			oldItem.IsStockManaged = input.IsStockManaged
		}
		if input.BuyPrice > 0 {
			oldItem.BuyPrice = input.BuyPrice
		}
		if input.Price > 0 {
			oldItem.Price = input.Price
		}
		if input.ImageURL != nil {
			oldItem.ImageURL = input.ImageURL
		}

		if err := tx.Save(&oldItem).Error; err != nil {
			return err
		}

		if input.CategoryIDs != nil {
			var categories []models.Category
			if len(input.CategoryIDs) > 0 {
				catQuery := tx.Where("id IN ?", input.CategoryIDs)
				if storeID > 0 {
					catQuery = catQuery.Where("store_id = ?", storeID)
				}
				if err := catQuery.Find(&categories).Error; err != nil {
					return err
				}
			}
			if err := tx.Model(&oldItem).Association("Categories").Replace(categories); err != nil {
				return err
			}
			oldItem.Categories = categories
		}

		description := fmt.Sprintf("Item '%s' updated", oldItem.Name)
		if err := log.CreateItemAuditLog(
			tx,
			"update",
			oldItem.ID,
			&oldCopy,
			&oldItem,
			userID,
			clientIP,
			description,
		); err != nil {
			return err
		}

		// Inventory Log (Stock Adjustment)
		stockChange := oldItem.Stock - oldCopy.Stock
		if stockChange != 0 && oldItem.IsStockManaged != nil && *oldItem.IsStockManaged {
			invService := NewInventoryService()
			if err := invService.LogStockChange(tx, storeID, oldItem.ID, stockChange, "adjustment", "MANUAL", userID, "Manual stock update"); err != nil {
				return err
			}
		}

		return nil
	})

	if err != nil {
		return nil, err
	}

	return response.FilterItemForRole(oldItem, role), nil
}

func (s *itemService) DeleteItem(storeID uint, id string, userID *uint, clientIP string) error {
	var item models.Item
	query := config.DB
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&item, id).Error; err != nil {
		return ErrItemNotFound
	}

	return config.DB.Transaction(func(tx *gorm.DB) error {
		return tx.Delete(&item).Error
	})
}

func (s *itemService) BulkCreateItems(storeID uint, inputs dtos.BulkCreateItemInput, userID *uint, clientIP string, role string) (any, error) {
	items := []models.Item(inputs)

	for i := range items {
		items[i].StoreID = storeID
		if items[i].Description != nil && *items[i].Description == "" {
			items[i].Description = nil
		}
		if items[i].ImageURL != nil && *items[i].ImageURL == "" {
			items[i].ImageURL = nil
		}
	}

	// Enforce item limit based on effective tier (checks expiration)
	var store models.Store
	if storeID > 0 {
		if err := config.DB.Select("tier", "max_items", "subscription_status", "subscription_expires_at").First(&store, storeID).Error; err == nil {
			effectiveTier := store.Tier
			if store.SubscriptionStatus == "expired" {
				effectiveTier = "free"
			} else if store.SubscriptionExpiresAt != nil && time.Now().After(*store.SubscriptionExpiresAt) {
				effectiveTier = "free"
			}

			var limit int64 = 100
			if effectiveTier == "pro" || effectiveTier == "max" {
				limit = 10000
			}
			if effectiveTier != "free" && store.MaxItems > 0 {
				limit = int64(store.MaxItems)
			}
			var currentItemCount int64
			config.DB.Model(&models.Item{}).Where("store_id = ?", storeID).Count(&currentItemCount)
			if currentItemCount+int64(len(items)) > limit {
				return nil, ErrItemLimitReached
			}
		}
	}

	err := config.DB.Transaction(func(tx *gorm.DB) error {
		if err := tx.Create(&items).Error; err != nil {
			return err
		}

		for _, item := range items {
			// Inventory Log
			if item.Stock > 0 && item.IsStockManaged != nil && *item.IsStockManaged {
				invService := NewInventoryService()
				if err := invService.LogStockChange(tx, storeID, item.ID, item.Stock, "restock", "BULK_IMPORT", userID, "Bulk import initial stock"); err != nil {
					return err
				}
			}
		}
		return nil
	})

	if err != nil {
		return nil, err
	}

	return response.FilterItemsForRole(items, role), nil
}

func (s *itemService) ExportItems(storeID uint, writer io.Writer, role string) error {
	csvWriter := csv.NewWriter(writer)
	defer csvWriter.Flush()

	csvWriter.Write(getCSVHeaders(role))

	var items []models.Item
	query := config.DB
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}

	result := query.FindInBatches(&items, 100, func(tx *gorm.DB, batch int) error {
		for _, item := range items {
			csvWriter.Write(formatItemCSVRow(item, role))
		}
		csvWriter.Flush()
		return nil
	})

	return result.Error
}

func formatItemCSVRow(item models.Item, role string) []string {
	desc := common.GetStringValue(item.Description)
	img := common.GetStringValue(item.ImageURL)

	isStockManagedStr := "Yes"
	if item.IsStockManaged != nil && !*item.IsStockManaged {
		isStockManagedStr = "No"
	}

	if role == "cashier" {
		return []string{
			fmt.Sprintf("%d", item.ID),
			item.Name,
			desc,
			isStockManagedStr,
			fmt.Sprintf("%d", item.Stock),
			fmt.Sprintf("%.2f", item.Price),
			img,
		}
	}

	return []string{
		fmt.Sprintf("%d", item.ID),
		item.Name,
		desc,
		isStockManagedStr,
		fmt.Sprintf("%d", item.Stock),
		fmt.Sprintf("%.2f", item.BuyPrice),
		fmt.Sprintf("%.2f", item.Price),
		img,
	}
}

func getCSVHeaders(role string) []string {
	if role == "cashier" {
		return []string{"id", "name", "description", "is_stock_managed", "stock", "price", "image_url"}
	}
	return []string{"id", "name", "description", "is_stock_managed", "stock", "buy_price", "price", "image_url"}
}
