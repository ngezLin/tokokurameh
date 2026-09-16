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
	// If the user is dev or owner, allow query param and X-Store-ID to override their default store
	if userRole == "dev" || userRole == "owner" {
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

	if sid := GetStoreID(c); sid != nil && *sid > 0 {
		return *sid
	}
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
	return 1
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
