package repositories

import (
	// TODO: Ganti "tasca" dengan nama modul Anda (dari go.mod)
	"tasca/models"

	"gorm.io/gorm"
)

// UserRepository mendefinisikan operasi database untuk User
type UserRepository struct {
	db *gorm.DB
}

// NewUserRepository adalah constructor untuk UserRepository
func NewUserRepository(db *gorm.DB) *UserRepository {
	return &UserRepository{db: db}
}

// FindByEmail menemukan pengguna berdasarkan email
func (r *UserRepository) FindByEmail(email string) (*models.User, error) {
	var user models.User
	if err := r.db.Where("email = ?", email).First(&user).Error; err != nil {
		return nil, err
	}
	return &user, nil
}

// CreateUser membuat pengguna baru di database
// (Nama fungsi ini saya tebak 'CreateUser', sesuaikan jika beda)
func (r *UserRepository) CreateUser(user *models.User) (*models.User, error) {
	if err := r.db.Create(user).Error; err != nil {
		return nil, err
	}
	return user, nil
}