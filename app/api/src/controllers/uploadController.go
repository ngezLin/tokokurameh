package controllers

import (
	"encoding/base64"
	"fmt"
	"io"
	"net/http"
	"time"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/models"

	"github.com/gin-gonic/gin"
)

func UploadImage(c *gin.Context) {
	var finalBase64 string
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
	finalBase64 = base64.StdEncoding.EncodeToString(fileBytes)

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

	// Save to Database
	imageRecord := models.Image{
		FileName: newFileName,
		Data:     finalBase64,
		MimeType: finalMimeType,
	}

	if err := config.DB.Create(&imageRecord).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to save image to database"})
		return
	}

	// Return new /images/ URL
	fileURL := fmt.Sprintf("/images/%s", newFileName)
	c.JSON(http.StatusOK, gin.H{
		"message": "File uploaded successfully to database",
		"url":     fileURL,
	})
}
