package models

import "time"

type Note struct {
    ID        uint      `gorm:"primaryKey;autoIncrement" json:"id"`
    UserID    uint      `gorm:"not null" json:"user_id"`
    Title     string    `gorm:"not null" json:"title"`
    Content   string    `gorm:"type:text" json:"content"` // Ini akan jadi Teks Biasa (bukan JSON)
    ImageURL  *string   `gorm:"type:text" json:"image_url"` // <-- BARIS BARU DITAMBAHKAN
    CreatedAt time.Time `json:"created_at"`
    UpdatedAt time.Time `json:"updated_at"`
    User      User      `gorm:"foreignKey:UserID" json:"-"` 
}