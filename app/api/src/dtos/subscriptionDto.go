package dtos

import (
	"time"
)

type BankAccountInfo struct {
	BankName      string `json:"bank_name"`
	AccountNumber string `json:"account_number"`
	AccountHolder string `json:"account_holder"`
}

type SubscriptionPlan struct {
	Tier          string   `json:"tier"`
	Name          string   `json:"name"`
	MonthlyPrice  int64    `json:"monthly_price"`
	SixMonthPrice int64    `json:"six_month_price"`
	AnnualPrice   int64    `json:"annual_price"`
	MaxItems      int      `json:"max_items"`
	MaxUsers      int      `json:"max_users"`
	Features      []string `json:"features"`
}

type StoreSubscriptionStatusResponse struct {
	StoreID               uint               `json:"store_id"`
	StoreName             string             `json:"store_name"`
	Tier                  string             `json:"tier"`
	SubscriptionStatus    string             `json:"subscription_status"`
	SubscriptionExpiresAt *time.Time         `json:"subscription_expires_at,omitempty"`
	DaysRemaining         int                `json:"days_remaining"`
	IsExpired             bool               `json:"is_expired"`
	CurrentItemCount      int64              `json:"current_item_count"`
	MaxItems              int                `json:"max_items"`
	CurrentUserCount      int64              `json:"current_user_count"`
	MaxUsers              int                `json:"max_users"`
	CanCustomizeReceipt   bool               `json:"can_customize_receipt"`
	HistoryLimitDays      int                `json:"history_limit_days"`
	Plans                 []SubscriptionPlan `json:"plans"`
	BankAccounts          []BankAccountInfo  `json:"bank_accounts"`
	AdminWhatsApp         string             `json:"admin_whatsapp"`
}
