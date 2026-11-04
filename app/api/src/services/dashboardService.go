package services

import (
	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
	"time"
)

type DashboardService interface {
	GetDashboardStats(storeID uint) (*dtos.DashboardStats, error)
}

type dashboardService struct{}

func NewDashboardService() DashboardService {
	return &dashboardService{}
}

func (s *dashboardService) GetDashboardStats(storeID uint) (*dtos.DashboardStats, error) {
	var todayProfit float64
	var monthlyProfit float64
	var todayOmzet float64
	var monthlyOmzet float64
	var todayTransactions int64
	var lowStock int64
	var topItems []dtos.TopItem

	now := time.Now()
	todayStart := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, now.Location())
	todayEnd := todayStart.AddDate(0, 0, 1)

	monthStart := time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, now.Location())
	monthEnd := monthStart.AddDate(0, 1, 0)

	// Calculate today's profit and omzet using SQL aggregation (no loading into Go memory)
	var todayResult struct {
		Profit     float64
		Omzet      float64
		GrossOmzet float64
		Kasbon     float64
	}
	queryToday := config.DB.Model(&models.TransactionItem{}).
		Select(
			"COALESCE(SUM(CASE WHEN items.buy_price > 0 AND (transactions.payment_type IS NULL OR transactions.payment_type != 'kasbon') THEN transaction_items.quantity * (transaction_items.price - items.buy_price) ELSE 0 END), 0) AS profit, "+
				"COALESCE(SUM(CASE WHEN transactions.payment_type IS NULL OR transactions.payment_type != 'kasbon' THEN transaction_items.quantity * transaction_items.price ELSE 0 END), 0) AS omzet, "+
				"COALESCE(SUM(transaction_items.quantity * transaction_items.price), 0) AS gross_omzet, "+
				"COALESCE(SUM(CASE WHEN transactions.payment_type = 'kasbon' THEN transaction_items.quantity * transaction_items.price ELSE 0 END), 0) AS kasbon",
		).
		Joins("JOIN transactions ON transactions.id = transaction_items.transaction_id").
		Joins("JOIN items ON items.id = transaction_items.item_id").
		Where("transactions.status = ? AND transactions.created_at >= ? AND transactions.created_at < ? AND transactions.deleted_at IS NULL", "completed", todayStart, todayEnd)

	if storeID > 0 {
		queryToday = queryToday.Where("transactions.store_id = ?", storeID)
	}

	if err := queryToday.Scan(&todayResult).Error; err != nil {
		return nil, err
	}
	todayProfit = todayResult.Profit
	todayOmzet = todayResult.Omzet

	// Calculate monthly profit and omzet using SQL aggregation
	var monthlyResult struct {
		Profit     float64
		Omzet      float64
		GrossOmzet float64
		Kasbon     float64
	}
	queryMonthly := config.DB.Model(&models.TransactionItem{}).
		Select(
			"COALESCE(SUM(CASE WHEN items.buy_price > 0 AND (transactions.payment_type IS NULL OR transactions.payment_type != 'kasbon') THEN transaction_items.quantity * (transaction_items.price - items.buy_price) ELSE 0 END), 0) AS profit, "+
				"COALESCE(SUM(CASE WHEN transactions.payment_type IS NULL OR transactions.payment_type != 'kasbon' THEN transaction_items.quantity * transaction_items.price ELSE 0 END), 0) AS omzet, "+
				"COALESCE(SUM(transaction_items.quantity * transaction_items.price), 0) AS gross_omzet, "+
				"COALESCE(SUM(CASE WHEN transactions.payment_type = 'kasbon' THEN transaction_items.quantity * transaction_items.price ELSE 0 END), 0) AS kasbon",
		).
		Joins("JOIN transactions ON transactions.id = transaction_items.transaction_id").
		Joins("JOIN items ON items.id = transaction_items.item_id").
		Where("transactions.status = ? AND transactions.created_at >= ? AND transactions.created_at < ? AND transactions.deleted_at IS NULL", "completed", monthStart, monthEnd)

	if storeID > 0 {
		queryMonthly = queryMonthly.Where("transactions.store_id = ?", storeID)
	}

	if err := queryMonthly.Scan(&monthlyResult).Error; err != nil {
		return nil, err
	}
	monthlyProfit = monthlyResult.Profit
	monthlyOmzet = monthlyResult.Omzet

	// Count today's transactions
	queryTodayTrans := config.DB.Model(&models.Transaction{}).
		Where("status = ? AND created_at >= ? AND created_at < ?", "completed", todayStart, todayEnd)

	if storeID > 0 {
		queryTodayTrans = queryTodayTrans.Where("store_id = ?", storeID)
	}

	if err := queryTodayTrans.Count(&todayTransactions).Error; err != nil {
		return nil, err
	}

	// Count low stock items (<5)
	queryLowStock := config.DB.Model(&models.Item{}).Where("stock < ?", 5)
	if storeID > 0 {
		queryLowStock = queryLowStock.Where("store_id = ?", storeID)
	}
	if err := queryLowStock.Count(&lowStock).Error; err != nil {
		return nil, err
	}

	// Get top selling items (top 5) using JOIN to fetch names directly in a single query
	queryTopItems := config.DB.Model(&models.TransactionItem{}).
		Select("transaction_items.item_id, items.name, SUM(transaction_items.quantity) as quantity").
		Joins("JOIN transactions ON transactions.id = transaction_items.transaction_id").
		Joins("JOIN items ON items.id = transaction_items.item_id").
		Where("transactions.status = ? AND transactions.deleted_at IS NULL", "completed")

	if storeID > 0 {
		queryTopItems = queryTopItems.Where("transactions.store_id = ?", storeID)
	}

	if err := queryTopItems.
		Group("transaction_items.item_id, items.name").
		Order("quantity desc").
		Limit(5).
		Scan(&topItems).Error; err != nil {
		return nil, err
	}

	return &dtos.DashboardStats{
		TodayProfit:       todayProfit,
		MonthlyProfit:     monthlyProfit,
		TodayOmzet:        todayOmzet,
		MonthlyOmzet:      monthlyOmzet,
		TodayGrossOmzet:   todayResult.GrossOmzet,
		MonthlyGrossOmzet: monthlyResult.GrossOmzet,
		TodayKasbon:       todayResult.Kasbon,
		MonthlyKasbon:     monthlyResult.Kasbon,
		TodayTransactions: todayTransactions,
		LowStock:          lowStock,
		TopSellingItems:   topItems,
	}, nil
}
