package main

import (
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/gin-gonic/gin"
)

func TestConfigureTrustedProxies(t *testing.T) {
	gin.SetMode(gin.TestMode)
	r := gin.New()
	if err := configureTrustedProxies(r); err != nil {
		t.Fatalf("configureTrustedProxies failed: %v", err)
	}

	r.GET("/ip", func(c *gin.Context) {
		c.String(http.StatusOK, c.ClientIP())
	})

	t.Run("trusts forwarded IP from loopback nginx", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/ip", nil)
		req.RemoteAddr = "127.0.0.1:54321"
		req.Header.Set("X-Forwarded-For", "203.0.113.50")
		req.Header.Set("X-Real-IP", "203.0.113.50")

		w := httptest.NewRecorder()
		r.ServeHTTP(w, req)

		if got := w.Body.String(); got != "203.0.113.50" {
			t.Fatalf("expected client IP 203.0.113.50, got %q", got)
		}
	})

	t.Run("ignores spoofed forwarded IP from untrusted remote", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/ip", nil)
		req.RemoteAddr = "198.51.100.10:54321"
		req.Header.Set("X-Forwarded-For", "203.0.113.50")
		req.Header.Set("X-Real-IP", "203.0.113.50")

		w := httptest.NewRecorder()
		r.ServeHTTP(w, req)

		if got := w.Body.String(); got != "198.51.100.10" {
			t.Fatalf("expected client IP 198.51.100.10, got %q", got)
		}
	})
}
