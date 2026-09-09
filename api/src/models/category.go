package models

import (
	"time"

	"gorm.io/gorm"
)

type Category struct {
	ID          uint           `gorm:"primaryKey" json:"id"`
	StoreID     uint           `gorm:"not null;index;uniqueIndex:idx_store_category_name" json:"store_id"`
	Name        string         `gorm:"type:varchar(100);not null;uniqueIndex:idx_store_category_name" json:"name"`
	Description *string        `gorm:"type:text" json:"description,omitempty"`
	Items       []Item         `gorm:"many2many:item_categories;" json:"items,omitempty"`
	CreatedAt   time.Time      `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt   time.Time      `gorm:"autoUpdateTime" json:"updated_at"`
	DeletedAt   gorm.DeletedAt `gorm:"index" json:"-"`
}
