package repositories

import (
	"tasca/models" // Pastikan nama modul Anda "tasca"
	"gorm.io/gorm"
)

type NoteRepository struct {
	db *gorm.DB
}

func NewNoteRepository(db *gorm.DB) *NoteRepository {
	return &NoteRepository{db: db}
}

// Dapatkan semua notes untuk satu user
func (r *NoteRepository) GetAllForUser(userID uint) ([]models.Note, error) {
	var notes []models.Note
	// Hapus Preload("Attachments")
	err := r.db.Where("user_id = ?", userID).Order("updated_at DESC").Find(&notes).Error
	return notes, err
}

// Buat note baru
func (r *NoteRepository) Create(note *models.Note) (*models.Note, error) {
	err := r.db.Create(note).Error
	return note, err
}

// FindByID menemukan satu note berdasarkan ID
func (r *NoteRepository) FindByID(id uint) (*models.Note, error) {
	var note models.Note
	// Hapus Preload("Attachments")
	err := r.db.Where("id = ?", id).First(&note).Error
	return &note, err
}

// Update sebuah note
func (r *NoteRepository) Update(note *models.Note) (*models.Note, error) {
	err := r.db.Save(note).Error
	return note, err
}

// Delete sebuah note
func (r *NoteRepository) Delete(note *models.Note) error {
	return r.db.Delete(note).Error
}