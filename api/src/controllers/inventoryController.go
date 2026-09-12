package controllers

import (
	"kd-api/src/dtos"
	"kd-api/src/services"
	"kd-api/src/utils/common"
	"net/http"

	"github.com/gin-gonic/gin"
)

func GetInventoryHistory(c *gin.Context) {
	var filter dtos.InventoryFilter
	if err := c.ShouldBindQuery(&filter); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewInventoryService()
	response, err := service.GetInventoryHistory(storeID, filter)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, response)
}
