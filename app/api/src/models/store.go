package models

import (
	"gorm.io/gorm"
	"time"
)

type Store struct {
	ID                    uint           `gorm:"primaryKey" json:"id"`
	Name                  string         `gorm:"type:varchar(100);not null" json:"name"`
	Address               *string        `gorm:"type:text" json:"address,omitempty"`
	Phone                 *string        `gorm:"type:varchar(50)" json:"phone,omitempty"`
	IsCashSessionEnabled  bool           `gorm:"not null;default:true" json:"is_cash_session_enabled"`
	Tier                  string         `gorm:"type:enum('free','pro','max');default:'free';not null" json:"tier"`
	SubscriptionStatus    string         `gorm:"type:enum('active','expired','trial');default:'active';not null" json:"subscription_status"`
	SubscriptionExpiresAt *time.Time     `json:"subscription_expires_at,omitempty"`
	MaxItems              int            `gorm:"default:100;not null" json:"max_items"`
	BillingCycle          *string        `gorm:"type:varchar(20)" json:"billing_cycle,omitempty"`
	BillingNote           *string        `gorm:"type:varchar(255)" json:"billing_note,omitempty"`
	ReceiptFooter         *string        `gorm:"type:varchar(255)" json:"receipt_footer,omitempty"`
	ReceiptLogoURL        *string        `gorm:"type:varchar(255)" json:"receipt_logo_url,omitempty"`
	CreatedAt             time.Time      `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt             time.Time      `gorm:"autoUpdateTime" json:"updated_at"`
	DeletedAt             gorm.DeletedAt `gorm:"index" json:"-"`
}
