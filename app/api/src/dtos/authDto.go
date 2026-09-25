package dtos

type LoginInput struct {
	Username string `json:"username" binding:"required"`
	Password string `json:"password" binding:"required"`
}

type AuthResponse struct {
	Message string `json:"message"`
	Token   string `json:"token"`
	Role    string `json:"role"`
	StoreID *uint  `json:"store_id,omitempty"`
}

type RegisterTenantInput struct {
	StoreName    string  `json:"store_name" binding:"required"`
	OwnerName    string  `json:"owner_name"`
	Username     string  `json:"username" binding:"required"`
	Password     string  `json:"password" binding:"required,min=6"`
	Phone        *string `json:"phone,omitempty"`
	Address      *string `json:"address,omitempty"`
	CategoryType string  `json:"category_type,omitempty"`
}

