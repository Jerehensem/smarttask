-- Hanya untuk tabel tasks lama dari modul, jika kedua kolom belum ada.
ALTER TABLE tasks ADD COLUMN priority ENUM('Low','Medium','High') NOT NULL DEFAULT 'Medium', ADD COLUMN deadline DATE NULL;
