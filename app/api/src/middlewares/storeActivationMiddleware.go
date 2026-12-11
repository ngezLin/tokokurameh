package middlewares

import (
	"errors"
	"net/http"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

func StoreActivationGuard() gin.HandlerFunc {
	return func(c *gin.Context) {
		if c.Request.Method == http.MethodOptions || common.GetUserRole(c) == "dev" {
			c.Next()
			return
		}

		storeID := common.GetStoreID(c)
		if storeID == nil || *storeID == 0 {
			c.AbortWithStatusJSON(http.StatusForbidden, gin.H{
				"error": "Store context not found",
				"code":  "STORE_REQUIRED",
			})
			return
		}

		var store models.Store
		if err := config.DB.Select("is_active").First(&store, *storeID).Error; err != nil {
			if errors.Is(err, gorm.ErrRecordNotFound) {
				c.AbortWithStatusJSON(http.StatusForbidden, gin.H{
					"error": "Store is unavailable",
					"code":  "STORE_INACTIVE",
				})
				return
			}
			c.AbortWithStatusJSON(http.StatusServiceUnavailable, gin.H{
				"error": "Unable to verify store activation",
			})
			return
		}

		if !store.IsActive {
			c.AbortWithStatusJSON(http.StatusForbidden, gin.H{
				"error": "Store is inactive",
				"code":  "STORE_INACTIVE",
			})
			return
		}

		c.Next()
	}
}
