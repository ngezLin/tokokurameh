package controllers

import (
	"errors"
	"net/http"
	"strconv"

	"tokokurameh-api/src/dtos"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/services"
	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

func GetItems(c *gin.Context) {
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "10"))
	missingBuyPrice, _ := strconv.ParseBool(c.DefaultQuery("missing_buy_price", "false"))

	if pageSize > 100 {
		pageSize = 100 // Hard cap to prevent memory exhaustion
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewItemService()
	response, err := service.GetItems(storeID, dtos.ItemFilter{
		Page:            page,
		PageSize:        pageSize,
		MissingBuyPrice: missingBuyPrice,
	}, common.GetUserRole(c))

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"data": response.Data,
		"meta": response.Meta,
	})
}

func SearchItems(c *gin.Context) {
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "10"))
	name := c.Query("name")
	skipCount, _ := strconv.ParseBool(c.DefaultQuery("skip_count", "false"))
	missingBuyPrice, _ := strconv.ParseBool(c.DefaultQuery("missing_buy_price", "false"))

	if pageSize > 100 {
		pageSize = 100 // Hard cap to prevent memory exhaustion
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewItemService()
	response, err := service.SearchItems(storeID, dtos.ItemFilter{
		Page:            page,
		PageSize:        pageSize,
		Name:            name,
		SkipCount:       skipCount,
		MissingBuyPrice: missingBuyPrice,
	}, common.GetUserRole(c))

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"data": response.Data,
		"meta": response.Meta,
	})
}

func GetItemByID(c *gin.Context) {
	storeID := common.ResolveStoreID(c)
	service := services.NewItemService()
	item, err := service.GetItemByID(storeID, c.Param("id"), common.GetUserRole(c))
	if err != nil {
		if errors.Is(err, services.ErrItemNotFound) {
			c.JSON(http.StatusNotFound, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusOK, item)
}

func CreateItem(c *gin.Context) {
	var input dtos.CreateItemInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewItemService()
	item, err := service.CreateItem(storeID, input, common.GetUserID(c), c.ClientIP(), common.GetUserRole(c))

	if err != nil {
		if errors.Is(err, services.ErrItemAlreadyExists) {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}
		if errors.Is(err, services.ErrItemLimitReached) {
			c.JSON(http.StatusForbidden, gin.H{
				"error": err.Error(),
				"code":  "ITEM_LIMIT_REACHED",
			})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, item)
}

func UpdateItem(c *gin.Context) {
	var input dtos.UpdateItemInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewItemService()
	item, err := service.UpdateItem(storeID, c.Param("id"), input, common.GetUserID(c), c.ClientIP(), common.GetUserRole(c))

	if err != nil {
		if errors.Is(err, services.ErrItemNotFound) {
			c.JSON(http.StatusNotFound, gin.H{"error": err.Error()})
			return
		}
		if errors.Is(err, services.ErrItemAlreadyExists) {
			c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, item)
}

func DeleteItem(c *gin.Context) {
	storeID := common.ResolveStoreID(c)
	service := services.NewItemService()
	err := service.DeleteItem(storeID, c.Param("id"), common.GetUserID(c), c.ClientIP())

	if err != nil {
		if errors.Is(err, services.ErrItemNotFound) {
			c.JSON(http.StatusNotFound, gin.H{"error": err.Error()})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "Item deleted successfully"})
}

func BulkCreateItems(c *gin.Context) {
	var inputs []models.Item
	if err := c.ShouldBindJSON(&inputs); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	storeID := common.ResolveStoreID(c)
	service := services.NewItemService()
	items, err := service.BulkCreateItems(storeID, inputs, common.GetUserID(c), c.ClientIP(), common.GetUserRole(c))

	if err != nil {
		if errors.Is(err, services.ErrItemLimitReached) {
			c.JSON(http.StatusForbidden, gin.H{
				"error": err.Error(),
				"code":  "ITEM_LIMIT_REACHED",
			})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, items)
}

func ExportItems(c *gin.Context) {
	c.Header("Content-Description", "File Transfer")
	c.Header("Content-Disposition", "attachment; filename=\"items.csv\"")
	c.Header("Content-Type", "text/csv")
	c.Header("Transfer-Encoding", "chunked")

	storeID := common.ResolveStoreID(c)
	service := services.NewItemService()
	if err := service.ExportItems(storeID, c.Writer, common.GetUserRole(c)); err != nil {
		c.AbortWithError(http.StatusInternalServerError, err)
		return
	}
}

func GetManualStockChanges(c *gin.Context) {
	idParam := c.Param("id")

	// Inject item_id into the query parameters so ShouldBindQuery validation succeeds
	q := c.Request.URL.Query()
	q.Set("item_id", idParam)
	c.Request.URL.RawQuery = q.Encode()

	var filter dtos.InventoryFilter
	if err := c.ShouldBindQuery(&filter); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// override item id
	if parsed, err := strconv.ParseUint(idParam, 10, 64); err == nil {
		filter.ItemID = uint(parsed)
	} else {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid item id"})
		return
	}

	// force type to adjustment so only manual changes are returned
	filter.Type = "adjustment"

	storeID := common.ResolveStoreID(c)
	service := services.NewInventoryService()
	response, err := service.GetInventoryHistory(storeID, filter)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, response)
}
