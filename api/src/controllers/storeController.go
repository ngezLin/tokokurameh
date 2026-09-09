package controllers

import (
	"net/http"
	"strconv"

	"kd-api/src/dtos"
	"kd-api/src/services"
	"kd-api/src/utils/common"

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

	service := services.NewStoreService()
	store, err := service.GetStoreByID(uint(id))
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, store)
}

func CreateStore(c *gin.Context) {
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

	var input dtos.UpdateStoreInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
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
