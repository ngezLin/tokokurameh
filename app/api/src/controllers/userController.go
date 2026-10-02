package controllers

import (
	"fmt"
	"net/http"
	"strconv"
	"strings"

	"kd-api/src/config"
	"kd-api/src/dtos"
	"kd-api/src/models"
	"kd-api/src/services"
	"kd-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

func GetUsers(c *gin.Context) {
	var storeID uint
	callerRole := common.GetUserRole(c)

	// Only dev can query across all stores or filter by ?store_id=
	if callerRole == "dev" {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil {
				storeID = uint(val)
			}
		}
	} else {
		// Scoped non-dev caller is strictly restricted to their assigned store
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

	// Non-dev caller restriction:
	// They can ONLY create users for their own store and cannot create global/unassigned users.
	if callerRole != "dev" {
		assignedStoreID := common.ResolveStoreID(c)
		if input.StoreID != nil && *input.StoreID != assignedStoreID {
			c.JSON(http.StatusForbidden, gin.H{"error": "You can only add staff to your assigned store"})
			return
		}
		// Force store assignment to the caller's store
		input.StoreID = &assignedStoreID

		// Enforce staff quota based on tier (Free: 2, Pro: 5, Max: unlimited)
		var store models.Store
		if err := config.DB.Select("id", "tier").First(&store, assignedStoreID).Error; err == nil {
			var maxUsers int64 = 3
			if store.Tier == "pro" {
				maxUsers = 10
			} else if store.Tier == "max" {
				maxUsers = 1000
			}
			var currentUserCount int64
			config.DB.Model(&models.User{}).Where("store_id = ?", assignedStoreID).Count(&currentUserCount)
			if currentUserCount >= maxUsers {
				c.JSON(http.StatusForbidden, gin.H{
					"error":         fmt.Sprintf("Batas pengguna untuk paket %s telah tercapai (%d pengguna). Upgrade ke paket lebih tinggi untuk menambah staff.", strings.ToUpper(store.Tier), maxUsers),
					"code":          "USER_LIMIT_REACHED",
					"current_tier":  store.Tier,
					"max_users":     maxUsers,
					"current_users": currentUserCount,
				})
				return
			}
		}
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

	// Check permissions if caller is not dev
	if callerRole != "dev" {
		assignedStoreID := common.ResolveStoreID(c)
		existingUser, err := service.GetUserByID(c.Param("id"))
		if err != nil {
			c.JSON(http.StatusNotFound, gin.H{"error": "User not found"})
			return
		}
		// Target user must belong to caller's store
		if existingUser.StoreID == nil || *existingUser.StoreID != assignedStoreID {
			c.JSON(http.StatusForbidden, gin.H{"error": "You can only edit staff from your assigned store"})
			return
		}
		// Cannot move user to another store or set to global
		if input.StoreID != nil && *input.StoreID != assignedStoreID {
			c.JSON(http.StatusForbidden, gin.H{"error": "Cannot reassign staff to another store"})
			return
		}
		// Cannot edit dev accounts
		if existingUser.Role == "dev" {
			c.JSON(http.StatusForbidden, gin.H{"error": "Cannot modify developer account"})
			return
		}
		// Force store ID to caller's store
		input.StoreID = &assignedStoreID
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
	service := services.NewUserService()

	if callerRole != "dev" {
		assignedStoreID := common.ResolveStoreID(c)
		existingUser, err := service.GetUserByID(c.Param("id"))
		if err != nil {
			c.JSON(http.StatusNotFound, gin.H{"error": "User not found"})
			return
		}
		if existingUser.StoreID == nil || *existingUser.StoreID != assignedStoreID {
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
