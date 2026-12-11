package controllers

import (
	"net/http"
	"strconv"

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

	if userRole == "dev" {
		// Store profile (name, address, phone, cash drawer session) cannot be edited by dev role, only by the owner
		input.Name = nil
		input.Address = nil
		input.Phone = nil
		input.IsCashSessionEnabled = nil
	}

	service := services.NewStoreService()
	store, err := service.UpdateStore(uint(id), input)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, store)
}

func SetStoreActivation(c *gin.Context) {
	if common.GetUserRole(c) != "dev" {
		c.JSON(http.StatusForbidden, gin.H{"error": "Only platform administrators can change store activation"})
		return
	}

	id, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid store ID"})
		return
	}

	var input dtos.StoreActivationInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	service := services.NewStoreService()
	store, err := service.SetStoreActivation(uint(id), *input.IsActive)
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
