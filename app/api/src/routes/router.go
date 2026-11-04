package routes

import (
	"time"

	"tokokurameh-api/src/controllers"
	"tokokurameh-api/src/middlewares"

	"github.com/gin-gonic/gin"
)

func RegisterRoutes(r *gin.Engine) {
	// Shared debounce window — applied inside authenticated groups (after AuthMiddleware)
	// so the request fingerprint can include userID + storeID.
	debounce := middlewares.DebounceMiddleware(1 * time.Second)
	tenantGuard := middlewares.TenantGuard()

	// Public health check — no auth, no debounce (used by CI/CD)
	r.GET("/ping", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok"})
	})

	// Public Auth & Tenant Onboarding
	r.POST("/login", middlewares.LoginRateLimiter(), controllers.Login)
	r.POST("/register", middlewares.LoginRateLimiter(), controllers.Register)

	// Serve Images from DB (public, no auth needed)
	r.GET("/images/:filename", controllers.ServeImage)

	// Health (dev only)
	health := r.Group("/health")
	health.Use(middlewares.AuthMiddleware(), debounce, middlewares.GeneralRateLimiter(), middlewares.RoleMiddleware("dev"))
	{
		health.GET("/", controllers.GetHealthStatus)
		health.POST("/restart", controllers.RestartAPI)
		health.POST("/reboot", controllers.RebootServer)
		health.POST("/restart-mysql", controllers.RestartMySQL)
		health.GET("/logs", controllers.GetSystemLogs)
	}

	// Subscription & Billing (owner & dev)
	subscription := r.Group("/subscription")
	subscription.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter())
	{
		subscription.GET("/status", controllers.GetSubscriptionStatus)
	}

	// Inventory (Pro & Max)
	inventory := r.Group("/inventory")
	inventory.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter(), middlewares.RoleMiddleware("owner", "admin"), middlewares.RequireTier("pro"))
	{
		inventory.GET("/history", controllers.GetInventoryHistory)
	}

	// Categories
	categories := r.Group("/categories")
	categories.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter())
	{
		categories.GET("/", controllers.GetCategories)
		categories.GET("/:id", controllers.GetCategoryByID)
		categories.POST("/", middlewares.RoleMiddleware("owner", "admin"), controllers.CreateCategory)
		categories.PUT("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.UpdateCategory)
		categories.DELETE("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.DeleteCategory)
	}

	// Items
	items := r.Group("/items")
	items.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter())
	{
		items.GET("/", controllers.GetItems)
		items.GET("/search", controllers.SearchItems)
		items.GET("/export/csv", middlewares.RoleMiddleware("owner", "admin", "cashier"), middlewares.RequireTier("pro"), controllers.ExportItems)
		items.POST("/bulk", middlewares.RoleMiddleware("owner", "admin"), controllers.BulkCreateItems)
		items.POST("/", middlewares.RoleMiddleware("owner", "admin"), controllers.CreateItem)
		items.GET("/:id", controllers.GetItemByID)
		items.GET("/:id/manual-changes", middlewares.RoleMiddleware("owner", "admin", "cashier"), controllers.GetManualStockChanges)
		items.GET("/:id/stock-history", middlewares.RoleMiddleware("owner", "admin", "cashier"), controllers.GetManualStockChanges)
		items.PUT("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.UpdateItem)
		items.DELETE("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.DeleteItem)
	}

	// Static route to serve uploaded image files
	r.Static("/uploads", "./uploads")

	// Uploads
	uploadRoute := r.Group("/upload")
	uploadRoute.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter())
	{
		uploadRoute.POST("/image", middlewares.RoleMiddleware("owner", "admin"), controllers.UploadImage)
		uploadRoute.POST("/", middlewares.RoleMiddleware("owner", "admin"), controllers.UploadImage)
		uploadRoute.POST("", middlewares.RoleMiddleware("owner", "admin"), controllers.UploadImage)
	}

	// Transactions
	transactions := r.Group("/transactions")
	transactions.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter(), middlewares.RoleMiddleware("owner", "admin", "cashier"))
	{
		transactions.POST("/", controllers.CreateTransaction)
		transactions.GET("/", controllers.GetTransactions)
		transactions.GET("/history", controllers.GetTransactionHistory)
		transactions.GET("/history/by-date", controllers.GetTransactionHistory)
		transactions.GET("/drafts", controllers.GetDraftTransactions)

		transactions.GET("/:id", controllers.GetTransactionByID)
		transactions.PATCH("/:id", controllers.UpdateTransactionStatus)
		transactions.POST("/:id/refund", controllers.RefundTransaction)
		transactions.DELETE("/:id", controllers.DeleteTransaction)
	}

	// Dashboard
	dashboard := r.Group("/dashboard")
	dashboard.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter(), middlewares.RoleMiddleware("owner"))
	{
		dashboard.GET("/", controllers.GetDashboard)
	}

	// Attendance (Pro only)
	attendance := r.Group("/attendance")
	attendance.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter(), middlewares.RequireTier("pro"))
	{
		attendance.GET("/", middlewares.RoleMiddleware("owner"), controllers.GetAttendances)
		attendance.POST("/", middlewares.RoleMiddleware("owner", "admin", "cashier"), controllers.CreateAttendance)
		attendance.PUT("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.UpdateAttendance)
		attendance.DELETE("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.DeleteAttendance)
		attendance.GET("/today", middlewares.RoleMiddleware("owner", "admin", "cashier"), controllers.GetTodayAttendance)
		attendance.GET("/history", middlewares.RoleMiddleware("owner", "admin"), controllers.GetAttendanceHistory)
	}

	// Users (owner & dev)
	users := r.Group("/users")
	users.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter(), middlewares.RoleMiddleware("owner", "dev"))
	{
		users.GET("/", controllers.GetUsers)
		users.POST("/", controllers.CreateUser)
		users.PUT("/:id", controllers.UpdateUser)
		users.DELETE("/:id", controllers.DeleteUser)
	}

	// PO Bills (owner & admin only - Pro only)
	poBills := r.Group("/po-bills")
	poBills.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter(), middlewares.RoleMiddleware("owner", "admin"), middlewares.RequireTier("pro"))
	{
		poBills.POST("/", controllers.CreatePOBill)
		poBills.GET("/", controllers.GetPOBills)
		poBills.GET("/:id", controllers.GetPOBillByID)
		poBills.PUT("/:id", controllers.UpdatePOBill)
		poBills.PUT("/:id/pay", controllers.MarkAsPaid)
		poBills.PUT("/:id/receive", controllers.ReceivePOBill)
		poBills.DELETE("/:id", controllers.DeletePOBill)
	}

	// Cash Sessions (owner, admin, cashier - Free & Pro)
	cash := r.Group("/cash-sessions")
	cash.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter(), middlewares.RoleMiddleware("owner", "admin", "cashier"))
	{
		cash.GET("/current", controllers.GetCurrentCashSession)
		cash.GET("/history", controllers.GetCashSessionHistory)
		cash.POST("/open", controllers.OpenCashSession)
		cash.POST("/close", controllers.CloseCashSession)
	}

	// Stores (dev only for creation/deletion, dev & owner for update, authenticated users can read their store)
	stores := r.Group("/stores")
	stores.Use(middlewares.AuthMiddleware(), tenantGuard, debounce, middlewares.GeneralRateLimiter())
	{
		stores.GET("/", controllers.GetStores)
		stores.GET("/current", controllers.GetCurrentStore)
		stores.PUT("/current", middlewares.RoleMiddleware("owner", "admin", "dev"), controllers.UpdateCurrentStore)
		stores.GET("/:id", controllers.GetStoreByID)
		stores.POST("/:id/approve-subscription", middlewares.RoleMiddleware("dev"), controllers.ApproveStoreSubscription)
		stores.POST("/", middlewares.RoleMiddleware("dev"), controllers.CreateStore)
		stores.PUT("/:id", middlewares.RoleMiddleware("owner", "dev"), controllers.UpdateStore)
		stores.DELETE("/:id", middlewares.RoleMiddleware("dev"), controllers.DeleteStore)
	}
}
