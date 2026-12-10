package models

import (
	"time"

	"gorm.io/gorm"
)

type Transaction struct {
	ID                uint              `gorm:"primaryKey" json:"id"`
	StoreID           uint              `gorm:"not null;index;uniqueIndex:idx_transaction_store_idempotency" json:"store_id"`
	CashierID         *uint             `gorm:"index" json:"-"`
	IdempotencyKey    *string           `gorm:"size:128;uniqueIndex:idx_transaction_store_idempotency" json:"-"`
	IdempotencyDigest *string           `gorm:"size:64" json:"-"`
	Status            string            `gorm:"type:enum('draft','completed','refunded');default:'draft'" json:"status"`
	Total             float64           `gorm:"not null;default:0" json:"total"`
	Discount          float64           `gorm:"default:0" json:"discount"`
	Payment           *float64          `json:"payment,omitempty"`
	Change            *float64          `json:"change,omitempty"`
	PaymentType       *string           `gorm:"type:enum('cash','qris','transfer','debit','credit','kasbon')" json:"payment_type,omitempty"`
	Items             []TransactionItem `json:"items"`
	Note              *string           `gorm:"type:text" json:"note,omitempty"`
	TransactionType   string            `gorm:"type:enum('onsite','deliver');default:'onsite'" json:"transaction_type"`

	CreatedAt time.Time      `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt time.Time      `gorm:"autoUpdateTime" json:"updated_at"`
	DeletedAt gorm.DeletedAt `gorm:"index" json:"-"`
}
