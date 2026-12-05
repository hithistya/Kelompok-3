START TRANSACTION;

-- 1. Ubah status pada tabel laporan
UPDATE laporan 
SET status = 'Diproses' 
WHERE id_laporan = 2;

-- 2. Catat log perubahan ke tabel riwayat_status
INSERT INTO riwayat_status (id_laporan, id_pengguna, status_baru, catatan) 
VALUES (2, 4, 'Diproses', 'Laporan diverifikasi petugas');

-- 3. Pengecekan hasil perubahan sementara sebelum COMMIT
SELECT id_laporan, id_pengguna, status, waktu_lapor 
FROM laporan 
WHERE id_laporan = 2;

SELECT id_riwayat, id_laporan, id_pengguna, status_baru, catatan, waktu_perubahan 
FROM riwayat_status 
WHERE id_laporan = 2;

-- 4. Simpan permanen jika hasil pengecekan sudah sesuai (atau jalankan ROLLBACK; jika salah)
COMMIT;

START TRANSACTION;

-- 5. Ubah status pada tabel laporan menjadi Selesai
UPDATE laporan 
SET status = 'Selesai' 
WHERE id_laporan = 5;

-- 6. Catat log perubahan ke tabel riwayat_status
INSERT INTO riwayat_status (id_laporan, id_pengguna, status_baru, catatan) 
VALUES (5, 4, 'Selesai', 'Perbaikan selesai');

-- 7. Pengecekan hasil perubahan sementara sebelum ROLLBACK
SELECT id_laporan, id_pengguna, status, waktu_lapor 
FROM laporan 
WHERE id_laporan = 5;

SELECT id_riwayat, id_laporan, id_pengguna, status_baru, catatan, waktu_perubahan 
FROM riwayat_status 
WHERE id_laporan = 5;

-- 8. Batalkan seluruh perubahan dalam transaksi ini
ROLLBACK;

-- 9. Pengecekan setelah ROLLBACK (memastikan status kembali ke 'Menunggu' dan log baru batal tersimpan)
SELECT id_laporan, id_pengguna, status, waktu_lapor 
FROM laporan 
WHERE id_laporan = 5;

SELECT id_riwayat, id_laporan, id_pengguna, status_baru, catatan, waktu_perubahan 
FROM riwayat_status 
WHERE id_laporan = 5;

START TRANSACTION;

-- 10. Ubah status beberapa laporan sekaligus menjadi Diproses
UPDATE laporan 
SET status = 'Diproses' 
WHERE id_laporan IN (6, 9);

-- 11. Catat log perubahan untuk kedua laporan ke tabel riwayat_status
INSERT INTO riwayat_status (id_laporan, id_pengguna, status_baru, catatan) 
VALUES 
    (6, 4, 'Diproses', 'Laporan diverifikasi petugas'),
    (9, 4, 'Diproses', 'Laporan diverifikasi petugas');

-- 12. Pengecekan hasil perubahan sementara sebelum COMMIT
SELECT id_laporan, id_pengguna, status, waktu_lapor 
FROM laporan 
WHERE id_laporan IN (6, 9);

SELECT id_riwayat, id_laporan, id_pengguna, status_baru, catatan, waktu_perubahan 
FROM riwayat_status 
WHERE id_laporan IN (6, 9);

-- 13. Simpan permanen seluruh perubahan dalam transaksi ini
COMMIT;