package dtos

type POBillItemInput struct {
	ItemID    uint    `json:"item_id" binding:"required"`
	ItemName  string  `json:"item_name"`
	Quantity  int     `json:"quantity" binding:"required,gt=0"`
	CostPrice float64 `json:"cost_price" binding:"required,gte=0"`
}

type CreatePOBillInput struct {
	InvoiceNumber string            `json:"invoice_number"`
	VendorName    string            `json:"vendor_name" binding:"required"`
	Amount        float64           `json:"amount" binding:"required,gt=0"`
	ReceivedDate  string            `json:"received_date" binding:"required"` // Format: YYYY-MM-DD
	DueDate       string            `json:"due_date" binding:"required"`      // Format: YYYY-MM-DD
	ReceiptImage  string            `json:"receipt_image"`
	Notes         string            `json:"notes"`
	Items         []POBillItemInput `json:"items"`
}

type UpdatePOBillInput struct {
	InvoiceNumber *string            `json:"invoice_number"`
	VendorName    *string            `json:"vendor_name"`
	Amount        *float64           `json:"amount"`
	ReceivedDate  *string            `json:"received_date"`
	DueDate       *string            `json:"due_date"`
	ReceiptImage  *string            `json:"receipt_image"`
	Notes         *string            `json:"notes"`
	Status        *string            `json:"status"`
	Items         *[]POBillItemInput `json:"items"`
}

type POBillFilter struct {
	Page     int    `json:"page"`
	PageSize int    `json:"page_size"`
	Status   string `json:"status"`
	SortBy   string `json:"sort_by"`
}

type POBillListResponse struct {
	Data interface{}    `json:"data"`
	Meta PaginationMeta `json:"meta"`
}
