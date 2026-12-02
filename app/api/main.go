package main

import (
	"context"
	"log"
	"net"
	"net/http"
	"os"
	"os/signal"
	"strings"
	"syscall"
	"time"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/middlewares"
	"tokokurameh-api/src/routes"
)

func main() {
	// Load env FIRST, ignore error if file doesn't exist
	_ = godotenv.Load()

	// Force global timezone to Asia/Jakarta (WIB)
	loc, err := time.LoadLocation("Asia/Jakarta")
	if err == nil {
		time.Local = loc
	} else {
		// Fallback if OS lacks tzdata
		time.Local = time.FixedZone("WIB", 7*3600)
	}

	// Connect DB
	config.ConnectDatabase()

	r := gin.Default()
	r.MaxMultipartMemory = 8 << 20 // 8 MB max memory for multipart uploads
	if err := configureTrustedProxies(r); err != nil {
		log.Fatalf("failed to configure trusted proxies: %v", err)
	}

	r.Use(middlewares.SecurityMiddleware())

	r.Use(cors.New(cors.Config{
		AllowOriginFunc: func(origin string) bool {
			if origin == "https://klampisdepo.com" ||
				origin == "https://www.klampisdepo.com" ||
				origin == "https://tokokurameh.vercel.app" ||
				strings.HasSuffix(origin, "-vincentiusfranklin-projects.vercel.app") {
				return true
			}
			// Allow all local development and test environments
			if origin == "http://localhost" ||
				strings.HasPrefix(origin, "http://localhost:") ||
				strings.HasPrefix(origin, "http://127.0.0.1:") {
				return true
			}
			return false
		},
		AllowMethods:     []string{"GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"},
		AllowHeaders:     []string{"Origin", "Content-Type", "Authorization", "X-Store-ID", "X-Idempotency-Key", "x-idempotency-key", "Accept", "X-Requested-With"},
		AllowCredentials: true,
	}))

	routes.RegisterRoutes(r)

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	host := os.Getenv("HOST")
	if host == "" {
		host = "0.0.0.0"
	}

	srv := &http.Server{
		Addr:    net.JoinHostPort(host, port),
		Handler: r,
	}

	// Initializing the server in a goroutine so that
	// it won't block the graceful shutdown handling below
	go func() {
		log.Println("Server running on port", port)
		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatalf("listen: %s\n", err)
		}
	}()

	// Wait for interrupt signal to gracefully shutdown the server with
	// a timeout of 30 seconds.
	quit := make(chan os.Signal, 1)
	// kill (no param) default send syscall.SIGTERM
	// kill -2 is syscall.SIGINT
	// kill -9 is syscall.SIGKILL but can't be caught, so don't need add it
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit
	log.Println("Shutting down server...")

	// The context is used to inform the server it has 30 seconds to finish
	// the request it is currently handling
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	if err := srv.Shutdown(ctx); err != nil {
		log.Fatal("Server forced to shutdown: ", err)
	}

	log.Println("Server exiting")
}

// configureTrustedProxies restricts forwarded IP header trust to loopback
// so Gin only honors X-Forwarded-For / X-Real-IP set by the local Nginx reverse proxy.
func configureTrustedProxies(r *gin.Engine) error {
	return r.SetTrustedProxies([]string{"127.0.0.1", "::1"})
}
