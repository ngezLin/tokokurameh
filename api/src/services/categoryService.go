package services

import (
	"kd-api/src/config"
	"kd-api/src/dtos"
	"kd-api/src/models"
	"kd-api/src/utils/pagination"
	"strings"
)

type CategoryService interface {
	GetCategories(filter dtos.CategoryFilter) (*dtos.CategoryListResponse, error)
	GetCategoryByID(id string) (*models.Category, error)
	CreateCategory(input dtos.CreateCategoryInput) (*models.Category, error)
	UpdateCategory(id string, input dtos.UpdateCategoryInput) (*models.Category, error)
	DeleteCategory(id string) error
}

type categoryService struct{}

func NewCategoryService() CategoryService {
	return &categoryService{}
}

func (s *categoryService) GetCategories(filter dtos.CategoryFilter) (*dtos.CategoryListResponse, error) {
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

func (s *categoryService) GetCategoryByID(id string) (*models.Category, error) {
	var category models.Category
	if err := config.DB.Preload("Items").First(&category, id).Error; err != nil {
		return nil, ErrCategoryNotFound
	}
	return &category, nil
}

func (s *categoryService) CreateCategory(input dtos.CreateCategoryInput) (*models.Category, error) {
	var existing models.Category
	if err := config.DB.Where("name = ?", input.Name).First(&existing).Error; err == nil {
		return nil, ErrCategoryAlreadyExists
	}

	category := models.Category{
		Name:        input.Name,
		Description: input.Description,
	}

	if err := config.DB.Create(&category).Error; err != nil {
		return nil, err
	}

	return &category, nil
}

func (s *categoryService) UpdateCategory(id string, input dtos.UpdateCategoryInput) (*models.Category, error) {
	var category models.Category
	if err := config.DB.First(&category, id).Error; err != nil {
		return nil, ErrCategoryNotFound
	}

	if input.Name != "" && input.Name != category.Name {
		var existing models.Category
		if err := config.DB.Where("name = ? AND id != ?", input.Name, category.ID).First(&existing).Error; err == nil {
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

func (s *categoryService) DeleteCategory(id string) error {
	var category models.Category
	if err := config.DB.First(&category, id).Error; err != nil {
		return ErrCategoryNotFound
	}

	return config.DB.Delete(&category).Error
}
