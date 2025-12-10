package controllers

import (
	"context"
	"net/http"
	"os"

	"github.com/gin-gonic/gin"
	"google.golang.org/api/idtoken"
	"gorm.io/gorm"

	"tasca/models"
	"tasca/repositories"
	"tasca/utils"
)

// Struct untuk menampung JSON yang dikirim dari Flutter
type GoogleLoginRequest struct {
	IDToken string `json:"idToken" binding:"required"`
}

// HandleGoogleLogin adalah controller utama untuk Google Sign-In
func HandleGoogleLogin(c *gin.Context) {
	var req GoogleLoginRequest

	// 1. Bind JSON dari Flutter ke struct
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Token tidak ditemukan"})
		return
	}

	// 2. Ambil CLIENT_ID dari .env
	//    (Ini adalah "Web application" Client ID)
	webClientID := os.Getenv("GOOGLE_WEB_CLIENT_ID")
	if webClientID == "" {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Konfigurasi server Google tidak ditemukan"})
		return
	}

	// 3. Validasi idToken menggunakan library Google
	payload, err := idtoken.Validate(context.Background(), req.IDToken, webClientID)
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Token Google tidak valid: " + err.Error()})
		return
	}

	// 4. Token valid! Dapatkan info pengguna dari payload
	email := payload.Claims["email"].(string)
	name := payload.Claims["name"].(string)

	// 5. Ambil koneksi DB dari context (disediakan oleh middleware Anda)
	dbCtx, exists := c.Get("db")
	if !exists {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Database connection not found"})
		return
	}
	db := dbCtx.(*gorm.DB)

	// 6. Logika Database: Cari atau Buat Pengguna
	// TODO: Pastikan nama repository dan metodenya sesuai dengan kode Anda
	userRepo := repositories.NewUserRepository(db)
	user, err := userRepo.FindByEmail(email)

	if err != nil {
		// Jika tidak ada (atau error lain), coba buat pengguna baru
		if err == gorm.ErrRecordNotFound {
			// Buat pengguna baru
			// TODO: Pastikan model User Anda punya kolom Name dan (opsional) IsGoogleUser
			newUser := models.User{
				Email:    email,
				Username: email,
				Name:     name,
				Password: "", // Set password kosong atau random, karena mereka login via Google
				// IsGoogleUser: true, // Anda bisa tambahkan kolom ini di model User
			}

			// TODO: Ganti 'CreateUser' dengan nama fungsi Anda yang benar
			user, err = userRepo.CreateUser(&newUser)
			if err != nil {
				c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal membuat pengguna baru: " + err.Error()})
				return
			}
		} else {
			// Error database lain
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Database error: " + err.Error()})
			return
		}
	}

	// 7. Buat Token JWT Anda sendiri
	// TODO: Ganti 'utils.GenerateJWT' dengan nama fungsi generator JWT Anda
	// TODO: Pastikan 'user.ID' adalah tipe data yang benar (misal uint)
	jwtToken, err := utils.GenerateJWT(*user)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Gagal membuat token login"})
		return
	}

	// 8. Kirim token JWT Anda kembali ke Flutter
	c.JSON(http.StatusOK, gin.H{
		"message": "Login Google berhasil",
		"token":   jwtToken,
	})
}
