package services

import (
	"errors"
	"fmt"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"

	"golang.org/x/crypto/bcrypt"
	"gorm.io/gorm"
)

// RoleDev is the internal developer / platform superadmin role.
// Accounts with this role are invisible to every non-dev caller.
const RoleDev = "dev"

// ErrForbidden is returned when a caller targets a record outside their tenant scope.
var ErrForbidden = errors.New("forbidden")

type UserService interface {
	GetUsers(storeID uint, includeDev bool) ([]models.User, error)
	GetUserByID(id string) (models.User, error)
	GetStoreUser(id, storeID uint) (models.User, error)
	CountStaff(storeID uint) (int64, error)
	CreateUser(input dtos.CreateUserInput) (models.User, error)
	UpdateUser(id string, input dtos.UpdateUserInput) (models.User, error)
	UpdateStoreUser(id, storeID uint, input dtos.UpdateUserInput) (models.User, error)
	DeleteUser(id string) error
	DeleteStoreUser(id, storeID uint) error
}

type userService struct{}

func NewUserService() UserService {
	return &userService{}
}

func (s *userService) GetUserByID(id string) (models.User, error) {
	var user models.User
	if err := config.DB.Preload("Store").First(&user, id).Error; err != nil {
		return models.User{}, err
	}
	return user, nil
}

// GetUsers lists users scoped to a store. Developer accounts are only ever
// returned when includeDev is true (i.e. the caller is a developer).
func (s *userService) GetUsers(storeID uint, includeDev bool) ([]models.User, error) {
	var users []models.User
	query := config.DB.
		Select("users.id, users.username, users.role, users.store_id").
		Preload("Store")
	if storeID > 0 {
		query = query.Where("users.store_id = ?", storeID)
	}
	if !includeDev {
		query = query.Where("users.role <> ?", RoleDev)
	}
	if err := query.Order("users.id").Find(&users).Error; err != nil {
		return nil, err
	}
	return users, nil
}

// GetStoreUser returns a user only if it belongs to storeID and is not a dev.
// This is the tenant-scoped lookup used by owner-facing endpoints.
func (s *userService) GetStoreUser(id, storeID uint) (models.User, error) {
	if storeID == 0 {
		return models.User{}, ErrForbidden
	}
	var user models.User
	err := config.DB.
		Where("id = ? AND store_id = ? AND role <> ?", id, storeID, RoleDev).
		First(&user).Error
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			return models.User{}, ErrForbidden
		}
		return models.User{}, err
	}
	return user, nil
}

// CountStaff counts manageable (non-dev) accounts in a store.
func (s *userService) CountStaff(storeID uint) (int64, error) {
	var count int64
	err := config.DB.
		Model(&models.User{}).
		Where("store_id = ? AND role <> ?", storeID, RoleDev).
		Count(&count).Error
	return count, err
}

func (s *userService) CreateUser(input dtos.CreateUserInput) (models.User, error) {
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(input.Password), bcrypt.DefaultCost)
	if err != nil {
		return models.User{}, err
	}

	if input.StoreID != nil && *input.StoreID == 0 {
		input.StoreID = nil
	}

	user := models.User{
		Username: input.Username,
		Password: string(hashedPassword),
		Role:     input.Role,
		StoreID:  input.StoreID,
	}

	if err := config.DB.Create(&user).Error; err != nil {
		return models.User{}, errors.New("failed to create user, username might exist")
	}

	if user.StoreID != nil && *user.StoreID > 0 {
		config.DB.Preload("Store").First(&user, user.ID)
	}

	user.Password = "" // Hide password from response
	return user, nil
}

func (s *userService) UpdateUser(id string, input dtos.UpdateUserInput) (models.User, error) {
	var user models.User
	if err := config.DB.First(&user, id).Error; err != nil {
		return models.User{}, errors.New("user not found")
	}

	applyUserInput(&user, input)

	if err := config.DB.Save(&user).Error; err != nil {
		return models.User{}, err
	}

	config.DB.Preload("Store").First(&user, user.ID)

	user.Password = "" // Hide password from response
	return user, nil
}

// UpdateStoreUser updates a user only if it belongs to storeID and is not a dev
// account. store_id is always pinned to storeID; it can never be used to move
// an account out of (or into another) tenant.
func (s *userService) UpdateStoreUser(id, storeID uint, input dtos.UpdateUserInput) (models.User, error) {
	if _, err := s.GetStoreUser(id, storeID); err != nil {
		return models.User{}, err
	}

	var user models.User
	if err := config.DB.First(&user, id).Error; err != nil {
		return models.User{}, ErrForbidden
	}

	if input.Role == RoleDev {
		return models.User{}, ErrForbidden
	}
	// Store ownership is implicit and immutable for non-dev callers.
	input.StoreID = nil
	applyUserInput(&user, input)
	user.StoreID = &storeID

	if err := config.DB.Save(&user).Error; err != nil {
		return models.User{}, err
	}

	config.DB.Preload("Store").First(&user, user.ID)

	user.Password = "" // Hide password from response
	return user, nil
}

func applyUserInput(user *models.User, input dtos.UpdateUserInput) {
	if input.Username != "" {
		user.Username = input.Username
	}
	if input.Role != "" {
		user.Role = input.Role
	}
	if input.StoreID != nil {
		if *input.StoreID == 0 {
			user.StoreID = nil
		} else {
			user.StoreID = input.StoreID
		}
	}
	if input.Password != "" {
		hashedPassword, err := bcrypt.GenerateFromPassword([]byte(input.Password), bcrypt.DefaultCost)
		if err == nil {
			user.Password = string(hashedPassword)
		}
	}
}

func (s *userService) DeleteUser(id string) error {
	if err := config.DB.Delete(&models.User{}, id).Error; err != nil {
		return err
	}
	return nil
}

// DeleteStoreUser deletes a user only if it belongs to storeID and is not a dev account.
func (s *userService) DeleteStoreUser(id, storeID uint) error {
	user, err := s.GetStoreUser(id, storeID)
	if err != nil {
		return err
	}
	if err := config.DB.Delete(&models.User{}, user.ID).Error; err != nil {
		return fmt.Errorf("failed to delete user: %w", err)
	}
	return nil
}
