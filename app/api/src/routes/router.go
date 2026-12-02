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
	protected := func(extra ...gin.HandlerFunc) []gin.HandlerFunc {
		handlers := []gin.HandlerFunc{
			middlewares.AuthMiddleware(),
			tenantGuard,
			debounce,
			middlewares.GeneralRateLimiter(),
		}
		return append(handlers, extra...)
	}

	// Public health check — no auth, no debounce (used by CI/CD)
	r.GET("/ping", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok"})
	})

	// Public authentication endpoint.
	r.POST("/login", middlewares.LoginRateLimiter(), controllers.Login)

	// Serve Images from DB (public, no auth needed)
	r.GET("/images/:filename", controllers.ServeImage)

	// Health is intentionally not tenant-scoped; only dev users may access it.
	health := r.Group("/health")
	health.Use(middlewares.AuthMiddleware(), debounce, middlewares.GeneralRateLimiter(), middlewares.RoleMiddleware("dev"))
	{
		health.GET("/", controllers.GetHealthStatus)
		health.POST("/restart", controllers.RestartAPI)
		health.POST("/reboot", controllers.RebootServer)
		health.POST("/restart-mysql", controllers.RestartMySQL)
	}

	// Authenticated tenant users and dev users can check subscription status.
	subscription := r.Group("/subscription", protected()...)
	{
		subscription.GET("/status", controllers.GetSubscriptionStatus)
	}

	// Inventory history is limited to owners/admins (and dev users) on Pro or Max stores.
	inventory := r.Group("/inventory", protected(middlewares.RoleMiddleware("owner", "admin"), middlewares.RequireTier("pro"))...)
	{
		inventory.GET("/history", controllers.GetInventoryHistory)
	}

	// Authenticated users can read categories; owners/admins and dev users can manage them.
	categories := r.Group("/categories", protected()...)
	{
		categories.GET("/", controllers.GetCategories)
		categories.GET("/:id", controllers.GetCategoryByID)
		categories.POST("/", middlewares.RoleMiddleware("owner", "admin"), controllers.CreateCategory)
		categories.PUT("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.UpdateCategory)
		categories.DELETE("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.DeleteCategory)
	}

	// Authenticated users can read items; route-level checks restrict management actions to owners/admins and dev users.
	items := r.Group("/items", protected()...)
	{
		items.GET("/", controllers.GetItems)
		items.GET("/search", controllers.SearchItems)
		items.GET("/export/csv", middlewares.RoleMiddleware("owner", "admin", "cashier"), middlewares.RequireTier("pro"), controllers.ExportItems)
		items.POST("/bulk", middlewares.RoleMiddleware("owner", "admin"), controllers.BulkCreateItems)
		items.POST("/", middlewares.RoleMiddleware("owner", "admin"), controllers.CreateItem)
		items.GET("/:id", controllers.GetItemByID)
		items.GET("/:id/manual-changes", middlewares.RoleMiddleware("owner", "admin", "cashier"), controllers.GetManualStockChanges)
		items.PUT("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.UpdateItem)
		items.DELETE("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.DeleteItem)
	}

	// Static route to serve uploaded image files
	r.Static("/uploads", "./uploads")

	// Image uploads are available to authenticated owners/admins and dev users.
	uploadRoute := r.Group("/upload", protected()...)
	{
		uploadRoute.POST("/image", middlewares.RoleMiddleware("owner", "admin"), controllers.UploadImage)
	}

	// Transactions are available to owners, admins, cashiers, and dev users.
	transactions := r.Group("/transactions", protected(middlewares.RoleMiddleware("owner", "admin", "cashier"))...)
	{
		transactions.POST("/", controllers.CreateTransaction)
		transactions.GET("/", controllers.GetTransactions)
		transactions.GET("/history", controllers.GetTransactionHistory)
		// Same handler as /history; verify external clients before removing this alias.
		transactions.GET("/history/by-date", controllers.GetTransactionHistory)
		transactions.GET("/drafts", controllers.GetDraftTransactions)

		transactions.GET("/:id", controllers.GetTransactionByID)
		transactions.PATCH("/:id", controllers.UpdateTransactionStatus)
		transactions.POST("/:id/refund", controllers.RefundTransaction)
		transactions.DELETE("/:id", controllers.DeleteTransaction)
	}

	// Dashboard access is restricted to owners and dev users.
	dashboard := r.Group("/dashboard", protected(middlewares.RoleMiddleware("owner"))...)
	{
		dashboard.GET("/", controllers.GetDashboard)
	}

	// Attendance requires Pro; route-level roles govern owner/admin/cashier actions, with dev bypass.
	attendance := r.Group("/attendance", protected(middlewares.RequireTier("pro"))...)
	{
		attendance.GET("/", middlewares.RoleMiddleware("owner"), controllers.GetAttendances)
		attendance.POST("/", middlewares.RoleMiddleware("owner", "admin", "cashier"), controllers.CreateAttendance)
		attendance.PUT("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.UpdateAttendance)
		attendance.DELETE("/:id", middlewares.RoleMiddleware("owner", "admin"), controllers.DeleteAttendance)
		attendance.GET("/today", middlewares.RoleMiddleware("owner", "admin", "cashier"), controllers.GetTodayAttendance)
		attendance.GET("/history", middlewares.RoleMiddleware("owner", "admin"), controllers.GetAttendanceHistory)
	}

	// User management is limited to owners and dev users.
	users := r.Group("/users", protected(middlewares.RoleMiddleware("owner", "dev"))...)
	{
		users.GET("/", controllers.GetUsers)
		users.POST("/", controllers.CreateUser)
		users.PUT("/:id", controllers.UpdateUser)
		users.DELETE("/:id", controllers.DeleteUser)
	}

	// PO bills are limited to owners/admins (and dev users) on Pro or Max stores.
	poBills := r.Group("/po-bills", protected(middlewares.RoleMiddleware("owner", "admin"), middlewares.RequireTier("pro"))...)
	{
		poBills.POST("/", controllers.CreatePOBill)
		poBills.GET("/", controllers.GetPOBills)
		poBills.GET("/:id", controllers.GetPOBillByID)
		poBills.PUT("/:id", controllers.UpdatePOBill)
		poBills.PUT("/:id/pay", controllers.MarkAsPaid)
		poBills.PUT("/:id/receive", controllers.ReceivePOBill)
		poBills.DELETE("/:id", controllers.DeletePOBill)
	}

	// Cash sessions are available to owners, admins, cashiers, and dev users.
	cash := r.Group("/cash-sessions", protected(middlewares.RoleMiddleware("owner", "admin", "cashier"))...)
	{
		cash.GET("/current", controllers.GetCurrentCashSession)
		cash.GET("/history", controllers.GetCashSessionHistory)
		cash.POST("/open", controllers.OpenCashSession)
		cash.POST("/close", controllers.CloseCashSession)
	}

	// Authenticated users can access store routes; route-level roles and dev bypass govern management.
	stores := r.Group("/stores", protected()...)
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
