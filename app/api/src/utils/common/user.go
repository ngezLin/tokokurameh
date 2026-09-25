package common

import (
	"encoding/json"
	"strconv"

	"github.com/gin-gonic/gin"
)

func GetUserRole(c *gin.Context) string {
	if role, exists := c.Get("role"); exists {
		if r, ok := role.(string); ok {
			return r
		}
	}
	return ""
}

func GetUserID(c *gin.Context) *uint {
	if value, exists := c.Get("userID"); exists {
		switch val := value.(type) {
		case uint:
			id := val
			return &id
		case int:
			id := uint(val)
			return &id
		case int64:
			id := uint(val)
			return &id
		case uint64:
			id := uint(val)
			return &id
		case float64:
			id := uint(val)
			return &id
		}
	}
	return nil
}

func GetStoreID(c *gin.Context) *uint {
	if value, exists := c.Get("storeID"); exists {
		switch val := value.(type) {
		case uint:
			id := val
			return &id
		case int:
			id := uint(val)
			return &id
		case int64:
			id := uint(val)
			return &id
		case uint64:
			id := uint(val)
			return &id
		case float64:
			id := uint(val)
			return &id
		}
	}
	return nil
}

func ResolveStoreID(c *gin.Context) uint {
	userRole := GetUserRole(c)
	// ONLY dev (platform superadmin) is allowed to switch or override store across clients
	if userRole == "dev" {
		if q := c.Query("store_id"); q != "" {
			if val, err := strconv.ParseUint(q, 10, 32); err == nil && val > 0 {
				return uint(val)
			}
		}
		if h := c.GetHeader("X-Store-ID"); h != "" {
			if val, err := strconv.ParseUint(h, 10, 32); err == nil && val > 0 {
				return uint(val)
			}
		}
	}

	// All other roles (owner, admin, cashier) are strictly locked to their assigned store
	if sid := GetStoreID(c); sid != nil && *sid > 0 {
		return *sid
	}
	return 0
}

func ToJSONString(v interface{}) *string {
	if v == nil {
		return nil
	}
	bytes, err := json.Marshal(v)
	if err != nil {
		return nil
	}
	str := string(bytes)
	return &str
}

func GetStringValue(ptr *string) string {
	if ptr != nil {
		return *ptr
	}
	return ""
}
