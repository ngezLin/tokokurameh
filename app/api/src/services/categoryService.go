package services

import (
	"strings"
	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils/pagination"
)

type CategoryService interface {
	GetCategories(storeID uint, filter dtos.CategoryFilter) (*dtos.CategoryListResponse, error)
	GetCategoryByID(storeID uint, id string) (*models.Category, error)
	CreateCategory(storeID uint, input dtos.CreateCategoryInput) (*models.Category, error)
	UpdateCategory(storeID uint, id string, input dtos.UpdateCategoryInput) (*models.Category, error)
	DeleteCategory(storeID uint, id string) error
}

type categoryService struct{}

func NewCategoryService() CategoryService {
	return &categoryService{}
}

func (s *categoryService) GetCategories(storeID uint, filter dtos.CategoryFilter) (*dtos.CategoryListResponse, error) {
	if filter.Page < 1 {
		filter.Page = 1
	}
	if filter.PageSize < 1 {
		filter.PageSize = 10
	}

	p := pagination.New(filter.Page, filter.PageSize)

	var categories []models.Category
	var total int64

	query := config.DB.Model(&models.Category{})
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}

	if filter.Name != "" {
		for _, term := range strings.Fields(strings.ToLower(strings.TrimSpace(filter.Name))) {
			query = query.Where("LOWER(name) LIKE ?", "%"+term+"%")
		}
	}

	if err := query.Count(&total).Error; err != nil {
		return nil, err
	}

	if err := query.
		Offset(p.Offset).
		Limit(p.PageSize).
		Preload("Items").
		Find(&categories).Error; err != nil {
		return nil, err
	}

	meta := dtos.PaginationMeta{
		Page:       p.Page,
		Limit:      p.PageSize,
		Total:      total,
		TotalPages: int((total + int64(p.PageSize) - 1) / int64(p.PageSize)),
	}

	return &dtos.CategoryListResponse{
		Data: categories,
		Meta: meta,
	}, nil
}

func (s *categoryService) GetCategoryByID(storeID uint, id string) (*models.Category, error) {
	var category models.Category
	query := config.DB.Preload("Items")
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&category, id).Error; err != nil {
		return nil, ErrCategoryNotFound
	}
	return &category, nil
}

func (s *categoryService) CreateCategory(storeID uint, input dtos.CreateCategoryInput) (*models.Category, error) {
	var existing models.Category
	query := config.DB.Where("name = ?", input.Name)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&existing).Error; err == nil {
		return nil, ErrCategoryAlreadyExists
	}

	category := models.Category{
		StoreID:     storeID,
		Name:        input.Name,
		Description: input.Description,
	}

	if err := config.DB.Create(&category).Error; err != nil {
		return nil, err
	}

	return &category, nil
}

func (s *categoryService) UpdateCategory(storeID uint, id string, input dtos.UpdateCategoryInput) (*models.Category, error) {
	var category models.Category
	query := config.DB
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&category, id).Error; err != nil {
		return nil, ErrCategoryNotFound
	}

	if input.Name != "" && input.Name != category.Name {
		var existing models.Category
		q := config.DB.Where("name = ? AND id != ?", input.Name, category.ID)
		if storeID > 0 {
			q = q.Where("store_id = ?", storeID)
		}
		if err := q.First(&existing).Error; err == nil {
			return nil, ErrCategoryAlreadyExists
		}
		category.Name = input.Name
	}

	if input.Description != nil {
		category.Description = input.Description
	}

	if err := config.DB.Save(&category).Error; err != nil {
		return nil, err
	}

	return &category, nil
}

func (s *categoryService) DeleteCategory(storeID uint, id string) error {
	var category models.Category
	query := config.DB
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&category, id).Error; err != nil {
		return ErrCategoryNotFound
	}

	return config.DB.Delete(&category).Error
}
