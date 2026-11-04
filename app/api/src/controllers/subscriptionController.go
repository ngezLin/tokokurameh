package controllers

import (
	"net/http"

	"tokokurameh-api/src/services"
	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

func GetSubscriptionStatus(c *gin.Context) {
	storeID := common.ResolveStoreID(c)
	if storeID == 0 {
		c.JSON(http.StatusForbidden, gin.H{"error": "Store context not found"})
		return
	}

	service := services.NewSubscriptionService()
	status, err := service.GetSubscriptionStatus(storeID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, status)
}
