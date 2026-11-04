package controllers

import (
	"net/http"
	"strconv"

	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/services"
	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

// Open Cash Session
func OpenCashSession(c *gin.Context) {
	userIDPtr := common.GetUserID(c)
	if userIDPtr == nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}

	var input dtos.OpenCashSessionInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewCashSessionService()
	session, err := service.OpenCashSession(storeID, input, *userIDPtr)

	if err != nil {
		if err.Error() == "cash session masih terbuka" || err.Error() == "cash session is still open" {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, session)
}

// Get Current Cash Session
func GetCurrentCashSession(c *gin.Context) {
	userIDPtr := common.GetUserID(c)
	if userIDPtr == nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewCashSessionService()
	session, err := service.GetCurrentSession(storeID, *userIDPtr)

	if err != nil {
		if err.Error() == "tidak ada cash session aktif" || err.Error() == "no active cash session" {
			c.JSON(http.StatusNotFound, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, session)
}

// Close Cash Session
func CloseCashSession(c *gin.Context) {
	userIDPtr := common.GetUserID(c)
	if userIDPtr == nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}

	var input dtos.CloseCashSessionInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewCashSessionService()
	session, err := service.CloseCashSession(storeID, input, *userIDPtr)

	if err != nil {
		if err.Error() == "tidak ada cash session terbuka" || err.Error() == "no open cash session" {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, session)
}

// Get Cash Session History
func GetCashSessionHistory(c *gin.Context) {
	userIDPtr := common.GetUserID(c)
	if userIDPtr == nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "10"))
	startDate := c.Query("start_date")
	endDate := c.Query("end_date")

	storeID := common.ResolveStoreID(c)
	service := services.NewCashSessionService()
	response, err := service.GetSessionHistory(storeID, dtos.CashSessionHistoryFilter{
		Page:      page,
		PageSize:  pageSize,
		StartDate: startDate,
		EndDate:   endDate,
	}, *userIDPtr)

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, response)
}
