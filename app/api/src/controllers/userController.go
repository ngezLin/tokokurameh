package controllers

import (
	"errors"
	"fmt"
	"net/http"
	"strconv"
	"strings"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/services"
	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

// parseIDParam parses a positive numeric path parameter.
func parseIDParam(c *gin.Context, name string) (uint, bool) {
	val, err := strconv.ParseUint(c.Param(name), 10, 32)
	if err != nil || val == 0 {
		return 0, false
	}
	return uint(val), true
}

func getUserManagementCaller(c *gin.Context) (models.User, bool) {
	userID := common.GetUserID(c)
	if userID == nil || *userID == 0 {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Authenticated user not found"})
		return models.User{}, false
	}

	caller, err := services.NewUserService().GetUserByID(strconv.FormatUint(uint64(*userID), 10))
	if err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			c.JSON(http.StatusUnauthorized, gin.H{"error": "Authenticated user not found"})
		} else {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to verify authenticated user"})
		}
		return models.User{}, false
	}
	if caller.Role != "owner" && caller.Role != services.RoleDev {
		c.JSON(http.StatusForbidden, gin.H{"error": "Access denied"})
		return models.User{}, false
	}

	return caller, true
}

func GetUsers(c *gin.Context) {
	var storeID uint
	caller, ok := getUserManagementCaller(c)
	if !ok {
		return
	}
	isDev := caller.Role == services.RoleDev

	// Only dev can query across all stores or filter by ?store_id=.
	// Everyone else is strictly restricted to their own assigned store.
	if isDev {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil {
				storeID = uint(val)
			}
		}
	} else {
		if caller.StoreID == nil || *caller.StoreID == 0 {
			c.JSON(http.StatusForbidden, gin.H{
				"error": "Store context not found. You must be assigned to an active store.",
				"code":  "STORE_REQUIRED",
			})
			return
		}
		storeID = *caller.StoreID
	}

	service := services.NewUserService()
	// Developer accounts are invisible to every non-dev caller.
	users, err := service.GetUsers(storeID, isDev)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, users)
}

func CreateUser(c *gin.Context) {
	caller, ok := getUserManagementCaller(c)
	if !ok {
		return
	}
	isDev := caller.Role == services.RoleDev

	var input dtos.CreateUserInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	if input.Role == services.RoleDev && !isDev {
		c.JSON(http.StatusForbidden, gin.H{"error": "Only dev can create dev accounts"})
		return
	}

	// Non-dev caller restriction:
	// They can ONLY create users for their own store and cannot create global/unassigned users.
	if !isDev {
		if caller.StoreID == nil || *caller.StoreID == 0 {
			c.JSON(http.StatusForbidden, gin.H{
				"error": "Store context not found. You must be assigned to an active store.",
				"code":  "STORE_REQUIRED",
			})
			return
		}
		assignedStoreID := *caller.StoreID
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
			// Count only manageable staff; internal dev accounts must not
			// consume a customer's quota.
			service := services.NewUserService()
			currentUserCount, countErr := service.CountStaff(assignedStoreID)
			if countErr == nil && currentUserCount >= maxUsers {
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
	caller, ok := getUserManagementCaller(c)
	if !ok {
		return
	}
	isDev := caller.Role == services.RoleDev

	var input dtos.UpdateUserInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	if input.Role == services.RoleDev && !isDev {
		c.JSON(http.StatusForbidden, gin.H{"error": "Only dev can assign dev role"})
		return
	}

	service := services.NewUserService()

	// Non-dev callers can only edit staff that belong to their own store.
	if !isDev {
		id, ok := parseIDParam(c, "id")
		if !ok {
			c.JSON(http.StatusNotFound, gin.H{"error": "User not found"})
			return
		}
		if caller.StoreID == nil || *caller.StoreID == 0 {
			c.JSON(http.StatusForbidden, gin.H{
				"error": "Store context not found. You must be assigned to an active store.",
				"code":  "STORE_REQUIRED",
			})
			return
		}
		assignedStoreID := *caller.StoreID
		if input.StoreID != nil && *input.StoreID != assignedStoreID {
			c.JSON(http.StatusForbidden, gin.H{"error": "Cannot reassign staff to another store"})
			return
		}
		// Store isolation + dev invisibility enforced inside the service.
		user, err := service.UpdateStoreUser(id, assignedStoreID, input)
		if err != nil {
			if err == services.ErrForbidden {
				c.JSON(http.StatusForbidden, gin.H{"error": "You can only edit staff from your assigned store"})
				return
			}
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusOK, user)
		return
	}

	user, err := service.UpdateUser(c.Param("id"), input)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, user)
}

func DeleteUser(c *gin.Context) {
	caller, ok := getUserManagementCaller(c)
	if !ok {
		return
	}
	isDev := caller.Role == services.RoleDev
	service := services.NewUserService()

	if !isDev {
		id, ok := parseIDParam(c, "id")
		if !ok {
			c.JSON(http.StatusNotFound, gin.H{"error": "User not found"})
			return
		}
		if caller.StoreID == nil || *caller.StoreID == 0 {
			c.JSON(http.StatusForbidden, gin.H{
				"error": "Store context not found. You must be assigned to an active store.",
				"code":  "STORE_REQUIRED",
			})
			return
		}
		assignedStoreID := *caller.StoreID
		// Store isolation + dev invisibility enforced inside the service.
		if err := service.DeleteStoreUser(id, assignedStoreID); err != nil {
			if err == services.ErrForbidden {
				c.JSON(http.StatusForbidden, gin.H{"error": "You can only delete staff from your assigned store"})
				return
			}
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusOK, gin.H{"message": "User deleted successfully"})
		return
	}

	id, ok := parseIDParam(c, "id")
	if !ok {
		c.JSON(http.StatusNotFound, gin.H{"error": "User not found"})
		return
	}
	if err := service.DeleteUser(strconv.FormatUint(uint64(id), 10)); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "User deleted successfully"})
}
