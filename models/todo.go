package models

import "time"

type Todo struct {
	ID         uint      `gorm:"primaryKey" json:"id"`
	Title      string    `gorm:"not null" json:"title"`
	UserID     uint      `json:"user_id"`
	User       User      `gorm:"foreignKey:UserID" json:"user"`
	Tasks      []Task    `gorm:"foreignKey:TodoID;constraint:OnDelete:CASCADE" json:"tasks"`
	Priority   int       `gorm:"-" json:"priority"` // 0=rendah, 1=sedang, 2=tinggi,3=paling tinggi. Di-set 'gorm:"-"'
	IsComplete bool      `gorm:"default:false" json:"is_complete"`
	Progress   int       `gorm:"-" json:"progress"`
	CreatedAt  time.Time `json:"created_at"`
	UpdatedAt  time.Time `json:"updated_at"`
}

func (t *Todo) CalculateProgress() {
	totalTasks := len(t.Tasks)
	if totalTasks == 0 {
		t.Progress = -1
		t.IsComplete = false
		return
	}

	completedTasks := 0
	for _, task := range t.Tasks {
		if task.IsComplete {
			completedTasks++
		}
	}

	t.Progress = (completedTasks * 100) / totalTasks
	t.IsComplete = completedTasks == totalTasks
}

// --- FUNGSI BARU UNTUK MENGHITUNG PRIORITAS TODO ---
// (Ini akan digunakan di controller GetTodos)
func (t *Todo) CalculatePriority() {
	maxPriority := 0
	// Cari prioritas task tertinggi (yang belum selesai) di dalam todo ini
	for _, task := range t.Tasks {
		if !task.IsComplete && task.Priority > maxPriority {
			maxPriority = task.Priority
		}
	}
	
	// Map prioritas task (0-3) ke prioritas Todo (0-2) untuk pewarnaan
	if maxPriority == 3 { // Paling Tinggi (Merah)
		t.Priority = 2 // Merah
	} else if maxPriority == 2 { // Tinggi (Oranye)
		t.Priority = 1 // Kuning
	} else if maxPriority == 1 { // Sedang (Hijau)
		t.Priority = 0 // Hijau
	} else {
		// Jika tidak ada task, atau semua task priority 0, atau semua sudah selesai
		t.Priority = 0 // Hijau
	}
}
// --- AKHIR FUNGSI BARU ---