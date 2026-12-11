package dtos

import (
	"tokokurameh-api/src/models"
)

type CreateStoreInput struct {
	Name                 string  `json:"name" binding:"required"`
	Address              *string `json:"address"`
	Phone                *string `json:"phone"`
	IsCashSessionEnabled *bool   `json:"is_cash_session_enabled"`
}

type UpdateStoreInput struct {
	Name                 *string `json:"name"`
	Address              *string `json:"address"`
	Phone                *string `json:"phone"`
	IsCashSessionEnabled *bool   `json:"is_cash_session_enabled"`
	ReceiptFooter        *string `json:"receipt_footer"`
	ReceiptLogoURL       *string `json:"receipt_logo_url"`
}

type StoreActivationInput struct {
	IsActive *bool `json:"is_active" binding:"required"`
}

type StoreListResponse struct {
	Data []models.Store `json:"data"`
}
