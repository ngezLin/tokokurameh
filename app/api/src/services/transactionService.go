package services

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"strings"
	"time"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils/log"

	"gorm.io/gorm"
	"gorm.io/gorm/clause"
)

type TransactionService interface {
	CreateTransaction(storeID uint, input dtos.CreateTransactionInput, userID *uint, clientIP, idempotencyKey string) (*models.Transaction, []string, error)
	UpdateTransactionStatus(storeID uint, id string, input dtos.UpdateTransactionInput, userID *uint, clientIP string) (*models.Transaction, error)
	GetTransactions(storeID uint, filter dtos.TransactionFilter) (*dtos.TransactionListResponse, error)
	GetTransactionHistory(storeID uint, filter dtos.TransactionFilter) (*dtos.TransactionListResponse, error)
	GetTransactionByID(storeID uint, id string) (*models.Transaction, error)
	DeleteDraft(storeID uint, id string, userID *uint, clientIP string) error
	RefundTransaction(storeID uint, id string, userID *uint, clientIP string) (*models.Transaction, error)
}

type transactionService struct{}

func NewTransactionService() TransactionService {
	return &transactionService{}
}

func (s *transactionService) CreateTransaction(storeID uint, input dtos.CreateTransactionInput, userID *uint, clientIP, idempotencyKey string) (*models.Transaction, []string, error) {
	if len(input.Items) == 0 {
		return nil, nil, errors.New("no items provided")
	}

	idempotencyKey = strings.TrimSpace(idempotencyKey)
	if len(idempotencyKey) > 128 {
		return nil, nil, ErrInvalidIdempotencyKey
	}

	if input.Status != "draft" && input.Status != "completed" {
		return nil, nil, errors.New("invalid transaction status")
	}

	var idempotencyDigest string
	if idempotencyKey != "" {
		payload, err := json.Marshal(input)
		if err != nil {
			return nil, nil, err
		}
		digest := sha256.Sum256(payload)
		idempotencyDigest = hex.EncodeToString(digest[:])
	}

	var transaction models.Transaction
	var warnings []string
	isUpdate := input.ID != nil && *input.ID > 0

	err := config.DB.Transaction(func(tx *gorm.DB) error {
		if idempotencyKey != "" {
			var existing models.Transaction
			err := tx.Where("store_id = ? AND idempotency_key = ?", storeID, idempotencyKey).First(&existing).Error
			if err == nil {
				if existing.IdempotencyDigest == nil || *existing.IdempotencyDigest != idempotencyDigest {
					return ErrIdempotencyKeyReuse
				}
				transaction = existing
				return nil
			}
			if !errors.Is(err, gorm.ErrRecordNotFound) {
				return err
			}
		}

		// If updating an existing draft (can update to draft or checkout to completed)
		if isUpdate {
			query := tx.Preload("Items").Clauses(clause.Locking{Strength: "UPDATE"})
			if storeID > 0 {
				query = query.Where("store_id = ?", storeID)
			}
			if err := query.First(&transaction, *input.ID).Error; err != nil {
				return errors.New("transaction not found")
			}

			if idempotencyKey != "" && transaction.IdempotencyKey != nil && *transaction.IdempotencyKey == idempotencyKey {
				if transaction.IdempotencyDigest == nil || *transaction.IdempotencyDigest != idempotencyDigest {
					return ErrIdempotencyKeyReuse
				}
				return nil
			}

			if transaction.Status != "draft" {
				return errors.New("only draft transactions can be updated")
			}

			if input.Status == "completed" {
				transaction.CreatedAt = time.Now()
			}

			// Ensure storeID is preserved from the original transaction if not set
			if transaction.StoreID > 0 {
				storeID = transaction.StoreID
			}

			// Delete old transaction items
			if err := tx.Where("transaction_id = ?", transaction.ID).Delete(&models.TransactionItem{}).Error; err != nil {
				return err
			}
		}

		var total float64
		var transactionItems []models.TransactionItem
		var localWarnings []string
		loadedItems := make(map[uint]models.Item) // Cache map to prevent redundant database reads

		for _, i := range input.Items {
			var item models.Item
			q := tx.Clauses(clause.Locking{Strength: "UPDATE"})
			if storeID > 0 {
				q = q.Where("store_id = ?", storeID)
			}
			if err := q.First(&item, i.ItemID).Error; err != nil {
				return fmt.Errorf("item %d not found", i.ItemID)
			}

			if i.Quantity <= 0 {
				return fmt.Errorf("invalid quantity for item %d", i.ItemID)
			}

			price := item.Price
			if i.CustomPrice != nil {
				price = *i.CustomPrice
			}

			subtotal := float64(i.Quantity) * price
			total += subtotal

			transactionItems = append(transactionItems, models.TransactionItem{
				ItemID:   i.ItemID,
				Quantity: i.Quantity,
				Price:    price,
				Subtotal: subtotal,
			})

			loadedItems[item.ID] = item // Save to locked items map cache
		}

		discount := 0.0
		if input.Discount != nil && *input.Discount > 0 {
			discount = *input.Discount
		}

		finalTotal := total - discount
		if finalTotal < 0 {
			finalTotal = 0
		}

		if !isUpdate {
			transaction = models.Transaction{
				StoreID:           storeID,
				CashierID:         userID,
				IdempotencyKey:    idempotencyKeyPointer(idempotencyKey),
				IdempotencyDigest: idempotencyDigestPointer(idempotencyKey, idempotencyDigest),
				Status:            input.Status,
				Total:             finalTotal,
				Discount:          discount,
				Items:             transactionItems,
				Note:              input.Note,
				TransactionType:   "onsite",
			}
		} else {
			if idempotencyKey != "" {
				transaction.IdempotencyKey = idempotencyKeyPointer(idempotencyKey)
				transaction.IdempotencyDigest = idempotencyDigestPointer(idempotencyKey, idempotencyDigest)
			}
			if input.Status == "completed" {
				transaction.CashierID = userID
			}
			if transaction.StoreID == 0 && storeID > 0 {
				transaction.StoreID = storeID
			}
			transaction.Status = input.Status
			transaction.Total = finalTotal
			transaction.Discount = discount
			transaction.Items = transactionItems
			transaction.Note = input.Note
		}

		if input.TransactionType != nil && *input.TransactionType != "" {
			transaction.TransactionType = *input.TransactionType
		}

		if input.Status == "completed" {
			isKasbon := input.PaymentType != nil && *input.PaymentType == "kasbon"
			if isKasbon {
				zero := 0.0
				transaction.Payment = &zero
				transaction.Change = &zero
				kasbonType := "kasbon"
				transaction.PaymentType = &kasbonType
			} else {
				if input.PaymentAmount == nil || *input.PaymentAmount < finalTotal {
					return errors.New("payment not enough")
				}

				change := *input.PaymentAmount - finalTotal
				transaction.Payment = input.PaymentAmount
				transaction.Change = &change

				if input.PaymentType != nil && *input.PaymentType != "" {
					transaction.PaymentType = input.PaymentType
				} else {
					defaultType := "cash"
					transaction.PaymentType = &defaultType
				}
			}
		}

		if isUpdate {
			if err := tx.Save(&transaction).Error; err != nil {
				return err
			}
		} else {
			if err := tx.Create(&transaction).Error; err != nil {
				return err
			}
		}

		// Inventory Ledger: Log Sales & Deduct Stock
		if input.Status == "completed" {
			var err error
			localWarnings, err = deductStockForTransaction(tx, storeID, transaction.Items, transaction.ID, userID, "Sold in transaction")
			if err != nil {
				return err
			}
		}

		actionType := "create"
		if isUpdate {
			actionType = "update"
		}
		description := fmt.Sprintf("Transaction #%d %s", transaction.ID, actionType)
		if err := log.CreateTransactionAuditLog(
			tx,
			actionType,
			transaction.ID,
			nil,
			&transaction,
			userID,
			clientIP,
			description,
		); err != nil {
			return err
		}

		warnings = localWarnings
		return nil
	})

	if err != nil {
		if idempotencyKey != "" {
			var existing models.Transaction
			if lookupErr := config.DB.Where("store_id = ? AND idempotency_key = ?", storeID, idempotencyKey).First(&existing).Error; lookupErr == nil {
				if existing.IdempotencyDigest == nil || *existing.IdempotencyDigest != idempotencyDigest {
					return nil, nil, ErrIdempotencyKeyReuse
				}
				if loadErr := config.DB.Preload("Items.Item").First(&existing, existing.ID).Error; loadErr != nil {
					return nil, nil, loadErr
				}
				return &existing, nil, nil
			}
		}
		return nil, nil, err
	}

	if err := config.DB.Preload("Items.Item").First(&transaction, transaction.ID).Error; err != nil {
		return nil, nil, err
	}

	return &transaction, warnings, nil
}

func idempotencyKeyPointer(key string) *string {
	if key == "" {
		return nil
	}
	return &key
}

func idempotencyDigestPointer(key, digest string) *string {
	if key == "" {
		return nil
	}
	return &digest
}

func (s *transactionService) UpdateTransactionStatus(storeID uint, id string, input dtos.UpdateTransactionInput, userID *uint, clientIP string) (*models.Transaction, error) {
	var transaction models.Transaction

	err := config.DB.Transaction(func(tx *gorm.DB) error {
		query := tx.Preload("Items.Item")
		if storeID > 0 {
			query = query.Where("store_id = ?", storeID)
		}
		if err := query.First(&transaction, id).Error; err != nil {
			return errors.New("transaction not found")
		}

		oldCopy := transaction
		oldStatus := transaction.Status

		if input.Status != "" {
			if input.Status != "draft" && input.Status != "completed" {
				return errors.New("invalid status")
			}
			transaction.Status = input.Status
		}

		if input.Note != nil {
			transaction.Note = input.Note
		}

		if input.TransactionType != nil {
			transaction.TransactionType = *input.TransactionType
		}

		if input.Discount != nil {
			if *input.Discount < 0 {
				transaction.Discount = 0
			} else {
				transaction.Discount = *input.Discount
			}

			var total float64
			for _, item := range transaction.Items {
				total += item.Subtotal
			}

			finalTotal := total - transaction.Discount
			if finalTotal < 0 {
				finalTotal = 0
			}
			transaction.Total = finalTotal
		}

		if oldStatus == "draft" && transaction.Status == "completed" {
			transaction.CreatedAt = time.Now()
			transaction.CashierID = userID

			var err error
			_, err = deductStockForTransaction(tx, storeID, transaction.Items, transaction.ID, userID, "Sold in transaction (Draft to Completed)")
			if err != nil {
				return err
			}
		}

		if err := tx.Save(&transaction).Error; err != nil {
			return err
		}

		description := fmt.Sprintf("Transaction #%d updated", transaction.ID)
		if err := log.CreateTransactionAuditLog(
			tx,
			"update",
			transaction.ID,
			&oldCopy,
			&transaction,
			userID,
			clientIP,
			description,
		); err != nil {
			return errors.New("failed to create audit log")
		}

		return nil
	})

	if err != nil {
		return nil, err
	}

	// We might want to handle warnings in the controller for this endpoint as well in the future,
	// but for now we just return the transaction successfully.
	return &transaction, nil
}

func (s *transactionService) GetTransactions(storeID uint, filter dtos.TransactionFilter) (*dtos.TransactionListResponse, error) {
	var transactions []models.Transaction
	var total int64

	db := config.DB.Model(&models.Transaction{})
	if storeID > 0 {
		db = db.Where("store_id = ?", storeID)
	}

	if filter.Date != "" {
		start, _ := time.ParseInLocation("2006-01-02", filter.Date, time.Local)
		startWindow := start.Add(-7 * 24 * time.Hour)
		endWindow := start.Add(7 * 24 * time.Hour)
		db = db.Where("created_at >= ? AND created_at < ?", startWindow, endWindow)
	}

	if filter.Status != "" {
		db = db.Where("status = ?", filter.Status)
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

	if err := db.Preload("Items.Item").
		Order("created_at DESC").
		Limit(filter.Limit).
		Offset(offset).
		Find(&transactions).Error; err != nil {
		return nil, err
	}

	return &dtos.TransactionListResponse{
		Data:       transactions,
		Page:       filter.Page,
		Limit:      filter.Limit,
		Total:      total,
		TotalPages: int((total + int64(filter.Limit) - 1) / int64(filter.Limit)),
	}, nil
}

func (s *transactionService) GetTransactionHistory(storeID uint, filter dtos.TransactionFilter) (*dtos.TransactionListResponse, error) {
	var transactions []models.Transaction
	var total int64

	db := config.DB.Model(&models.Transaction{}).
		Where("status IN ?", []string{"completed", "refunded"})
	if storeID > 0 {
		db = db.Where("store_id = ?", storeID)

		var store models.Store
		if err := config.DB.Select("tier").First(&store, storeID).Error; err == nil {
			if store.Tier == "" || store.Tier == "free" {
				cutoff := time.Now().AddDate(0, 0, -14)
				db = db.Where("created_at >= ?", cutoff)

				if filter.StartDate != "" {
					start, err := time.ParseInLocation("2006-01-02", filter.StartDate, time.Local)
					if err == nil && start.Before(cutoff) {
						filter.StartDate = cutoff.Format("2006-01-02")
					}
				}
				if filter.Date != "" {
					date, err := time.ParseInLocation("2006-01-02", filter.Date, time.Local)
					if err == nil && date.Before(cutoff) {
						filter.Date = cutoff.Format("2006-01-02")
					}
				}
			}
		}
	}

	if filter.StartDate != "" {
		start, _ := time.ParseInLocation("2006-01-02", filter.StartDate, time.Local)
		end := start.Add(24 * time.Hour)
		db = db.Where("created_at >= ? AND created_at < ?", start, end)
	}

	// Support for history by date specifically if Date is set but StartDate isn't
	if filter.Date != "" && filter.StartDate == "" {
		start, err := time.ParseInLocation("2006-01-02", filter.Date, time.Local)
		if err == nil {
			end := start.Add(24 * time.Hour)
			db = db.Where("created_at >= ? AND created_at < ?", start, end)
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

	if err := db.Preload("Items.Item").
		Order("created_at DESC").
		Limit(filter.Limit).
		Offset(offset).
		Find(&transactions).Error; err != nil {
		return nil, err
	}

	return &dtos.TransactionListResponse{
		Data:       transactions,
		Page:       filter.Page,
		Limit:      filter.Limit,
		Total:      total,
		TotalPages: int((total + int64(filter.Limit) - 1) / int64(filter.Limit)),
	}, nil
}

func (s *transactionService) GetTransactionByID(storeID uint, id string) (*models.Transaction, error) {
	var transaction models.Transaction
	query := config.DB.Preload("Items.Item")
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&transaction, id).Error; err != nil {
		return nil, errors.New("transaction not found")
	}
	return &transaction, nil
}

func (s *transactionService) DeleteDraft(storeID uint, id string, userID *uint, clientIP string) error {
	var transaction models.Transaction
	query := config.DB
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&transaction, id).Error; err != nil {
		return errors.New("transaction not found")
	}

	if transaction.Status != "draft" {
		return errors.New("only draft can be deleted")
	}

	txCopy := transaction

	if err := config.DB.Delete(&transaction).Error; err != nil {
		return errors.New("failed to delete")
	}

	description := fmt.Sprintf("Transaction #%d deleted", txCopy.ID)
	_ = log.CreateTransactionAuditLog(
		config.DB,
		"delete",
		txCopy.ID,
		&txCopy,
		nil,
		userID,
		clientIP,
		description,
	)

	return nil
}

func (s *transactionService) RefundTransaction(storeID uint, id string, userID *uint, clientIP string) (*models.Transaction, error) {
	var transaction models.Transaction

	err := config.DB.Transaction(func(tx *gorm.DB) error {
		query := tx.Clauses(clause.Locking{Strength: "UPDATE"}).Preload("Items.Item")
		if storeID > 0 {
			query = query.Where("store_id = ?", storeID)
		}
		if err := query.First(&transaction, id).Error; err != nil {
			return errors.New("transaction not found")
		}

		if transaction.Status != "completed" {
			return errors.New("only completed transactions can be refunded")
		}

		for _, tItem := range transaction.Items {
			var item models.Item
			if err := tx.Clauses(clause.Locking{Strength: "UPDATE"}).First(&item, tItem.ItemID).Error; err != nil {
				// If we can't find the item during refund, we might still want to proceed or fail.
				// Fail safe approach: return error
				return err
			}

			if item.IsStockManaged == nil || !*item.IsStockManaged {
				continue
			}

			item.Stock += tItem.Quantity
			if err := tx.Save(&item).Error; err != nil {
				return err
			}

			// Inventory Log (Refund)
			invService := NewInventoryService()
			change := tItem.Quantity // Refund is positive (stock returns)
			ref := fmt.Sprintf("TX-%d (REFUND)", transaction.ID)
			note := "Refunded transaction"

			if err := invService.LogStockChange(tx, storeID, tItem.ItemID, change, "refund", ref, userID, note); err != nil {
				return err
			}
		}

		transaction.Status = "refunded"
		transaction.Payment = nil
		transaction.Change = nil

		if err := tx.Save(&transaction).Error; err != nil {
			return err
		}

		return nil
	})

	if err != nil {
		return nil, err
	}

	return &transaction, nil
}

// Helper to deduct stock, log stock changes, and calculate stock warnings
func deductStockForTransaction(tx *gorm.DB, storeID uint, items []models.TransactionItem, transactionID uint, userID *uint, note string) ([]string, error) {
	var warnings []string
	invService := NewInventoryService()

	for _, tItem := range items {
		var item models.Item
		q := tx.Clauses(clause.Locking{Strength: "UPDATE"})
		if storeID > 0 {
			q = q.Where("store_id = ?", storeID)
		}
		if err := q.First(&item, tItem.ItemID).Error; err != nil {
			return nil, err
		}

		if item.IsStockManaged == nil || !*item.IsStockManaged {
			continue
		}

		if item.Stock < tItem.Quantity {
			warnings = append(warnings,
				fmt.Sprintf(
					"Warning: Item '%s' stock insufficient (current: %d, required: %d)",
					item.Name, item.Stock, tItem.Quantity,
				),
			)
			item.Stock = 0
		} else {
			item.Stock -= tItem.Quantity
		}

		if err := tx.Save(&item).Error; err != nil {
			return nil, err
		}

		change := -tItem.Quantity
		ref := fmt.Sprintf("TX-%d", transactionID)
		if err := invService.LogStockChange(tx, storeID, tItem.ItemID, change, "sale", ref, userID, note); err != nil {
			return nil, err
		}
	}

	return warnings, nil
}
