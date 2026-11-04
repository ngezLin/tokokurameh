package middlewares

import (
	"net/http"
	"time"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils/common"

	"github.com/gin-gonic/gin"
)

// RequireTier checks whether the store has the required subscription tier ('pro' or 'max').
func RequireTier(minTier string) gin.HandlerFunc {
	return func(c *gin.Context) {
		// Platform superadmin / dev can bypass tier gates
		if common.GetUserRole(c) == "dev" {
			c.Next()
			return
		}

		storeID := common.ResolveStoreID(c)
		if storeID == 0 {
			c.AbortWithStatusJSON(http.StatusForbidden, gin.H{
				"error": "Store context not found",
				"code":  "STORE_REQUIRED",
			})
			return
		}

		var store models.Store
		if err := config.DB.Select("id", "tier", "subscription_status", "subscription_expires_at").First(&store, storeID).Error; err != nil {
			c.AbortWithStatusJSON(http.StatusInternalServerError, gin.H{
				"error": "Failed to verify store subscription",
			})
			return
		}

		tier := store.Tier
		if tier == "" {
			tier = "free"
		}

		// Check expiration if subscription_expires_at is set
		if store.SubscriptionExpiresAt != nil && time.Now().After(*store.SubscriptionExpiresAt) {
			tier = "free"
		}

		if store.SubscriptionStatus == "expired" {
			tier = "free"
		}

		// Tier hierarchy: free (0) < pro (1) < max (2)
		tierLevel := map[string]int{"free": 0, "pro": 1, "max": 2}
		currentLevel := tierLevel[tier]
		requiredLevel := tierLevel[minTier]

		if currentLevel < requiredLevel {
			c.AbortWithStatusJSON(http.StatusForbidden, gin.H{
				"error":         "Fitur ini membutuhkan langganan Tokoku Rameh Pro.",
				"code":          "UPGRADE_REQUIRED",
				"required_tier": minTier,
				"current_tier":  tier,
			})
			return
		}

		c.Next()
	}
}
