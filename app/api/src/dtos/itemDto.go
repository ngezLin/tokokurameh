package dtos

import (
	"tokokurameh-api/src/models"
)

type ItemListResponse struct {
	Data interface{}    `json:"data"`
	Meta PaginationMeta `json:"meta"`
}

type CreateItemInput struct {
	Name           string  `json:"name" binding:"required"`
	SKU            *string `json:"sku"`
	Description    *string `json:"description"`
	Stock          int     `json:"stock"`
	IsStockManaged *bool   `json:"is_stock_managed"`
	BuyPrice       float64 `json:"buy_price"`
	Price          float64 `json:"price" binding:"required"`
	ImageURL       *string `json:"image_url"`
	CategoryIDs    []uint  `json:"category_ids"`
}

type UpdateItemInput struct {
	Name           string  `json:"name"`
	SKU            *string `json:"sku"`
	Description    *string `json:"description"`
	Stock          int     `json:"stock"`
	IsStockManaged *bool   `json:"is_stock_managed"`
	BuyPrice       float64 `json:"buy_price"`
	Price          float64 `json:"price"`
	ImageURL       *string `json:"image_url"`
	CategoryIDs    []uint  `json:"category_ids"`
}

type ItemFilter struct {
	Page            int
	PageSize        int
	Name            string
	SkipCount       bool
	MissingBuyPrice bool
}

type CSVExport struct {
	FileName string
	Content  []byte
}

type BulkCreateItemInput []models.Item
