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
	callerRole := common.GetUserRole(c)
	callerStoreID := common.GetStoreID(c)

	// Only dev or a global owner (store_id == nil) can query across all stores or filter by ?store_id=
	if callerRole == "dev" || (callerRole == "owner" && callerStoreID == nil) {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil {
				storeID = uint(val)
			}
		}
	} else {
		// Scoped owner, admin, or cashier is strictly restricted to their assigned store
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
	callerStoreID := common.GetStoreID(c)

	var input dtos.CreateUserInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	if input.Role == "dev" && callerRole != "dev" {
		c.JSON(http.StatusForbidden, gin.H{"error": "Only dev can create dev accounts"})
		return
	}

	// Scoped owner restriction:
	// If caller is not dev and has an assigned store (branch owner),
	// they can ONLY create users for their own store and cannot create global/unassigned users.
	if callerRole != "dev" && callerStoreID != nil {
		if input.StoreID != nil && *input.StoreID != *callerStoreID {
			c.JSON(http.StatusForbidden, gin.H{"error": "You can only add staff to your assigned store"})
			return
		}
		// Force store assignment to the caller's store
		input.StoreID = callerStoreID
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
	callerStoreID := common.GetStoreID(c)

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

	// Check permissions if caller is a store-scoped owner
	if callerRole != "dev" && callerStoreID != nil {
		existingUser, err := service.GetUserByID(c.Param("id"))
		if err != nil {
			c.JSON(http.StatusNotFound, gin.H{"error": "User not found"})
			return
		}
		// Target user must belong to caller's store
		if existingUser.StoreID == nil || *existingUser.StoreID != *callerStoreID {
			c.JSON(http.StatusForbidden, gin.H{"error": "You can only edit staff from your assigned store"})
			return
		}
		// Cannot move user to another store or set to global
		if input.StoreID != nil && *input.StoreID != *callerStoreID {
			c.JSON(http.StatusForbidden, gin.H{"error": "Cannot reassign staff to another store"})
			return
		}
		// Cannot edit dev accounts
		if existingUser.Role == "dev" {
			c.JSON(http.StatusForbidden, gin.H{"error": "Cannot modify developer account"})
			return
		}
		// Force store ID to caller's store
		input.StoreID = callerStoreID
	}

	user, err := service.UpdateUser(c.Param("id"), input)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, user)
}

func DeleteUser(c *gin.Context) {
	callerRole := common.GetUserRole(c)
	callerStoreID := common.GetStoreID(c)
	service := services.NewUserService()

	if callerRole != "dev" && callerStoreID != nil {
		existingUser, err := service.GetUserByID(c.Param("id"))
		if err != nil {
			c.JSON(http.StatusNotFound, gin.H{"error": "User not found"})
			return
		}
		if existingUser.StoreID == nil || *existingUser.StoreID != *callerStoreID {
			c.JSON(http.StatusForbidden, gin.H{"error": "You can only delete staff from your assigned store"})
			return
		}
		if existingUser.Role == "dev" {
			c.JSON(http.StatusForbidden, gin.H{"error": "Cannot delete developer account"})
			return
		}
	}

	if err := service.DeleteUser(c.Param("id")); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "User deleted successfully"})
}
