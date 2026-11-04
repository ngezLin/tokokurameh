package controllers

import (
	"net/http"
	"strconv"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/services"
	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

func GetCurrentStore(c *gin.Context) {
	storeID := common.ResolveStoreID(c)
	service := services.NewStoreService()
	store, err := service.GetStoreByID(storeID)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Current store not found"})
		return
	}

	c.JSON(http.StatusOK, store)
}

func UpdateCurrentStore(c *gin.Context) {
	storeID := common.ResolveStoreID(c)
	var input dtos.UpdateStoreInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Receipt customization: only Pro/Max tiers can set custom receipt branding
	if input.ReceiptFooter != nil || input.ReceiptLogoURL != nil {
		var store models.Store
		if err := config.DB.Select("tier").First(&store, storeID).Error; err == nil {
			if store.Tier == "" || store.Tier == "free" {
				input.ReceiptFooter = nil
				input.ReceiptLogoURL = nil
			}
		}
	}

	service := services.NewStoreService()
	store, err := service.UpdateStore(storeID, input)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, store)
}

func GetStores(c *gin.Context) {
	service := services.NewStoreService()
	userRole := common.GetUserRole(c)

	// Non-dev users (owner, admin, cashier) only see their own store
	if userRole != "dev" {
		storeID := common.ResolveStoreID(c)
		store, err := service.GetStoreByID(storeID)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusOK, dtos.StoreListResponse{Data: []models.Store{*store}})
		return
	}

	stores, err := service.GetStores()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, dtos.StoreListResponse{Data: stores})
}

func GetStoreByID(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid store ID"})
		return
	}

	userRole := common.GetUserRole(c)
	if userRole != "dev" {
		currentStoreID := common.ResolveStoreID(c)
		if uint(id) != currentStoreID {
			c.JSON(http.StatusForbidden, gin.H{"error": "Access denied to other stores"})
			return
		}
	}

	service := services.NewStoreService()
	store, err := service.GetStoreByID(uint(id))
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, store)
}

func CreateStore(c *gin.Context) {
	if common.GetUserRole(c) != "dev" {
		c.JSON(http.StatusForbidden, gin.H{"error": "Only platform administrators can create client stores"})
		return
	}

	var input dtos.CreateStoreInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	service := services.NewStoreService()
	store, err := service.CreateStore(input)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, store)
}

func UpdateStore(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid store ID"})
		return
	}

	userRole := common.GetUserRole(c)
	if userRole != "dev" {
		currentStoreID := common.ResolveStoreID(c)
		if uint(id) != currentStoreID {
			c.JSON(http.StatusForbidden, gin.H{"error": "You can only update your own store"})
			return
		}
	}

	var input dtos.UpdateStoreInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	if userRole != "dev" {
		// Protect SaaS fields from being modified by non-dev users
		input.Tier = nil
		input.SubscriptionStatus = nil
		input.SubscriptionExpiresAt = nil
		input.MaxItems = nil
		input.BillingCycle = nil
		input.BillingNote = nil

		// Receipt customization: only Pro/Max tiers can set custom receipt branding
		if input.ReceiptFooter != nil || input.ReceiptLogoURL != nil {
			var store models.Store
			if err := config.DB.Select("tier").First(&store, uint(id)).Error; err == nil {
				if store.Tier == "" || store.Tier == "free" {
					input.ReceiptFooter = nil
					input.ReceiptLogoURL = nil
				}
			}
		}
	} else {
		// Store profile (name, address, phone, cash drawer session) cannot be edited by dev role, only by the owner
		input.Name = nil
		input.Address = nil
		input.Phone = nil
		input.IsCashSessionEnabled = nil

		if input.Tier != nil {
			adminUID := common.GetUserID(c)
			note := "Manual tier update by developer"
			if input.BillingNote != nil && *input.BillingNote != "" {
				note = *input.BillingNote
			}
			config.DB.Create(&models.SubscriptionLog{
				StoreID:     uint(id),
				Tier:        *input.Tier,
				Action:      "manual_update",
				Notes:       note,
				AdminUserID: adminUID,
			})
		}
	}

	service := services.NewStoreService()
	store, err := service.UpdateStore(uint(id), input)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, store)
}

func DeleteStore(c *gin.Context) {
	if common.GetUserRole(c) != "dev" {
		c.JSON(http.StatusForbidden, gin.H{"error": "Only platform administrators can delete client stores"})
		return
	}

	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid store ID"})
		return
	}

	service := services.NewStoreService()
	if err := service.DeleteStore(uint(id)); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "Store deleted successfully"})
}

func ApproveStoreSubscription(c *gin.Context) {
	if common.GetUserRole(c) != "dev" {
		c.JSON(http.StatusForbidden, gin.H{"error": "Only platform administrators can approve subscription extensions"})
		return
	}

	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid store ID"})
		return
	}

	var input dtos.ApproveSubscriptionInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	adminUID := common.GetUserID(c)
	service := services.NewStoreService()
	store, err := service.ApproveSubscription(uint(id), input, adminUID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Langganan toko berhasil disetujui & diperpanjang",
		"store":   store,
	})
}

