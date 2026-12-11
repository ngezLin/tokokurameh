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
	IsActive              bool           `gorm:"not null;default:true" json:"is_active"`
	ReceiptFooter         *string        `gorm:"type:varchar(255)" json:"receipt_footer,omitempty"`
	ReceiptLogoURL        *string        `gorm:"type:varchar(255)" json:"receipt_logo_url,omitempty"`
	CreatedAt             time.Time      `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt             time.Time      `gorm:"autoUpdateTime" json:"updated_at"`
	DeletedAt             gorm.DeletedAt `gorm:"index" json:"-"`
}
