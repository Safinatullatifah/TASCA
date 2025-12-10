package models

import "time"

// NoteAttachment merepresentasikan gambar yang dilampirkan ke Note
type NoteAttachment struct {
    ID        uint      `gorm:"primaryKey;autoIncrement" json:"id"`
    NoteID    uint      `gorm:"not null" json:"note_id"`
    ImageURL  string    `gorm:"not null" json:"image_url"` // Path/URL ke S3 atau storage
    CreatedAt time.Time `json:"created_at"`
    Note      Note      `gorm:"foreignKey:NoteID" json:"-"` // Relasi
}