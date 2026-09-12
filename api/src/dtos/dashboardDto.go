package dtos

type TopItem struct {
	ItemID   uint   `json:"item_id"`
	Name     string `json:"name"`
	Quantity int64  `json:"quantity"`
}

type DashboardStats struct {
	TodayProfit       float64   `json:"today_profit"`
	MonthlyProfit     float64   `json:"monthly_profit"`
	TodayOmzet        float64   `json:"today_omzet"`
	MonthlyOmzet      float64   `json:"monthly_omzet"`
	TodayGrossOmzet   float64   `json:"today_gross_omzet"`
	MonthlyGrossOmzet float64   `json:"monthly_gross_omzet"`
	TodayKasbon       float64   `json:"today_kasbon"`
	MonthlyKasbon     float64   `json:"monthly_kasbon"`
	TodayTransactions int64     `json:"today_transactions"`
	LowStock          int64     `json:"low_stock"`
	TopSellingItems   []TopItem `json:"top_selling_items"`
}
