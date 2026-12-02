package middlewares

import (
	"net/http"
	"strings"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

// AuthMiddleware untuk memeriksa JWT
func AuthMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		// Allow OPTIONS requests to pass through without authentication
		if c.Request.Method == "OPTIONS" {
			c.Next()
			return
		}

		authHeader := c.GetHeader("Authorization")
		if authHeader == "" {
			c.JSON(http.StatusUnauthorized, gin.H{"error": "Authorization header required"})
			c.Abort()
			return
		}

		tokenStr := strings.TrimPrefix(authHeader, "Bearer ")
		claims, err := utils.VerifyToken(tokenStr)
		if err != nil {
			c.JSON(http.StatusUnauthorized, gin.H{"error": "Invalid or expired token"})
			c.Abort()
			return
		}
		var user models.User
		if err := config.DB.Select("id", "role", "store_id").First(&user, claims.UserID).Error; err != nil {
			status := http.StatusUnauthorized
			if err != gorm.ErrRecordNotFound {
				status = http.StatusServiceUnavailable
			}
			c.JSON(status, gin.H{"error": "Unable to verify current account access"})
			c.Abort()
			return
		}

		// simpan info user di context
		c.Set("userID", user.ID)
		c.Set("role", user.Role)
		if user.StoreID != nil {
			c.Set("storeID", *user.StoreID)
		}

		c.Next()
	}
}

// RoleMiddleware untuk role-based access (admin/cashier)
func RoleMiddleware(allowedRoles ...string) gin.HandlerFunc {
	return func(c *gin.Context) {
		// Allow OPTIONS requests to pass through
		if c.Request.Method == "OPTIONS" {
			c.Next()
			return
		}

		role, exists := c.Get("role")
		if !exists {
			c.JSON(http.StatusForbidden, gin.H{"error": "Role not found"})
			c.Abort()
			return
		}
		userRole := role.(string)
		if userRole == "dev" {
			c.Next()
			return
		}
		for _, r := range allowedRoles {
			if userRole == r {
				c.Next()
				return
			}
		}
		c.JSON(http.StatusForbidden, gin.H{"error": "Access denied"})
		c.Abort()
	}
}
