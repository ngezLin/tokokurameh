package services

import (
	"errors"
	"strconv"
	"time"
	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils/pagination"

	"gorm.io/gorm"
	"gorm.io/gorm/clause"
)

type POBillService interface {
	CreatePOBill(storeID uint, input dtos.CreatePOBillInput) (*models.POBill, error)
	GetPOBills(storeID uint, filter dtos.POBillFilter) (*dtos.POBillListResponse, error)
	GetPOBillByID(storeID uint, id uint) (*models.POBill, error)
	UpdatePOBill(storeID uint, id uint, input dtos.UpdatePOBillInput) (*models.POBill, error)
	MarkAsPaid(storeID uint, id uint) (*models.POBill, error)
	ReceivePOBill(storeID uint, id uint) (*models.POBill, error)
	DeletePOBill(storeID uint, id uint) error
}

type poBillService struct{}

func NewPOBillService() POBillService {
	return &poBillService{}
}

func (s *poBillService) processPOBillStockIncrement(tx *gorm.DB, bill *models.POBill) error {
	var lockedBill models.POBill
	if err := tx.Clauses(clause.Locking{Strength: "UPDATE"}).Preload("Items").First(&lockedBill, bill.ID).Error; err != nil {
		return err
	}
	if lockedBill.IsReceived {
		*bill = lockedBill
		return nil
	}
	*bill = lockedBill

	for _, pItem := range bill.Items {
		var catalogItem models.Item
		if err := tx.Clauses(clause.Locking{Strength: "UPDATE"}).Where("id = ? AND store_id = ?", pItem.ItemID, bill.StoreID).First(&catalogItem).Error; err != nil {
			continue // Item may have been removed from store catalog
		}

		newStock := catalogItem.Stock + pItem.Quantity
		catalogItem.Stock = newStock
		if pItem.CostPrice > 0 {
			catalogItem.BuyPrice = pItem.CostPrice
		}

		if err := tx.Save(&catalogItem).Error; err != nil {
			return err
		}

		invLog := models.InventoryLog{
			StoreID:     bill.StoreID,
			ItemID:      pItem.ItemID,
			Change:      pItem.Quantity,
			FinalStock:  newStock,
			Type:        "restock",
			ReferenceID: bill.InvoiceNumber,
			Note:        "PO Restock: " + bill.VendorName,
		}
		if err := tx.Create(&invLog).Error; err != nil {
			return err
		}
	}

	now := time.Now()
	bill.IsReceived = true
	bill.ReceivedAt = &now
	return tx.Save(bill).Error
}

func (s *poBillService) checkAndProcessDueBills(storeID uint) {
	now := time.Now()
	today := time.Date(now.Year(), now.Month(), now.Day(), 23, 59, 59, 999999999, now.Location())

	var dueBills []models.POBill
	query := config.DB.Preload("Items").
		Where("is_received = ? AND received_date <= ?", false, today)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	query.Find(&dueBills)

	for i := range dueBills {
		if len(dueBills[i].Items) > 0 {
			_ = config.DB.Transaction(func(tx *gorm.DB) error {
				return s.processPOBillStockIncrement(tx, &dueBills[i])
			})
		}
	}
}

func (s *poBillService) CreatePOBill(storeID uint, input dtos.CreatePOBillInput) (*models.POBill, error) {
	receivedDate, err := time.Parse("2006-01-02", input.ReceivedDate)
	if err != nil {
		return nil, errors.New("received_date format must be YYYY-MM-DD")
	}

	dueDate, err := time.Parse("2006-01-02", input.DueDate)
	if err != nil {
		return nil, errors.New("due_date format must be YYYY-MM-DD")
	}

	var bill models.POBill

	err = config.DB.Transaction(func(tx *gorm.DB) error {
		invoiceNum := input.InvoiceNumber
		if invoiceNum == "" {
			// Use temporary invoice number to satisfy NOT NULL constraint
			invoiceNum = "PO-TEMP-" + strconv.FormatInt(time.Now().UnixNano(), 10)
		}

		bill = models.POBill{
			StoreID:       storeID,
			InvoiceNumber: invoiceNum,
			VendorName:    input.VendorName,
			Amount:        input.Amount,
			ReceivedDate:  receivedDate,
			DueDate:       dueDate,
			Status:        "pending",
			ReceiptImage:  input.ReceiptImage,
			Notes:         input.Notes,
			IsReceived:    false,
		}

		if err := tx.Create(&bill).Error; err != nil {
			return err
		}

		if input.InvoiceNumber == "" {
			bill.InvoiceNumber = "PO-" + strconv.FormatUint(uint64(bill.ID), 10)
			if err := tx.Save(&bill).Error; err != nil {
				return err
			}
		}

		// Create PO Bill items if provided
		var billItems []models.POBillItem
		for _, itemInput := range input.Items {
			var catalogItem models.Item
			if err := tx.Where("id = ? AND store_id = ?", itemInput.ItemID, storeID).First(&catalogItem).Error; err != nil {
				return errors.New("Product not found in this store")
			}

			itemName := itemInput.ItemName
			if itemName == "" {
				itemName = catalogItem.Name
			}

			subtotal := float64(itemInput.Quantity) * itemInput.CostPrice
			pItem := models.POBillItem{
				POBillID:  bill.ID,
				ItemID:    itemInput.ItemID,
				ItemName:  itemName,
				Quantity:  itemInput.Quantity,
				CostPrice: itemInput.CostPrice,
				Subtotal:  subtotal,
			}
			if err := tx.Create(&pItem).Error; err != nil {
				return err
			}
			billItems = append(billItems, pItem)
		}
		bill.Items = billItems

		// D-Day check: if received_date <= today, automatically restock!
		now := time.Now()
		today := time.Date(now.Year(), now.Month(), now.Day(), 23, 59, 59, 999999999, now.Location())
		if !receivedDate.After(today) && len(billItems) > 0 {
			if err := s.processPOBillStockIncrement(tx, &bill); err != nil {
				return err
			}
		}

		return nil
	})

	if err != nil {
		return nil, err
	}

	return &bill, nil
}

func (s *poBillService) GetPOBills(storeID uint, filter dtos.POBillFilter) (*dtos.POBillListResponse, error) {
	// Auto-process any pending bills whose D-Day (received_date) has arrived
	s.checkAndProcessDueBills(storeID)

	if filter.Page < 1 {
		filter.Page = 1
	}
	if filter.PageSize < 1 {
		filter.PageSize = 10
	}
	if filter.PageSize > 100 {
		filter.PageSize = 100
	}

	p := pagination.New(filter.Page, filter.PageSize)

	var bills []models.POBill
	var total int64

	query := config.DB.Model(&models.POBill{})
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}

	if filter.Status != "" {
		query = query.Where("status = ?", filter.Status)
	}

	if err := query.Count(&total).Error; err != nil {
		return nil, err
	}

	// Default sort by due_date ascending
	orderClause := "due_date ASC"
	if filter.SortBy == "received_date" {
		orderClause = "received_date DESC"
	} else if filter.SortBy == "amount_desc" {
		orderClause = "amount DESC"
	} else if filter.SortBy == "amount_asc" {
		orderClause = "amount ASC"
	}

	if err := query.
		Preload("Items").
		Preload("Items.Item").
		Order(orderClause).
		Offset(p.Offset).
		Limit(p.PageSize).
		Find(&bills).Error; err != nil {
		return nil, err
	}

	meta := dtos.PaginationMeta{
		Page:       p.Page,
		Limit:      p.PageSize,
		Total:      total,
		TotalPages: int((total + int64(p.PageSize) - 1) / int64(p.PageSize)),
	}

	return &dtos.POBillListResponse{
		Data: bills,
		Meta: meta,
	}, nil
}

func (s *poBillService) GetPOBillByID(storeID uint, id uint) (*models.POBill, error) {
	var bill models.POBill
	query := config.DB.Preload("Items").Preload("Items.Item")
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&bill, id).Error; err != nil {
		return nil, errors.New("PO bill not found")
	}
	return &bill, nil
}

func (s *poBillService) ReceivePOBill(storeID uint, id uint) (*models.POBill, error) {
	var bill models.POBill
	query := config.DB.Preload("Items")
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&bill, id).Error; err != nil {
		return nil, errors.New("PO bill not found")
	}

	if bill.IsReceived {
		return nil, errors.New("PO bill items have already been received")
	}

	err := config.DB.Transaction(func(tx *gorm.DB) error {
		return s.processPOBillStockIncrement(tx, &bill)
	})
	if err != nil {
		return nil, err
	}

	return &bill, nil
}

func (s *poBillService) UpdatePOBill(storeID uint, id uint, input dtos.UpdatePOBillInput) (*models.POBill, error) {
	var bill models.POBill
	query := config.DB.Preload("Items")
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&bill, id).Error; err != nil {
		return nil, errors.New("PO bill not found")
	}

	var receivedDateChanged bool
	var newReceivedDate time.Time

	if input.InvoiceNumber != nil {
		bill.InvoiceNumber = *input.InvoiceNumber
	}
	if input.VendorName != nil {
		bill.VendorName = *input.VendorName
	}
	if input.Amount != nil && *input.Amount > 0 {
		bill.Amount = *input.Amount
	}
	if input.ReceivedDate != nil {
		parsedDate, err := time.Parse("2006-01-02", *input.ReceivedDate)
		if err != nil {
			return nil, errors.New("received_date format must be YYYY-MM-DD")
		}
		bill.ReceivedDate = parsedDate
		receivedDateChanged = true
		newReceivedDate = parsedDate
	}
	if input.DueDate != nil {
		dueDate, err := time.Parse("2006-01-02", *input.DueDate)
		if err != nil {
			return nil, errors.New("due_date format must be YYYY-MM-DD")
		}
		bill.DueDate = dueDate
	}
	if input.ReceiptImage != nil {
		bill.ReceiptImage = *input.ReceiptImage
	}
	if input.Notes != nil {
		bill.Notes = *input.Notes
	}
	if input.Status != nil && (*input.Status == "paid" || *input.Status == "pending") {
		bill.Status = *input.Status
		if *input.Status == "paid" && bill.PaidDate == nil {
			now := time.Now()
			bill.PaidDate = &now
		} else if *input.Status == "pending" {
			bill.PaidDate = nil
		}
	}

	err := config.DB.Transaction(func(tx *gorm.DB) error {
		// Update items if provided and not yet received
		if input.Items != nil {
			if bill.IsReceived {
				return errors.New("Cannot modify items for an already received PO bill")
			}

			// Delete old items
			if err := tx.Where("po_bill_id = ?", bill.ID).Delete(&models.POBillItem{}).Error; err != nil {
				return err
			}

			var billItems []models.POBillItem
			for _, itemInput := range *input.Items {
				var catalogItem models.Item
				if err := tx.Where("id = ? AND store_id = ?", itemInput.ItemID, storeID).First(&catalogItem).Error; err != nil {
					return errors.New("Product not found in this store")
				}

				itemName := itemInput.ItemName
				if itemName == "" {
					itemName = catalogItem.Name
				}

				subtotal := float64(itemInput.Quantity) * itemInput.CostPrice
				pItem := models.POBillItem{
					POBillID:  bill.ID,
					ItemID:    itemInput.ItemID,
					ItemName:  itemName,
					Quantity:  itemInput.Quantity,
					CostPrice: itemInput.CostPrice,
					Subtotal:  subtotal,
				}
				if err := tx.Create(&pItem).Error; err != nil {
					return err
				}
				billItems = append(billItems, pItem)
			}
			bill.Items = billItems
		}

		if err := tx.Save(&bill).Error; err != nil {
			return err
		}

		// If unreceived and receivedDate changed or items changed, check if D-day has arrived
		if !bill.IsReceived && len(bill.Items) > 0 {
			checkDate := bill.ReceivedDate
			if receivedDateChanged {
				checkDate = newReceivedDate
			}
			now := time.Now()
			today := time.Date(now.Year(), now.Month(), now.Day(), 23, 59, 59, 999999999, now.Location())
			if !checkDate.After(today) {
				if err := s.processPOBillStockIncrement(tx, &bill); err != nil {
					return err
				}
			}
		}

		return nil
	})

	if err != nil {
		return nil, err
	}

	return &bill, nil
}

func (s *poBillService) MarkAsPaid(storeID uint, id uint) (*models.POBill, error) {
	var bill models.POBill
	query := config.DB.Preload("Items")
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&bill, id).Error; err != nil {
		return nil, errors.New("PO bill not found")
	}

	if bill.Status == "paid" {
		return nil, errors.New("PO bill is already paid")
	}

	bill.Status = "paid"
	now := time.Now()
	bill.PaidDate = &now

	if err := config.DB.Save(&bill).Error; err != nil {
		return nil, err
	}

	return &bill, nil
}

func (s *poBillService) DeletePOBill(storeID uint, id uint) error {
	var bill models.POBill
	query := config.DB
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&bill, id).Error; err != nil {
		return errors.New("PO bill not found")
	}

	if err := config.DB.Delete(&bill).Error; err != nil {
		return err
	}

	return nil
}
