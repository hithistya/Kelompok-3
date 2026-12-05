-- Query Setelah Optimasi

-- 1. Query setelah perbaikan
SELECT
    id_laporan,
    id_pengguna,
    waktu_lapor,
    status
FROM laporan
WHERE id_pengguna = 12;

-- 2. Optimasi dengan indeks
CREATE INDEX idx_laporan_pengguna
ON laporan(id_pengguna);

-- a. Mengecek Rencana Eksekusi (EXPLAIN) Filter ID
EXPLAIN
SELECT
    id_laporan,
    id_pengguna,
    waktu_lapor
FROM laporan
WHERE id_pengguna = 12;

-- 3. Optimasi Query Join (Tabel Laporan & Pengguna)
SELECT
    l.id_laporan,
    p.nama,
    l.waktu_lapor
FROM laporan l
JOIN pengguna p
    ON l.id_pengguna = p.id_pengguna
WHERE l.status = 'Selesai';

-- 4. Optimasi query agregasi
-- a. Membuat composite index
CREATE INDEX idx_laporan_status_pengguna 
ON laporan(status, id_pengguna);

SELECT
    id_pengguna,
    COUNT(*) AS total_laporan
FROM laporan
WHERE status = 'Selesai'
GROUP BY id_pengguna;

-- 5. Analisis Query Cost dengan EXPLAIN
EXPLAIN
SELECT
    id_pengguna,
    COUNT(*) AS total_laporan
FROM laporan
WHERE status = 'Selesai'
GROUP BY id_pengguna;
