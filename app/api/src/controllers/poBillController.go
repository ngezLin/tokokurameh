package controllers

import (
	"net/http"
	"strconv"

	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/services"
	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

func CreatePOBill(c *gin.Context) {
	var input dtos.CreatePOBillInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewPOBillService()
	bill, err := service.CreatePOBill(storeID, input)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, bill)
}

func GetPOBills(c *gin.Context) {
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "10"))
	status := c.Query("status")
	sortBy := c.Query("sort_by")

	storeID := common.ResolveStoreID(c)
	service := services.NewPOBillService()
	response, err := service.GetPOBills(storeID, dtos.POBillFilter{
		Page:     page,
		PageSize: pageSize,
		Status:   status,
		SortBy:   sortBy,
	})

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to retrieve PO bill data: " + err.Error()})
		return
	}

	c.JSON(http.StatusOK, response)
}

func GetPOBillByID(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid ID"})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewPOBillService()
	bill, err := service.GetPOBillByID(storeID, uint(id))
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, bill)
}

func UpdatePOBill(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid ID"})
		return
	}

	var input dtos.UpdatePOBillInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewPOBillService()
	bill, err := service.UpdatePOBill(storeID, uint(id), input)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, bill)
}

func MarkAsPaid(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid ID"})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewPOBillService()
	bill, err := service.MarkAsPaid(storeID, uint(id))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, bill)
}

func ReceivePOBill(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid ID"})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewPOBillService()
	bill, err := service.ReceivePOBill(storeID, uint(id))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, bill)
}

func DeletePOBill(c *gin.Context) {
	idStr := c.Param("id")
	id, err := strconv.ParseUint(idStr, 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid ID"})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewPOBillService()
	err = service.DeletePOBill(storeID, uint(id))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "PO bill deleted successfully"})
}
