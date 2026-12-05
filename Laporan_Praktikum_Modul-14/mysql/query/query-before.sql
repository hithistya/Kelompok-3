-- Query Sebelum Optimasi

-- 1. Mengambil semua kolom tanpa seleksi (SELECT *)
SELECT *
FROM laporan
WHERE id_pengguna = 12;

-- 2. Mengecek Rencana Eksekusi (EXPLAIN) sebelum optimasi
EXPLAIN
SELECT *
FROM laporan
WHERE id_pengguna = 12;

-- 3. Query Join dengan SELECT * (mengambil seluruh kolom dari kedua tabel)
SELECT *
FROM laporan l
JOIN pengguna p
    ON l.id_pengguna = p.id_pengguna
WHERE l.status = 'Selesai';

-- 4. Query agregasi tanpa composite index (status, id_pengguna)
SELECT
    id_pengguna,
    COUNT(*) AS total_laporan
FROM laporan
WHERE status = 'Selesai'
GROUP BY id_pengguna;

-- 5. Analisis Query Cost dengan EXPLAIN sebelum penambahan composite index
EXPLAIN
SELECT
    id_pengguna,
    COUNT(*) AS total_laporan
FROM laporan
WHERE status = 'Selesai'
GROUP BY id_pengguna;
