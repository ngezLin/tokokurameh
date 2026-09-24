package models

import "time"

type SubscriptionLog struct {
	ID             uint      `gorm:"primaryKey" json:"id"`
	StoreID        uint      `gorm:"not null;index" json:"store_id"`
	Tier           string    `gorm:"type:varchar(20);not null" json:"tier"`
	Action         string    `gorm:"type:varchar(50);not null" json:"action"` // 'activated', 'renewed', 'expired', 'upgraded'
	DurationMonths int       `gorm:"default:0" json:"duration_months"`
	Amount         float64   `gorm:"type:decimal(15,2);default:0" json:"amount"`
	Notes          string    `gorm:"type:text" json:"notes,omitempty"`
	AdminUserID    *uint     `json:"admin_user_id,omitempty"`
	CreatedAt      time.Time `gorm:"autoCreateTime" json:"created_at"`

	// Relations
	Store Store `gorm:"foreignKey:StoreID" json:"store,omitempty"`
	User  *User `gorm:"foreignKey:AdminUserID" json:"admin_user,omitempty"`
}
