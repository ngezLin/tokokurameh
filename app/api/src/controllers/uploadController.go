package controllers

import (
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"time"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils"

	"github.com/gin-gonic/gin"
)

func UploadImage(c *gin.Context) {
	var finalMimeType string
	var extension string

	file, err := c.FormFile("image")
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "No image uploaded. Send the file using the 'image' field."})
		return
	}

	if file.Size > 5<<20 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "File too large (max 5MB)"})
		return
	}

	openedFile, err := file.Open()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to open uploaded file"})
		return
	}
	defer openedFile.Close()

	fileBytes, err := io.ReadAll(openedFile)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to read file content"})
		return
	}

	finalMimeType = http.DetectContentType(fileBytes)

	// Validate MIME type and set extension
	if finalMimeType == "image/png" {
		extension = ".png"
	} else if finalMimeType == "image/webp" {
		extension = ".webp"
	} else if finalMimeType == "image/gif" {
		extension = ".gif"
	} else if finalMimeType == "image/jpeg" {
		extension = ".jpg"
	} else {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid file type. Only JPEG, PNG, WEBP, and GIF are allowed"})
		return
	}

	newFileName := fmt.Sprintf("img_%d%s", time.Now().UnixNano(), extension)
	if err := os.MkdirAll(utils.ImageUploadDir, 0755); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to prepare image storage"})
		return
	}
	imagePath := filepath.Join(utils.ImageUploadDir, newFileName)
	if err := os.WriteFile(imagePath, fileBytes, 0644); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to save image"})
		return
	}

	imageRecord := models.Image{
		FileName: newFileName,
		MimeType: finalMimeType,
	}

	if err := config.DB.Create(&imageRecord).Error; err != nil {
		_ = os.Remove(imagePath)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to save image to database"})
		return
	}

	// Return new /images/ URL
	fileURL := fmt.Sprintf("/images/%s", newFileName)
	c.JSON(http.StatusOK, gin.H{
		"message": "File uploaded successfully",
		"url":     fileURL,
	})
}
