package models

import "time"

type POBillItem struct {
	ID        uint      `gorm:"primaryKey" json:"id"`
	POBillID  uint      `gorm:"not null;index" json:"po_bill_id"`
	ItemID    uint      `gorm:"not null;index" json:"item_id"`
	ItemName  string    `gorm:"type:varchar(255);not null" json:"item_name"`
	Quantity  int       `gorm:"not null" json:"quantity"`
	CostPrice float64   `gorm:"type:decimal(15,2);not null" json:"cost_price"`
	Subtotal  float64   `gorm:"type:decimal(15,2);not null" json:"subtotal"`
	CreatedAt time.Time `gorm:"autoCreateTime" json:"created_at"`
	UpdatedAt time.Time `gorm:"autoUpdateTime" json:"updated_at"`

	// Relations
	Item *Item `gorm:"foreignKey:ItemID" json:"item,omitempty"`
}
