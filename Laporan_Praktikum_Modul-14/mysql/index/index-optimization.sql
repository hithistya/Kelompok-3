-- ==========================================================
-- FILE: index_optimized.sql
-- DATABASE: db_laporan_kerusakan_jalan
-- DESKRIPSI: Pembuatan Index & Query Setelah Optimasi
-- ==========================================================

USE db_laporan_kerusakan_jalan;

-- 1. Pembuatan Single-Column Index untuk mempercepat filter pengguna
CREATE INDEX idx_laporan_pengguna
ON laporan(id_pengguna);

-- 2. Pembuatan Composite Index untuk mempercepat filter status & pengelompokan (GROUP BY)
CREATE INDEX idx_laporan_status_pengguna
ON laporan(status, id_pengguna);

-- 3. Query Setelah Perbaikan (Column Pruning: menghindari SELECT *)
SELECT
    id_laporan,
    id_pengguna,
    waktu_lapor,
    status
FROM laporan
WHERE id_pengguna = 12;

-- 4. Cek Execution Plan (EXPLAIN) Filter ID setelah optimasi index
EXPLAIN
SELECT
    id_laporan,
    id_pengguna,
    waktu_lapor
FROM laporan
WHERE id_pengguna = 12;

-- 5. Optimasi Query JOIN (Menggabungkan tabel laporan & pengguna)
SELECT
    l.id_laporan,
    p.nama,
    l.waktu_lapor
FROM laporan l
JOIN pengguna p
    ON l.id_pengguna = p.id_pengguna
WHERE l.status = 'Selesai';

-- 6. Optimasi Query Agregasi 
SELECT
    id_pengguna,
    COUNT(*) AS total_laporan
FROM laporan
WHERE status = 'Selesai'
GROUP BY id_pengguna;

-- 7. Analisis Query Cost dengan EXPLAIN pada Query Agregasi
EXPLAIN
SELECT
    id_pengguna,
    COUNT(*) AS total_laporan
FROM laporan
WHERE status = 'Selesai'
GROUP BY id_pengguna;
