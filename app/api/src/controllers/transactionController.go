package controllers

import (
	"errors"
	"net/http"
	"strconv"

	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/services"
	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

func CreateTransaction(c *gin.Context) {
	var input dtos.CreateTransactionInput

	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewTransactionService()
	transaction, warnings, err := service.CreateTransaction(storeID, input, common.GetUserID(c), c.ClientIP(), c.GetHeader("X-Idempotency-Key"))
	if err != nil {
		if errors.Is(err, services.ErrIdempotencyKeyReuse) {
			c.JSON(http.StatusConflict, gin.H{"error": err.Error()})
			return
		}
		if errors.Is(err, services.ErrInvalidIdempotencyKey) {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	response := gin.H{"transaction": transaction}
	if len(warnings) > 0 {
		response["warnings"] = warnings
	}

	c.JSON(http.StatusCreated, response)
}

func UpdateTransactionStatus(c *gin.Context) {
	id := c.Param("id")

	var input dtos.UpdateTransactionInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewTransactionService()
	transaction, err := service.UpdateTransactionStatus(storeID, id, input, common.GetUserID(c), c.ClientIP())
	if err != nil {
		if err.Error() == "transaction not found" {
			c.JSON(http.StatusNotFound, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, transaction)
}

func GetDraftTransactions(c *gin.Context) {
	status := c.Query("status")
	if status == "" {
		status = "draft"
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewTransactionService()
	response, err := service.GetTransactions(storeID, dtos.TransactionFilter{
		Status: status,
		Page:   1,
		Limit:  100,
	})

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, response.Data)
}

func DeleteTransaction(c *gin.Context) {
	id := c.Param("id")
	storeID := common.ResolveStoreID(c)
	service := services.NewTransactionService()

	err := service.DeleteDraft(storeID, id, common.GetUserID(c), c.ClientIP())
	if err != nil {
		if err.Error() == "transaction not found" {
			c.JSON(http.StatusNotFound, gin.H{"error": err.Error()})
			return
		}
		if err.Error() == "only draft can be deleted" {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "Draft deleted"})
}

func GetTransactionByID(c *gin.Context) {
	id := c.Param("id")
	storeID := common.ResolveStoreID(c)
	service := services.NewTransactionService()

	transaction, err := service.GetTransactionByID(storeID, id)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": err.Error()})
		return
	}

	if transaction.Status == "draft" {
		c.JSON(http.StatusOK, transaction)
		return
	}

	c.JSON(http.StatusOK, transaction)
}

func GetTransactions(c *gin.Context) {
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "10"))
	filterDate := c.Query("date")

	storeID := common.ResolveStoreID(c)
	service := services.NewTransactionService()
	response, err := service.GetTransactions(storeID, dtos.TransactionFilter{
		Page:  page,
		Limit: limit,
		Date:  filterDate,
	})

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, response)
}

func GetTransactionHistory(c *gin.Context) {
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "10"))
	filterDate := c.Query("date")

	storeID := common.ResolveStoreID(c)
	service := services.NewTransactionService()
	response, err := service.GetTransactionHistory(storeID, dtos.TransactionFilter{
		Page:  page,
		Limit: limit,
		Date:  filterDate,
	})

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, response)
}

func RefundTransaction(c *gin.Context) {
	id := c.Param("id")
	storeID := common.ResolveStoreID(c)
	service := services.NewTransactionService()

	transaction, err := service.RefundTransaction(storeID, id, common.GetUserID(c), c.ClientIP())
	if err != nil {
		if err.Error() == "transaction not found" {
			c.JSON(http.StatusNotFound, gin.H{"error": err.Error()})
			return
		}
		if err.Error() == "only completed transactions can be refunded" {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, transaction)
}
