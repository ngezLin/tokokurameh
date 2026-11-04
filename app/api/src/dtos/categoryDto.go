package dtos

import "tokokurameh-api/src/models"

type CategoryListResponse struct {
	Data []models.Category `json:"data"`
	Meta PaginationMeta    `json:"meta"`
}

type CreateCategoryInput struct {
	Name        string  `json:"name" binding:"required"`
	Description *string `json:"description"`
}

type UpdateCategoryInput struct {
	Name        string  `json:"name"`
	Description *string `json:"description"`
}

type CategoryFilter struct {
	Page     int
	PageSize int
	Name     string
}
