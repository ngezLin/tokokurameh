package services

import (
	"errors"
	"time"
	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"

	"gorm.io/gorm"
)

type CashSessionService interface {
	OpenCashSession(storeID uint, input dtos.OpenCashSessionInput, userID uint) (*models.CashSession, error)
	GetCurrentSession(storeID uint, userID uint) (*models.CashSession, error)
	CloseCashSession(storeID uint, input dtos.CloseCashSessionInput, userID uint) (*models.CashSession, error)
	GetSessionHistory(storeID uint, filter dtos.CashSessionHistoryFilter, userID uint) (*dtos.CashSessionListResponse, error)
}

type cashSessionService struct{}

func NewCashSessionService() CashSessionService {
	return &cashSessionService{}
}

func (s *cashSessionService) OpenCashSession(storeID uint, input dtos.OpenCashSessionInput, userID uint) (*models.CashSession, error) {
	// Check if the store allows cash sessions
	if storeID > 0 {
		var store models.Store
		if err := config.DB.First(&store, storeID).Error; err == nil {
			if !store.IsCashSessionEnabled {
				return nil, errors.New("cash sessions are disabled for this store")
			}
		}
	}

	var existing models.CashSession
	query := config.DB.Where("user_id = ? AND status = 'open'", userID)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	err := query.First(&existing).Error

	if err == nil {
		return nil, errors.New("cash session is still open")
	}

	if err != gorm.ErrRecordNotFound {
		return nil, err
	}

	session := models.CashSession{
		StoreID:     storeID,
		UserID:      userID,
		OpeningCash: input.OpeningCash,
		Status:      "open",
		OpenedAt:    time.Now(),
	}

	if err := config.DB.Create(&session).Error; err != nil {
		return nil, err
	}

	return &session, nil
}

func (s *cashSessionService) GetCurrentSession(storeID uint, userID uint) (*models.CashSession, error) {
	var session models.CashSession
	query := config.DB.Where("user_id = ? AND status = 'open'", userID)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&session).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			return nil, errors.New("no active cash session")
		}
		return nil, err
	}
	return &session, nil
}

func (s *cashSessionService) CloseCashSession(storeID uint, input dtos.CloseCashSessionInput, userID uint) (*models.CashSession, error) {
	var session models.CashSession
	query := config.DB.Where("user_id = ? AND status = 'open'", userID)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&session).Error; err != nil {
		return nil, errors.New("no open cash session")
	}

	var result struct {
		TotalCashIn float64
		TotalChange float64
	}

	txQuery := config.DB.Model(&models.Transaction{}).
		Select(
			"COALESCE(SUM(payment), 0) AS total_cash_in, "+
				"COALESCE(SUM(`change`), 0) AS total_change",
		).
		Where(
			"payment_type = ? AND status = ? AND cashier_id = ? AND created_at BETWEEN ? AND ?",
			"cash", "completed", session.UserID, session.OpenedAt, time.Now(),
		)
	if storeID > 0 {
		txQuery = txQuery.Where("store_id = ?", storeID)
	}
	if err := txQuery.Scan(&result).Error; err != nil {
		return nil, err
	}

	expected := session.OpeningCash +
		result.TotalCashIn -
		result.TotalChange

	diff := input.ClosingCash - expected

	session.TotalCashIn = result.TotalCashIn
	session.TotalChange = result.TotalChange
	session.ExpectedCash = expected
	session.ClosingCash = &input.ClosingCash
	session.Difference = &diff
	session.Status = "closed"

	now := time.Now()
	session.ClosedAt = &now

	if err := config.DB.Save(&session).Error; err != nil {
		return nil, err
	}

	return &session, nil
}

func (s *cashSessionService) GetSessionHistory(storeID uint, filter dtos.CashSessionHistoryFilter, userID uint) (*dtos.CashSessionListResponse, error) {
	if filter.Page < 1 {
		filter.Page = 1
	}
	if filter.PageSize < 1 {
		filter.PageSize = 10
	}

	offset := (filter.Page - 1) * filter.PageSize

	var sessions []models.CashSession
	var total int64

	query := config.DB.Model(&models.CashSession{}).Where("user_id = ?", userID)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}

	if filter.StartDate != "" {
		query = query.Where("opened_at >= ?", filter.StartDate+" 00:00:00")
	}

	if filter.EndDate != "" {
		query = query.Where("opened_at <= ?", filter.EndDate+" 23:59:59")
	}

	query.Count(&total)

	err := query.Order("opened_at desc").
		Limit(filter.PageSize).
		Offset(offset).
		Find(&sessions).Error

	if err != nil {
		return nil, err
	}

	return &dtos.CashSessionListResponse{
		Data:       sessions,
		Total:      total,
		Page:       filter.Page,
		PageSize:   filter.PageSize,
		TotalPages: int(float64(total)/float64(filter.PageSize) + 0.99),
	}, nil
}
