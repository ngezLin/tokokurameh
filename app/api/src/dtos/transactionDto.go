package dtos

import "tokokurameh-api/src/models"

type TransactionItemInput struct {
	ItemID      uint     `json:"item_id" binding:"required,gt=0"`
	Quantity    int      `json:"quantity" binding:"required,gt=0"`
	CustomPrice *float64 `json:"customPrice,omitempty"`
}

type CreateTransactionInput struct {
	ID              *uint                  `json:"id,omitempty"`
	Status          string                 `json:"status"`
	PaymentAmount   *float64               `json:"paymentAmount,omitempty"`
	PaymentType     *string                `json:"paymentType,omitempty"`
	Note            *string                `json:"note,omitempty"`
	TransactionType *string                `json:"transaction_type,omitempty"`
	Discount        *float64               `json:"discount,omitempty"`
	Items           []TransactionItemInput `json:"items"`
}

type UpdateTransactionInput struct {
	Status          string   `json:"status"`
	Note            *string  `json:"note,omitempty"`
	TransactionType *string  `json:"transaction_type,omitempty"`
	Discount        *float64 `json:"discount,omitempty"`
}

type TransactionFilter struct {
	Page      int
	Limit     int
	StartDate string
	Date      string
	Status    string
}

type TransactionListResponse struct {
	Data       []models.Transaction `json:"data"`
	Page       int                  `json:"page"`
	Limit      int                  `json:"limit"`
	Total      int64                `json:"total"`
	TotalPages int                  `json:"totalPages"`
}
