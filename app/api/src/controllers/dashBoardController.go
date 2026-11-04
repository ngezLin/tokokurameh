package controllers

import (
	"net/http"
	"strconv"
	"tokokurameh-api/src/services"
	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

func GetDashboard(c *gin.Context) {
	callerRole := common.GetUserRole(c)
	var storeID uint

	if callerRole == "dev" {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil {
				storeID = uint(val)
			}
		}
		// if storeID == 0 for dev, returns aggregate stats across all stores
	} else {
		storeID = common.ResolveStoreID(c)
	}

	service := services.NewDashboardService()
	stats, err := service.GetDashboardStats(storeID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, stats)
}
