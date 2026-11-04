package dtos

import (
	"time"
	"tokokurameh-api/src/models"
)

type CreateStoreInput struct {
	Name                 string  `json:"name" binding:"required"`
	Address              *string `json:"address"`
	Phone                *string `json:"phone"`
	IsCashSessionEnabled *bool   `json:"is_cash_session_enabled"`
	Tier                 *string `json:"tier"`
	MaxItems             *int    `json:"max_items"`
}

type UpdateStoreInput struct {
	Name                  *string    `json:"name"`
	Address               *string    `json:"address"`
	Phone                 *string    `json:"phone"`
	IsCashSessionEnabled  *bool      `json:"is_cash_session_enabled"`
	Tier                  *string    `json:"tier"`
	SubscriptionStatus    *string    `json:"subscription_status"`
	SubscriptionExpiresAt *time.Time `json:"subscription_expires_at"`
	MaxItems              *int       `json:"max_items"`
	BillingCycle          *string    `json:"billing_cycle"`
	BillingNote           *string    `json:"billing_note"`
	ReceiptFooter         *string    `json:"receipt_footer"`
	ReceiptLogoURL        *string    `json:"receipt_logo_url"`
}

type StoreListResponse struct {
	Data []models.Store `json:"data"`
}

type ApproveSubscriptionInput struct {
	Tier           string `json:"tier" binding:"required,oneof=pro max free"`
	DurationMonths int    `json:"duration_months" binding:"required"`
	Note           string `json:"note"`
}
