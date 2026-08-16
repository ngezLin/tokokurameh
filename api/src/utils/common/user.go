package common

import (
	"encoding/json"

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
