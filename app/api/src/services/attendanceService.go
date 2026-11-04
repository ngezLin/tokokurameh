package services

import (
	"errors"
	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils/common"
	"time"
)

type AttendanceService interface {
	CreateAttendance(storeID uint, input dtos.CreateAttendanceInput) (*models.Attendance, error)
	UpdateAttendance(storeID uint, attendanceID uint, input dtos.UpdateAttendanceInput) (*models.Attendance, error)
	DeleteAttendance(storeID uint, attendanceID uint) error
	GetTodayAttendance(storeID uint) ([]models.Attendance, error)
	GetAttendanceHistory(storeID uint) ([]models.Attendance, error)
	GetAllAttendances(storeID uint) ([]models.Attendance, error)
}

type attendanceService struct{}

func NewAttendanceService() AttendanceService {
	return &attendanceService{}
}

func (s *attendanceService) CreateAttendance(storeID uint, input dtos.CreateAttendanceInput) (*models.Attendance, error) {
	// Validate employee exists and belongs to the store
	var targetUser models.User
	if err := config.DB.Where("id = ?", input.UserID).First(&targetUser).Error; err != nil {
		return nil, errors.New("employee not found")
	}
	if storeID > 0 && (targetUser.StoreID == nil || *targetUser.StoreID != storeID) {
		return nil, errors.New("employee does not belong to this store")
	}
	if storeID == 0 && targetUser.StoreID != nil && *targetUser.StoreID > 0 {
		storeID = *targetUser.StoreID
	}

	targetDate := common.Midnight(time.Now())
	if input.Date != nil && *input.Date != "" {
		if parsed, err := time.Parse("2006-01-02", *input.Date); err == nil {
			targetDate = parsed
		} else if parsed, err := time.Parse(time.RFC3339, *input.Date); err == nil {
			targetDate = common.Midnight(parsed)
		}
	}

	// check attendance for this user and date
	var existing models.Attendance
	query := config.DB.Where("user_id = ? AND date = ?", input.UserID, targetDate)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&existing).Error; err == nil {
		// If record exists, update it gracefully
		existing.Status = input.Status
		existing.Note = &input.Note
		if err := config.DB.Save(&existing).Error; err != nil {
			return nil, err
		}
		if err := config.DB.Preload("User").First(&existing, existing.ID).Error; err != nil {
			return nil, err
		}
		return &existing, nil
	}

	attendance := models.Attendance{
		StoreID: storeID,
		UserID:  input.UserID,
		Date:    targetDate,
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

func (s *attendanceService) UpdateAttendance(storeID uint, attendanceID uint, input dtos.UpdateAttendanceInput) (*models.Attendance, error) {
	var attendance models.Attendance
	query := config.DB.Where("id = ?", attendanceID)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&attendance).Error; err != nil {
		return nil, errors.New("attendance record not found")
	}

	if input.Status != "" {
		attendance.Status = input.Status
	}
	if input.Note != nil {
		attendance.Note = input.Note
	}
	if input.Date != nil && *input.Date != "" {
		if parsed, err := time.Parse("2006-01-02", *input.Date); err == nil {
			attendance.Date = parsed
		} else if parsed, err := time.Parse(time.RFC3339, *input.Date); err == nil {
			attendance.Date = common.Midnight(parsed)
		}
	}

	if err := config.DB.Save(&attendance).Error; err != nil {
		return nil, err
	}

	if err := config.DB.Preload("User").First(&attendance, attendance.ID).Error; err != nil {
		return nil, err
	}

	return &attendance, nil
}

func (s *attendanceService) DeleteAttendance(storeID uint, attendanceID uint) error {
	var attendance models.Attendance
	query := config.DB.Where("id = ?", attendanceID)
	if storeID > 0 {
		query = query.Where("store_id = ?", storeID)
	}
	if err := query.First(&attendance).Error; err != nil {
		return errors.New("attendance record not found")
	}

	return config.DB.Unscoped().Delete(&attendance).Error
}

func (s *attendanceService) GetTodayAttendance(storeID uint) ([]models.Attendance, error) {
	var attendances []models.Attendance
	today := common.Midnight(time.Now())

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
