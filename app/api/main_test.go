package main

import (
	"net/http"
	"net/http/httptest"
	"strings"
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

func TestIsTrustedOrigin(t *testing.T) {
	tests := []struct {
		origin string
		want   bool
	}{
		{origin: "https://klampisdepo.com", want: true},
		{origin: "https://www.klampisdepo.com", want: true},
		{origin: "https://tokokurameh.vercel.app", want: true},
		{origin: "http://localhost:3000", want: true},
		{origin: "https://preview-vincentiusfranklin-projects.vercel.app", want: false},
		{origin: "https://evil.example.com", want: false},
		{origin: "http://localhost:9999", want: false},
		{origin: "https://klampisdepo.com.attacker.example", want: false},
	}

	for _, tt := range tests {
		t.Run(tt.origin, func(t *testing.T) {
			if got := isTrustedOrigin(tt.origin); got != tt.want {
				t.Fatalf("isTrustedOrigin(%q) = %t, want %t", tt.origin, got, tt.want)
			}
		})
	}
}

func TestCORSPreflightForProductionBearerAuth(t *testing.T) {
	gin.SetMode(gin.TestMode)
	r := gin.New()
	r.Use(corsMiddleware())
	r.GET("/resource", func(c *gin.Context) {
		c.Status(http.StatusOK)
	})

	req := httptest.NewRequest(http.MethodOptions, "/resource", nil)
	req.Header.Set("Origin", "https://klampisdepo.com")
	req.Header.Set("Access-Control-Request-Method", http.MethodGet)
	req.Header.Set("Access-Control-Request-Headers", "authorization")
	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)

	if rec.Code != http.StatusNoContent {
		t.Fatalf("trusted production preflight returned %d", rec.Code)
	}
	if got := rec.Header().Get("Access-Control-Allow-Origin"); got != "https://klampisdepo.com" {
		t.Fatalf("unexpected allowed origin %q", got)
	}
	if !strings.Contains(strings.ToLower(rec.Header().Get("Access-Control-Allow-Headers")), "authorization") {
		t.Fatal("Authorization header was not permitted for bearer authentication")
	}
	if rec.Header().Get("Access-Control-Allow-Credentials") != "" {
		t.Fatal("credentialed CORS should not be enabled without cookie-based authentication")
	}
}

func TestCORSRejectsVercelPreviewOrigin(t *testing.T) {
	gin.SetMode(gin.TestMode)
	r := gin.New()
	r.Use(corsMiddleware())
	r.GET("/resource", func(c *gin.Context) {
		c.Status(http.StatusOK)
	})

	req := httptest.NewRequest(http.MethodOptions, "/resource", nil)
	req.Header.Set("Origin", "https://random-preview-vincentiusfranklin-projects.vercel.app")
	req.Header.Set("Access-Control-Request-Method", http.MethodGet)
	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)

	if rec.Code != http.StatusForbidden {
		t.Fatalf("untrusted preview preflight returned %d, want %d", rec.Code, http.StatusForbidden)
	}
	if got := rec.Header().Get("Access-Control-Allow-Origin"); got != "" {
		t.Fatalf("untrusted origin received allow-origin header %q", got)
	}
}
