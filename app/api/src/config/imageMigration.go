package config

import (
	"encoding/base64"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"tokokurameh-api/src/models"
	"tokokurameh-api/src/utils"

	"gorm.io/gorm"
)

// migrateLegacyImages exports database-stored images before removing the old data column.
func migrateLegacyImages(db *gorm.DB) error {
	if !db.Migrator().HasColumn(&models.Image{}, "Data") {
		return nil
	}
	if err := os.MkdirAll(utils.ImageUploadDir, 0755); err != nil {
		return fmt.Errorf("prepare image storage: %w", err)
	}

	type legacyImage struct {
		ID       uint
		FileName string
		Data     string
	}
	var lastID uint
	for {
		var images []legacyImage
		if err := db.Table("images").Select("id, file_name, data").Where("id > ?", lastID).Order("id").Limit(10).Scan(&images).Error; err != nil {
			return fmt.Errorf("read legacy images: %w", err)
		}
		if len(images) == 0 {
			break
		}
		for _, image := range images {
			lastID = image.ID
			if image.FileName == "" || filepath.Base(image.FileName) != image.FileName || strings.ContainsAny(image.FileName, `/\\`) {
				return fmt.Errorf("invalid legacy image filename for image %d", image.ID)
			}
			contents, err := base64.StdEncoding.DecodeString(image.Data)
			if err != nil {
				return fmt.Errorf("decode legacy image %d: %w", image.ID, err)
			}
			path := filepath.Join(utils.ImageUploadDir, image.FileName)
			if err := os.WriteFile(path, contents, 0644); err != nil {
				return fmt.Errorf("write legacy image %d: %w", image.ID, err)
			}
		}
	}

	if err := db.Exec("ALTER TABLE images DROP COLUMN data").Error; err != nil {
		return fmt.Errorf("drop legacy image data column: %w", err)
	}
	return nil
}
