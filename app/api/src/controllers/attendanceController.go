package controllers

import (
	"net/http"
	"strconv"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/services"
	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

// Add manual attendance
func CreateAttendance(c *gin.Context) {
	var input dtos.CreateAttendanceInput

	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	userIDPtr := common.GetUserID(c)
	role := common.GetUserRole(c)

	if userIDPtr == nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized access"})
		return
	}

	// Cashiers can only submit their own attendance. Only owner, admin, or dev can create attendance for others.
	if input.UserID != *userIDPtr && role != "owner" && role != "admin" && role != "dev" {
		c.JSON(http.StatusForbidden, gin.H{"error": "Not authorized to create attendance for other employees"})
		return
	}

	var storeID uint
	if role == "dev" {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil {
				storeID = uint(val)
			}
		}
	} else {
		storeID = common.ResolveStoreID(c)
	}

	service := services.NewAttendanceService()
	attendance, err := service.CreateAttendance(storeID, input)

	if err != nil {
		if err.Error() == "cashier has already clocked in today" {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, attendance)
}

// Update attendance record (owner/admin only)
func UpdateAttendance(c *gin.Context) {
	idParam := c.Param("id")
	id, err := strconv.ParseUint(idParam, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid attendance ID"})
		return
	}

	var input dtos.UpdateAttendanceInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	role := common.GetUserRole(c)
	var storeID uint
	if role == "dev" {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil {
				storeID = uint(val)
			}
		}
	} else {
		storeID = common.ResolveStoreID(c)
	}

	service := services.NewAttendanceService()
	attendance, err := service.UpdateAttendance(storeID, uint(id), input)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, attendance)
}

// Delete attendance record (owner/admin only)
func DeleteAttendance(c *gin.Context) {
	idParam := c.Param("id")
	id, err := strconv.ParseUint(idParam, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid attendance ID"})
		return
	}

	role := common.GetUserRole(c)
	var storeID uint
	if role == "dev" {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil {
				storeID = uint(val)
			}
		}
	} else {
		storeID = common.ResolveStoreID(c)
	}

	service := services.NewAttendanceService()
	if err := service.DeleteAttendance(storeID, uint(id)); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "Attendance record deleted successfully"})
}

// Get all attendances today
func GetTodayAttendance(c *gin.Context) {
	role := common.GetUserRole(c)
	var storeID uint
	if role == "dev" {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil {
				storeID = uint(val)
			}
		}
	} else {
		storeID = common.ResolveStoreID(c)
	}
	service := services.NewAttendanceService()
	attendances, err := service.GetTodayAttendance(storeID)

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, attendances)
}

// Employee attendance history
func GetAttendanceHistory(c *gin.Context) {
	role := common.GetUserRole(c)
	var storeID uint
	if role == "dev" {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil {
				storeID = uint(val)
			}
		}
	} else {
		storeID = common.ResolveStoreID(c)
	}
	service := services.NewAttendanceService()
	attendances, err := service.GetAttendanceHistory(storeID)

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, attendances)
}

func GetAttendances(c *gin.Context) {
	role := common.GetUserRole(c)
	var storeID uint
	if role == "dev" {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil {
				storeID = uint(val)
			}
		}
	} else {
		storeID = common.ResolveStoreID(c)
	}
	service := services.NewAttendanceService()
	attendances, err := service.GetAllAttendances(storeID)

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, attendances)
}
