package models

type User struct {
	ID       uint   `json:"id"`
	Username string `json:"username"`
	Password string `json:"-"`
	Role     string `json:"role" gorm:"type:enum('admin','cashier','owner','dev');default:'cashier'"`
	StoreID  *uint  `json:"store_id,omitempty"`
	Store    *Store `gorm:"foreignKey:StoreID" json:"store,omitempty"`
}
