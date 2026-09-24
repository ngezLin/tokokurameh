package models

import (
	"time"

	"gorm.io/gorm"
)

type InventoryLog struct {
	ID          uint      `gorm:"primaryKey" json:"id"`
	StoreID     uint      `gorm:"not null;index" json:"store_id"`
	ItemID      uint      `gorm:"not null;index" json:"item_id"`
	Change      int       `gorm:"not null" json:"change"`      // Positive for IN, Negative for OUT
	FinalStock  int       `gorm:"not null" json:"final_stock"` // Stock after change
	Type        string    `gorm:"type:enum('sale','refund','adjustment','restock','audit','delete');not null" json:"type"`
	ReferenceID string    `gorm:"type:varchar(50)" json:"reference_id,omitempty"` // e.g., "TX-1001"
	Note        string    `gorm:"type:text" json:"note,omitempty"`
	UserID      *uint     `gorm:"index" json:"user_id,omitempty"` // Who caused the change
	CreatedAt   time.Time `gorm:"autoCreateTime;index" json:"created_at"`

	// Virtual compatibility fields for mobile clients
	QuantityChange int    `gorm:"-" json:"quantity_change"`
	Difference     int    `gorm:"-" json:"difference"`
	PreviousStock  int    `gorm:"-" json:"previous_stock"`
	NewStock       int    `gorm:"-" json:"new_stock"`
	Notes          string `gorm:"-" json:"notes"`
	Source         string `gorm:"-" json:"source"`

	// Relations
	Item Item  `gorm:"foreignKey:ItemID" json:"item"`
	User *User `gorm:"foreignKey:UserID" json:"user,omitempty"`
}

func (l *InventoryLog) AfterFind(tx *gorm.DB) (err error) {
	l.QuantityChange = l.Change
	l.Difference = l.Change
	l.NewStock = l.FinalStock
	l.PreviousStock = l.FinalStock - l.Change
	l.Notes = l.Note
	l.Source = l.ReferenceID
	if l.Source == "" {
		l.Source = l.Type
	}
	return nil
}

