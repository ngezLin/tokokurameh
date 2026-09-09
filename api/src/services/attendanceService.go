package services

import (
	"errors"
	"kd-api/src/config"
	"kd-api/src/dtos"
	"kd-api/src/models"
	"time"
)

type AttendanceService interface {
	CreateAttendance(storeID uint, input dtos.CreateAttendanceInput) (*models.Attendance, error)
	GetTodayAttendance(storeID uint) ([]models.Attendance, error)
	GetAttendanceHistory(storeID uint) ([]models.Attendance, error)
	GetAllAttendances(storeID uint) ([]models.Attendance, error)
}

type attendanceService struct{}

func NewAttendanceService() AttendanceService {
	return &attendanceService{}
}

func (s *attendanceService) CreateAttendance(storeID uint, input dtos.CreateAttendanceInput) (*models.Attendance, error) {
	today := time.Now().Truncate(24 * time.Hour)

	// check today's attendance
	var existing models.Attendance
	query := config.DB.Where("user_id = ? AND date = ?", input.UserID, today)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&existing).Error; err == nil {
		return nil, errors.New("cashier has already clocked in today")
	}

	attendance := models.Attendance{
		StoreID: storeID,
		UserID:  input.UserID,
		Date:    today,
		Status:  input.Status,
		Note:    &input.Note,
	}

	if err := config.DB.Create(&attendance).Error; err != nil {
		return nil, err
	}

	// Preload user agar tampil di response
	if err := config.DB.Preload("User").First(&attendance, attendance.ID).Error; err != nil {
		return nil, err
	}

	return &attendance, nil
}

func (s *attendanceService) GetTodayAttendance(storeID uint) ([]models.Attendance, error) {
	var attendances []models.Attendance
	today := time.Now().Truncate(24 * time.Hour)

	query := config.DB.Preload("User").Where("date = ?", today)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.Find(&attendances).Error; err != nil {
		return nil, err
	}

	return attendances, nil
}

func (s *attendanceService) GetAttendanceHistory(storeID uint) ([]models.Attendance, error) {
	var attendances []models.Attendance
	query := config.DB.Preload("User").Order("date DESC").Limit(1000)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.Find(&attendances).Error; err != nil {
		return nil, err
	}
	return attendances, nil
}

func (s *attendanceService) GetAllAttendances(storeID uint) ([]models.Attendance, error) {
	var attendances []models.Attendance
	query := config.DB.Preload("User").Limit(1000)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.Find(&attendances).Error; err != nil {
		return nil, err
	}

	return attendances, nil
}
