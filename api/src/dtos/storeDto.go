package dtos

import "kd-api/src/models"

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
}

type StoreListResponse struct {
	Data []models.Store `json:"data"`
}
