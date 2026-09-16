package models

import (
	"time"

	"gorm.io/gorm"
)

type Item struct {
	ID             uint           `gorm:"primaryKey" json:"id"`
	StoreID        uint           `gorm:"not null;index;uniqueIndex:idx_store_item_name" json:"store_id"`
	Name           string         `gorm:"type:varchar(100);not null;uniqueIndex:idx_store_item_name" json:"name"`
	SKU            *string        `gorm:"type:varchar(255);index" json:"sku,omitempty"`
	Description    *string        `gorm:"type:text" json:"description,omitempty"`
	Stock          int            `gorm:"not null;default:0" json:"stock"`
	IsStockManaged *bool          `gorm:"not null;default:true" json:"is_stock_managed"`
	BuyPrice       float64        `gorm:"not null" json:"buy_price"`
	Price          float64        `gorm:"not null" json:"price"`
	ImageURL       *string        `gorm:"type:varchar(255)" json:"image_url,omitempty" nullable:"true"`
	Categories     []Category     `gorm:"many2many:item_categories;" json:"categories,omitempty"`
	CreatedAt      time.Time      `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt      time.Time      `gorm:"autoUpdateTime" json:"updated_at"`
	DeletedAt      gorm.DeletedAt `gorm:"index" json:"-"`
}
