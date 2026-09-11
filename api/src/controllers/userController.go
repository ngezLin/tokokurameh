package controllers

import (
	"net/http"
	"strconv"

	"kd-api/src/dtos"
	"kd-api/src/services"
	"kd-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

func GetUsers(c *gin.Context) {
	var storeID uint
	role := common.GetUserRole(c)
	if role == "owner" || role == "dev" {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil {
				storeID = uint(val)
			}
		}
	} else {
		storeID = common.ResolveStoreID(c)
	}

	service := services.NewUserService()
	users, err := service.GetUsers(storeID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, users)
}

func CreateUser(c *gin.Context) {
	callerRole := common.GetUserRole(c)
	var input dtos.CreateUserInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	if input.Role == "dev" && callerRole != "dev" {
		c.JSON(http.StatusForbidden, gin.H{"error": "Only dev can create dev accounts"})
		return
	}

	service := services.NewUserService()
	user, err := service.CreateUser(input)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, user)
}

func UpdateUser(c *gin.Context) {
	callerRole := common.GetUserRole(c)
	var input dtos.UpdateUserInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	if input.Role == "dev" && callerRole != "dev" {
		c.JSON(http.StatusForbidden, gin.H{"error": "Only dev can assign dev role"})
		return
	}

	service := services.NewUserService()
	user, err := service.UpdateUser(c.Param("id"), input)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, user)
}

func DeleteUser(c *gin.Context) {
	service := services.NewUserService()
	if err := service.DeleteUser(c.Param("id")); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "User deleted successfully"})
}
