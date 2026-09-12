package services

import (
	"errors"
	"kd-api/src/config"
	"kd-api/src/dtos"
	"kd-api/src/models"

	"golang.org/x/crypto/bcrypt"
)

type UserService interface {
	GetUsers(storeID uint) ([]models.User, error)
	GetUserByID(id string) (models.User, error)
	CreateUser(input dtos.CreateUserInput) (models.User, error)
	UpdateUser(id string, input dtos.UpdateUserInput) (models.User, error)
	DeleteUser(id string) error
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

func (s *userService) GetUsers(storeID uint) ([]models.User, error) {
	var users []models.User
	query := config.DB.Select("id, username, role, store_id").Preload("Store")
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.Find(&users).Error; err != nil {
		return nil, err
	}
	return users, nil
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

	if input.Username != "" {
		user.Username = input.Username
	}
	if input.Role != "" {
		user.Role = input.Role
	}
	if input.StoreID != nil {
		if *input.StoreID == 0 {
			user.StoreID = nil
			config.DB.Model(&user).Select("StoreID").Updates(map[string]interface{}{"store_id": nil})
		} else {
			user.StoreID = input.StoreID
		}
	}
	if input.Password != "" {
		hashedPassword, err := bcrypt.GenerateFromPassword([]byte(input.Password), bcrypt.DefaultCost)
		if err != nil {
			return models.User{}, err
		}
		user.Password = string(hashedPassword)
	}

	if err := config.DB.Save(&user).Error; err != nil {
		return models.User{}, err
	}

	config.DB.Preload("Store").First(&user, user.ID)

	user.Password = "" // Hide password from response
	return user, nil
}

func (s *userService) DeleteUser(id string) error {
	if err := config.DB.Delete(&models.User{}, id).Error; err != nil {
		return err
	}
	return nil
}
