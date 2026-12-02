package controllers

import (
	"net/http"
	"os"
	"path/filepath"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils"

	"github.com/gin-gonic/gin"
)

// ServeImage reads image metadata from the database and bytes from local storage.
func ServeImage(c *gin.Context) {
	filename := c.Param("filename")

	var image models.Image
	if err := config.DB.Where("file_name = ?", filename).First(&image).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Image not found"})
		return
	}

	decodedBytes, err := os.ReadFile(filepath.Join(utils.ImageUploadDir, filepath.Base(filename)))
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Image file not found"})
		return
	}

	c.Data(http.StatusOK, image.MimeType, decodedBytes)
}
