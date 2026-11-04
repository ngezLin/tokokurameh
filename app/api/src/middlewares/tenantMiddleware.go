package middlewares

import (
	"net/http"

	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

// TenantGuard ensures non-dev authenticated requests have a valid store context.
// Prevents tenant leakage and unauthorized access when a user is not linked to any store.
func TenantGuard() gin.HandlerFunc {
	return func(c *gin.Context) {
		if c.Request.Method == "OPTIONS" {
			c.Next()
			return
		}

		userRole := common.GetUserRole(c)
		if userRole == "dev" {
			c.Next()
			return
		}

		storeID := common.ResolveStoreID(c)
		if storeID == 0 {
			c.AbortWithStatusJSON(http.StatusForbidden, gin.H{
				"error": "Store context not found. You must be assigned to an active store.",
				"code":  "STORE_REQUIRED",
			})
			return
		}

		c.Next()
	}
}
