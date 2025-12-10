package services

import (
	"errors"
	"tasca/models"
	"tasca/repositories"
	"time" // <-- Import time

	"gorm.io/gorm"
)

// --- FUNGSI BARU UNTUK MENGHITUNG PRIORITAS ---
func calculatePriority(deadline time.Time) int {
	// Cek jika deadline tidak diisi (waktu 'zero')
	if deadline.IsZero() {
		return 0 // 0 = Biru/Rendah (di kalender)
	}

	// Hitung sisa hari
	daysRemaining := deadline.Sub(time.Now()).Hours() / 24

	if daysRemaining <= 2 {
		return 3 // 3 = Merah (Paling Tinggi) - Deadline hari ini / besok
	}
	if daysRemaining <= 7 {
		return 2 // 2 = Oranye (Tinggi) - Deadline dalam seminggu
	}
	// Jika lebih dari 7 hari
	return 1 // 1 = Hijau (Sedang)
}
// --- AKHIR FUNGSI BARU ---

func GetTasksByTodoID(db *gorm.DB, todoID uint) ([]models.Task, error) {
	tasks, err := repositories.GetTasksByTodoID(db, todoID)
	if err != nil {
		return nil, err
	}
	return tasks, nil
}

func GetIncompleteTasks(db *gorm.DB, userID uint) ([]map[string]interface{}, error) {
	return repositories.GetIncompleteTasks(db, userID)
}

func GetCompleteTasks(db *gorm.DB, userID uint) ([]map[string]interface{}, error) {
	return repositories.GetCompleteTasks(db, userID)
}

func GetTaskByID(db *gorm.DB, id uint) (*models.Task, error) {
	return repositories.GetTaskByID(db, id)
}

func GetTasksByDate(db *gorm.DB, dateStr string, userID uint) ([]models.Task, error) {
	date, err := time.Parse("2006-01-02", dateStr)
	if err != nil {
		return nil, errors.New("format tanggal tidak valid, gunakan YYYY-MM-DD")
	}
	
	tasks, err := repositories.GetTasksByDate(db, date, userID)
	if err != nil {
		return nil, err
	}
	
	return tasks, nil
}

func CreateTask(db *gorm.DB, task *models.Task) error {
	if task.Title == "" {
		return errors.New("judul tidak boleh kosong")
	}

	// --- PERUBAHAN DI SINI ---
	// Prioritas dihitung otomatis, bukan dari input user
	task.Priority = calculatePriority(task.Deadline)
	// -------------------------

	return repositories.CreateTask(db, task)
}

func UpdateTask(db *gorm.DB, taskID uint, updateData map[string]interface{}) error {
	
	// --- PERUBAHAN DI SINI ---
	// Cek jika deadline diubah, hitung ulang prioritas
	if deadline, ok := updateData["deadline"]; ok {
		if deadlineStr, ok := deadline.(string); ok {
			parsedTime, err := time.Parse(time.RFC3339, deadlineStr)
			if err == nil {
				// Hitung ulang prioritas dan tambahkan ke updateData
				updateData["priority"] = calculatePriority(parsedTime)
			}
		}
	}
	// -------------------------

	return repositories.UpdateTask(db, taskID, updateData)
}

func TaskConplete(db *gorm.DB, taskID uint, isComplete bool) error {
	var task models.Task
	if err := db.First(&task, taskID).Error; err != nil {
		return err
	}

	if task.IsComplete == isComplete {
		return nil
	}

	if err := repositories.TaskComplete(db, taskID, isComplete); err != nil {
		return err
	}

	todo, err := repositories.GetTodoWithTasks(db, task.TodoID)
	if err != nil {
		return err
	}
	todo.CalculateProgress()

	updateTodoData := map[string]interface{}{
		"is_complete": todo.IsComplete,
	}

	return repositories.UpdateTodo(db, todo.ID, updateTodoData)
}

func SearchTasks(db *gorm.DB, query string, userID uint) ([]map[string]interface{}, error) {
    if query == "" {
        return nil, nil
    }
    return repositories.SearchTasks(db, query, userID)
}

func DeleteTask(db *gorm.DB, id uint) error {
	return repositories.DeleteTask(db, id)
}