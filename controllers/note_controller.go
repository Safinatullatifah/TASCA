package controllers

import (
	"fmt"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"tasca/models"
	"tasca/repositories"
	"tasca/utils" // Import S3 utils
	"time"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm" 
)

// Struct untuk input (DIGANTI: Content jadi string, Tambah ImageURL)
type NoteInput struct {
	Title    string  `json:"title"`
	Content  string  `json:"content"`   // Ini sekarang teks biasa
	ImageURL *string `json:"image_url"` // <-- BARIS BARU DITAMBAHKAN
}

// GetNotes - Mengambil semua catatan milik user
func GetNotes(c *gin.Context) {
	db := c.MustGet("db").(*gorm.DB)
	userID := c.MustGet("user_id").(uint)

	repo := repositories.NewNoteRepository(db)
	notes, err := repo.GetAllForUser(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal mengambil catatan"})
		return
	}
	c.JSON(http.StatusOK, notes)
}

// CreateNote - (DIPERBARUI: Menerima ImageURL dan Content teks biasa)
func CreateNote(c *gin.Context) {
	db := c.MustGet("db").(*gorm.DB)
	userID := c.MustGet("user_id").(uint)

	var input NoteInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Input tidak valid: " + err.Error()})
		return
	}

	note := models.Note{
		UserID:  userID,
		Title:   input.Title,
		Content: input.Content,   // Simpan teks biasa
		ImageURL: input.ImageURL, // Simpan URL gambar
	}

	repo := repositories.NewNoteRepository(db)
	createdNote, err := repo.Create(&note)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal membuat catatan di database"})
		return
	}
	c.JSON(http.StatusCreated, createdNote)
}


// UpdateNote - (DIPERBARUI: Menerima ImageURL dan Content teks biasa)
func UpdateNote(c *gin.Context) {
	db := c.MustGet("db").(*gorm.DB)
	userID := c.MustGet("user_id").(uint)

	noteID, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "ID catatan tidak valid"})
		return
	}

	repo := repositories.NewNoteRepository(db)
	note, err := repo.FindByID(uint(noteID))
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Catatan tidak ditemukan"})
		return
	}

	if note.UserID != userID {
		c.JSON(http.StatusForbidden, gin.H{"error": "Anda tidak memiliki izin untuk mengedit catatan ini"})
		return
	}

	var input NoteInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Input tidak valid: " + err.Error()})
		return
	}

	note.Title = input.Title
	note.Content = input.Content // Simpan teks biasa
	note.ImageURL = input.ImageURL // Simpan URL gambar

	updatedNote, err := repo.Update(note)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal memperbarui catatan"})
		return
	}

	c.JSON(http.StatusOK, updatedNote)
}

// DeleteNote
func DeleteNote(c *gin.Context) {
	db := c.MustGet("db").(*gorm.DB)
	userID := c.MustGet("user_id").(uint)

	noteID, err := strconv.ParseUint(c.Param("id"), 10, 32)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "ID catatan tidak valid"})
		return
	}

	repo := repositories.NewNoteRepository(db)
	note, err := repo.FindByID(uint(noteID))
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Catatan tidak ditemukan"})
		return
	}

	if note.UserID != userID {
		c.JSON(http.StatusForbidden, gin.H{"error": "Anda tidak memiliki izin untuk menghapus catatan ini"})
		return
	}
	
	// TODO: Hapus gambar dari S3/Lokal jika ada (note.ImageURL)
	// (Untuk sekarang kita lewati agar simpel)

	if err := repo.Delete(note); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal menghapus catatan"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "Catatan berhasil dihapus"})
}


// --- FUNGSI UPLOAD GAMBAR (Tidak berubah, ini sudah benar) ---
func UploadNoteImage(c *gin.Context) {
	userID := c.MustGet("user_id").(uint)

	file, err := c.FormFile("image") // Ambil 1 file dari field "image"
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "File gambar tidak ditemukan"})
		return
	}
	
	ext := filepath.Ext(file.Filename)
	filename := fmt.Sprintf("notes_images/%d_%d%s", userID, time.Now().UnixNano(), ext)
	
	var publicURL string

	if utils.IsS3Configured() {
		// --- JALUR S3 ---
		_, err := utils.UploadFileToS3(file, filename) 
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal upload ke S3"})
			return
		}
		publicURL = utils.GetS3ObjectURL(filename)
		if publicURL == "" {
			publicURL = filename 
		}

	} else {
		// --- JALUR LOKAL (FALLBACK) ---
		localDir := "./storage/upload/notes_images"
		if err := os.MkdirAll(localDir, 0755); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal membuat direktori lokal"})
			return
		}
		
		localPath := filepath.Join(localDir, filepath.Base(filename))
		if err := c.SaveUploadedFile(file, localPath); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal menyimpan file lokal"})
			return
		}
		publicURL = "/storage/upload/notes_images/" + filepath.Base(filename)
	}

	c.JSON(http.StatusOK, gin.H{
		"url": publicURL,
	})
}