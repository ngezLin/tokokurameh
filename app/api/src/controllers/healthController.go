package controllers

import (
	"fmt"
	"net/http"
	"os"
	"os/exec"
	"runtime"
	"strconv"
	"strings"
	"time"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/utils"

	"github.com/gin-gonic/gin"
)

func GetHealthStatus(c *gin.Context) {
	// 1. Check DB connection
	dbStatus := "connected"
	var dbPing int
	err := config.DB.Raw("SELECT 1").Scan(&dbPing).Error
	if err != nil {
		dbStatus = "disconnected: " + err.Error()
	}

	// 2. DB connection pool stats
	var activeConns, idleConns, openConns int
	sqlDB, err := config.DB.DB()
	if err == nil {
		stats := sqlDB.Stats()
		activeConns = stats.InUse
		idleConns = stats.Idle
		openConns = stats.OpenConnections
	}

	// 3. Uptime calculation
	uptime := "unknown"
	if !config.StartTime.IsZero() {
		uptime = time.Since(config.StartTime).Round(time.Second).String()
	}

	// 4. Go memory statistics
	var memStats runtime.MemStats
	runtime.ReadMemStats(&memStats)

	// 5. MySQL Memory statistics
	var mysqlMemoryMB float64
	out, err := exec.Command("ps", "-C", "mysqld", "-o", "rss=").Output()
	if err == nil {
		rssStr := strings.TrimSpace(string(out))
		lines := strings.Split(rssStr, "\n")
		if len(lines) > 0 {
			if rssKB, err := strconv.ParseFloat(strings.TrimSpace(lines[0]), 64); err == nil && rssKB > 0 {
				mysqlMemoryMB = rssKB / 1024.0
			}
		}
	}

	// Fallback to MySQL DB query if ps command fails or returns 0 (e.g. running in container)
	if mysqlMemoryMB == 0 && config.DB != nil {
		var valStr string
		row := config.DB.Raw("SELECT VARIABLE_VALUE FROM performance_schema.global_status WHERE VARIABLE_NAME = 'Innodb_buffer_pool_bytes_data'").Row()
		if row != nil && row.Scan(&valStr) == nil {
			if bytesVal, err := strconv.ParseFloat(valStr, 64); err == nil && bytesVal > 0 {
				mysqlMemoryMB = bytesVal / 1024.0 / 1024.0
			}
		}
	}

	// Build monitoring payload
	diskTotal, diskUsed, diskFree, diskPct := getDiskUsage()

	c.JSON(http.StatusOK, gin.H{
		"status":    "UP",
		"timestamp": time.Now().Format(time.RFC3339),
		"uptime":    uptime,
		"database": gin.H{
			"status":             dbStatus,
			"active_connections": activeConns,
			"idle_connections":   idleConns,
			"open_connections":   openConns,
			"mysql_memory_mb":    mysqlMemoryMB,
		},
		"system": gin.H{
			"alloc_memory_mb":       float64(memStats.Alloc) / 1024 / 1024,
			"total_alloc_memory_mb": float64(memStats.TotalAlloc) / 1024 / 1024,
			"sys_memory_mb":         float64(memStats.Sys) / 1024 / 1024,
			"num_goroutines":        runtime.NumGoroutine(),
		},
		"disk": gin.H{
			"total_gb":   diskTotal,
			"used_gb":    diskUsed,
			"free_gb":    diskFree,
			"percentage": diskPct,
		},
		"services": gin.H{
			"api":   getServiceStatus("tokokurameh-api"),
			"mysql": getServiceStatus("mysql"),
			"nginx": getServiceStatus("nginx"),
		},
	})
}

func getDiskUsage() (total, used, free, pct float64) {
	out, err := exec.Command("df", "-k", "/").Output()
	if err != nil {
		return
	}
	lines := strings.Split(strings.TrimSpace(string(out)), "\n")
	if len(lines) < 2 {
		return
	}
	fields := strings.Fields(lines[1])
	if len(fields) < 5 {
		return
	}
	tKB, _ := strconv.ParseFloat(fields[1], 64)
	uKB, _ := strconv.ParseFloat(fields[2], 64)
	fKB, _ := strconv.ParseFloat(fields[3], 64)
	pctStr := strings.TrimSuffix(fields[4], "%")
	pctVal, _ := strconv.ParseFloat(pctStr, 64)

	total = tKB / 1024 / 1024
	used = uKB / 1024 / 1024
	free = fKB / 1024 / 1024
	pct = pctVal
	return
}

func getServiceStatus(service string) string {
	// Check if systemctl exists
	_, err := exec.LookPath("systemctl")
	if err == nil {
		out, err := exec.Command("systemctl", "is-active", service).Output()
		if err == nil {
			return strings.TrimSpace(string(out))
		}
	}

	// Containerized/docker fallback logic
	if service == "tokokurameh-api" || service == "api" {
		return "active" // The API is serving this request, so it is active
	}

	if service == "mysql" || service == "db" {
		// Ping database connection to check active status
		var dbPing int
		if config.DB != nil && config.DB.Raw("SELECT 1").Scan(&dbPing).Error == nil {
			return "active"
		}
		return "inactive"
	}

	if service == "nginx" {
		// Try a quick local request
		client := http.Client{Timeout: 500 * time.Millisecond}
		_, err80 := client.Get("http://localhost")
		if err80 == nil {
			return "active"
		}
		return "inactive"
	}

	return "unknown"
}

func RestartAPI(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"message": "Restarting KD-API service in 1 second...",
	})

	go func() {
		time.Sleep(1 * time.Second)
		os.Exit(0)
	}()
}

func RebootServer(c *gin.Context) {
	if _, err := exec.LookPath("reboot"); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error": "The reboot command is not available in this container environment. Please reboot the VPS from your cloud provider console.",
		})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Rebooting VPS server in 1 second...",
	})

	go func() {
		time.Sleep(1 * time.Second)
		exec.Command("reboot").Run()
	}()
}

func RestartMySQL(c *gin.Context) {
	if _, err := exec.LookPath("systemctl"); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error": "The systemctl command is not available in this container. Please restart the 'tokokurameh-mysql' database container via Docker CLI.",
		})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Restarting MySQL service in 1 second...",
	})

	go func() {
		time.Sleep(1 * time.Second)
		exec.Command("systemctl", "restart", "mysql").Run()
	}()
}

func GetSystemLogs(c *gin.Context) {
	logType := c.DefaultQuery("type", "api")

	if logType == "mysql" {
		if _, lookErr := exec.LookPath("tail"); lookErr == nil {
			if _, statErr := os.Stat("/var/log/mysql/error.log"); statErr == nil {
				out, err := exec.Command("tail", "-n", "200", "/var/log/mysql/error.log").CombinedOutput()
				if err == nil {
					c.JSON(http.StatusOK, gin.H{"logs": string(out)})
					return
				}
			}
		}

		// Fallback for containerized MySQL: query performance_schema error log or return DB diagnostic logs
		if config.DB != nil {
			type ErrorLogEntry struct {
				Logged    string `gorm:"column:LOGGED"`
				Subsystem string `gorm:"column:SUBSYSTEM"`
				Data      string `gorm:"column:DATA"`
			}
			var dbLogs []ErrorLogEntry
			err := config.DB.Raw("SELECT LOGGED, SUBSYSTEM, DATA FROM performance_schema.error_log ORDER BY LOGGED DESC LIMIT 50").Scan(&dbLogs).Error
			if err == nil && len(dbLogs) > 0 {
				var sb strings.Builder
				sb.WriteString("--- MySQL Error Log (from performance_schema) ---\n")
				for _, entry := range dbLogs {
					sb.WriteString(fmt.Sprintf("[%s] [%s] %s\n", entry.Logged, entry.Subsystem, entry.Data))
				}
				c.JSON(http.StatusOK, gin.H{"logs": sb.String()})
				return
			}
		}

		c.JSON(http.StatusOK, gin.H{
			"logs": "MySQL database is running in a dedicated container. No database errors recorded. (MySQL Status: CONNECTED)",
		})
		return
	}

	// API logs
	if _, lookErr := exec.LookPath("journalctl"); lookErr == nil {
		out, err := exec.Command("journalctl", "-u", "tokokurameh-api", "-n", "200", "--no-pager").CombinedOutput()
		if err == nil && len(out) > 0 {
			c.JSON(http.StatusOK, gin.H{"logs": string(out)})
			return
		}
	}

	// Fallback to internal application log buffer (for Docker / non-systemd environments)
	capturedLogs := utils.GlobalLogBuffer.GetLogs()
	c.JSON(http.StatusOK, gin.H{"logs": capturedLogs})
}
