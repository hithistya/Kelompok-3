# Laporan Praktikum Modul 14
## Optimasi Basis Data – Sistem Pelaporan Kerusakan Jalan Berbasis AI

**Kelompok:** Kelompok Zorin  
**DBMS utama:** MySQL/MariaDB  
**Teknologi tambahan yang dibahas:** Redis

## 1. Deskripsi Proyek

Repositori ini berisi dokumentasi dan berkas SQL untuk praktikum optimasi basis data pada sistem Pelaporan Kerusakan Jalan Berbasis AI. Praktikum berfokus pada perbandingan query sebelum dan sesudah optimasi, penggunaan indeks, pemeriksaan rencana eksekusi menggunakan `EXPLAIN`, serta pengujian transaksi database.

Tujuan utamanya adalah memahami cara meningkatkan efisiensi query sekaligus menjaga konsistensi data ketika beberapa operasi database dijalankan sebagai satu transaksi.

## 2. Struktur Folder

```text
Laporan_Praktikum_Modul-14/
├── README.md
├── analysis/
│   └── performance-and-tradeoff.md
├── evidence/
│   ├── explain-before/
│   │   ├── 01-show-index-awal.png
│   │   ├── 02-explain-analyze-filter-sebelum.png
│   │   ├── 03-explain-analyze-agregasi-sebelum.png
│   │   ├── 04-explain-filter-sebelum.png
│   │   └── 05-explain-agregasi-sebelum.png
│   ├── explain-after/
│   │   ├── 01-create-index-berhasil.png
│   │   ├── 02-explain-analyze-filter-sesudah.png
│   │   ├── 03-explain-analyze-agregasi-sesudah.png
│   │   ├── 04-explain-filter-sesudah.png
│   │   └── 05-explain-agregasi-sesudah.png
│   └── transaction/
│       ├── 00-rollback-jumlah-riwayat-awal.png
│       ├── 01a-commit-sebelum-commit.png
│       ├── 01b-commit-sebelum-commit.png
│       ├── 01c-commit-sebelum-commit.png
│       ├── 02-commit-setelah-commit.png
│       ├── 03a-rollback-sebelum-rollback.png
│       ├── 03b-rollback-sebelum-rollback.png
│       ├── 04a-rollback-setelah-rollback.png
│       ├── 04b-rollback-setelah-rollback.png
│       ├── 05a-multi-sebelum-commit.png
│       ├── 05b-multi-sebelum-commit.png
│       ├── 05c-multi-sebelum-commit.png
│       └── 06-multi-setelah-commit.png
└── mysql/
    ├── index/
    │   └── index-optimization.sql
    ├── query/
    │   ├── query-before.sql
    │   └── query-after.sql
    └── transaction/
        └── transaction-test.sql
```

### Fungsi folder dan file

| Folder/File | Keterangan |
|---|---|
| `analysis/` | Menyimpan analisis hasil praktikum dan pertimbangan optimasi. |
| `performance-and-tradeoff.md` | Membahas hasil perbandingan performa query, transaksi, serta keuntungan dan konsekuensi penggunaan indeks dan Redis. |
| `evidence/` | Menyimpan tangkapan layar sebagai bukti pelaksanaan praktikum. |
| `explain-before/` | Bukti kondisi query dan execution plan sebelum optimasi. |
| `explain-after/` | Bukti pembuatan indeks dan execution plan setelah optimasi. |
| `transaction/` | Bukti pengujian COMMIT, ROLLBACK, dan transaksi beberapa data sekaligus. |
| `mysql/` | Menyimpan seluruh skrip SQL praktikum. |
| `mysql/index/index-optimization.sql` | Pembuatan indeks dan contoh query yang telah dioptimasi. |
| `mysql/query/query-before.sql` | Query sebelum optimasi sebagai bahan pembanding. |
| `mysql/query/query-after.sql` | Query setelah optimasi, termasuk penggunaan indeks, JOIN, dan agregasi. |
| `mysql/transaction/transaction-test.sql` | Pengujian transaksi menggunakan START TRANSACTION, COMMIT, dan ROLLBACK. |

## 3. Persiapan dan Cara Menjalankan

### Persyaratan

- MySQL atau MariaDB sudah terpasang dan dapat dijalankan.
- Database proyek `db_laporan_kerusakan_jalan` sudah tersedia.
- Tabel dan data yang diperlukan sudah dibuat atau diimpor ke database.
- Gunakan phpMyAdmin, MySQL Workbench, atau MySQL/MariaDB Command Line untuk menjalankan SQL.

> **Catatan:** Berkas pada repositori ini berisi query praktikum, bukan keseluruhan skrip pembuatan database dan pengisian data. Pastikan database, tabel, serta data sumber sudah tersedia sebelum menjalankan query. Skrip transaksi menggunakan tabel `laporan` dan `riwayat_status`; skrip indeks juga menggunakan tabel `pengguna`.

### Langkah 1 – Buka database

1. Jalankan layanan MySQL/MariaDB.
2. Buka phpMyAdmin atau aplikasi pengelola database lain.
3. Pilih database `db_laporan_kerusakan_jalan`.
4. Pastikan tabel `laporan`, `pengguna`, dan `riwayat_status` tersedia.

### Langkah 2 – Jalankan query sebelum optimasi

Buka file:

`mysql/query/query-before.sql`

Jalankan query secara berurutan untuk melihat contoh pengambilan seluruh kolom (`SELECT *`), pemeriksaan execution plan (`EXPLAIN`), JOIN, dan agregasi sebelum penambahan indeks.

Simpan hasil pengujian sebagai bukti pada folder `evidence/explain-before/`.

### Langkah 3 – Jalankan optimasi indeks

Buka file:

`mysql/index/index-optimization.sql`

Pastikan database yang digunakan benar, kemudian jalankan perintah pembuatan indeks dan query pengujian. File ini membuat:

- `idx_laporan_pengguna` pada kolom `id_pengguna`.
- `idx_laporan_status_pengguna` pada kolom `status` dan `id_pengguna`.

Jika indeks dengan nama yang sama sudah ada, periksa indeks terlebih dahulu agar tidak menjalankan pembuatan indeks duplikat.

### Langkah 4 – Jalankan query setelah optimasi

Buka file:

`mysql/query/query-after.sql`

Jalankan query untuk membandingkan hasil pengambilan kolom tertentu, penggunaan indeks, JOIN, serta agregasi. Perhatikan hasil `EXPLAIN` untuk melihat perubahan rencana eksekusi.

Simpan hasil pengujian sebagai bukti pada folder `evidence/explain-after/`.

### Langkah 5 – Jalankan pengujian transaksi

Buka file:

`mysql/transaction/transaction-test.sql`

Jalankan bagian transaksi secara berurutan. Perhatikan hasil `SELECT` sebelum dan sesudah `COMMIT` atau `ROLLBACK`.

**Penting:** Skrip transaksi melakukan perubahan data pada tabel `laporan` dan menambahkan catatan ke `riwayat_status`. Jalankan pada database praktikum atau salinan data pengujian, bukan database produksi. Pastikan ID data yang digunakan tersedia dan sesuai dengan kondisi awal yang diharapkan.

Simpan hasil pengujian pada folder `evidence/transaction/`.

### Langkah 6 – Baca analisis hasil

Buka file:

`analysis/performance-and-tradeoff.md`

File tersebut menjelaskan hasil evaluasi performa, konsistensi transaksi, serta keuntungan dan konsekuensi penggunaan indeks dan arsitektur MySQL/MariaDB bersama Redis.

## 4. Materi Praktikum

### A. Query Optimization

Optimasi query adalah upaya membuat perintah SQL berjalan lebih efisien. Salah satu pendekatan dalam praktikum ini adalah memilih kolom yang benar-benar diperlukan daripada selalu menggunakan `SELECT *`.

Contoh:

```sql
-- Sebelum optimasi
SELECT *
FROM laporan
WHERE id_pengguna = 12;

-- Setelah optimasi: hanya mengambil kolom yang diperlukan
SELECT id_laporan, id_pengguna, waktu_lapor, status
FROM laporan
WHERE id_pengguna = 12;
```

Pemilihan kolom yang lebih spesifik dapat mengurangi jumlah data yang perlu dibaca dan dikirimkan.

### B. Indexing

Indeks merupakan struktur data yang membantu database menemukan baris dengan lebih efisien berdasarkan kolom tertentu.

Contoh indeks tunggal:

```sql
CREATE INDEX idx_laporan_pengguna
ON laporan(id_pengguna);
```

Contoh composite index:

```sql
CREATE INDEX idx_laporan_status_pengguna
ON laporan(status, id_pengguna);
```

Indeks dapat mempercepat pencarian atau penyaringan yang sesuai, tetapi membutuhkan ruang penyimpanan dan menambah pekerjaan database saat data ditulis atau diubah.

### C. EXPLAIN dan EXPLAIN ANALYZE

`EXPLAIN` digunakan untuk melihat rencana eksekusi query, misalnya jenis akses, indeks yang dipilih, dan estimasi jumlah baris yang diperiksa.

Contoh:

```sql
EXPLAIN
SELECT id_laporan, id_pengguna, waktu_lapor
FROM laporan
WHERE id_pengguna = 12;
```

`EXPLAIN ANALYZE` pada DBMS yang mendukungnya dapat digunakan untuk memperoleh informasi eksekusi aktual. Dukungan dan formatnya dapat berbeda antara versi MySQL dan MariaDB.

### D. JOIN

JOIN digunakan untuk menggabungkan data dari beberapa tabel berdasarkan kolom yang saling berhubungan.

Contoh dari praktikum:

```sql
SELECT l.id_laporan, p.nama, l.waktu_lapor
FROM laporan l
JOIN pengguna p
    ON l.id_pengguna = p.id_pengguna
WHERE l.status = 'Selesai';
```

Query tersebut menghubungkan data laporan dengan nama pengguna yang membuat laporan.

### E. Aggregation

Agregasi digunakan untuk menghasilkan ringkasan data, misalnya menghitung jumlah laporan setiap pengguna.

Contoh:

```sql
SELECT id_pengguna, COUNT(*) AS total_laporan
FROM laporan
WHERE status = 'Selesai'
GROUP BY id_pengguna;
```

Pada praktikum ini, query agregasi juga dianalisis menggunakan `EXPLAIN` dan composite index.

### F. Transaction: COMMIT dan ROLLBACK

Transaksi mengelompokkan beberapa operasi database agar perubahan dapat dikelola sebagai satu kesatuan.

- `START TRANSACTION`: memulai transaksi.
- `COMMIT`: menyimpan perubahan transaksi secara permanen.
- `ROLLBACK`: membatalkan perubahan yang belum di-commit.

Contoh:

```sql
START TRANSACTION;

UPDATE laporan
SET status = 'Diproses'
WHERE id_laporan = 2;

COMMIT;
```

Untuk membatalkan perubahan, gunakan `ROLLBACK` sebagai pengganti `COMMIT` pada transaksi yang sedang berlangsung.

### G. Konsep ACID

ACID merupakan empat prinsip penting dalam transaksi database:

1. **Atomicity:** seluruh operasi transaksi berhasil sebagai satu kesatuan atau dibatalkan.
2. **Consistency:** transaksi menjaga data tetap memenuhi aturan dan integritas database.
3. **Isolation:** transaksi yang berjalan bersamaan tidak boleh menghasilkan keadaan yang tidak konsisten.
4. **Durability:** perubahan yang sudah di-commit tetap tersimpan.

### H. MySQL/MariaDB dan Redis

Dalam rancangan arsitektur yang dibahas pada analisis, MySQL/MariaDB digunakan untuk penyimpanan data utama yang membutuhkan relasi dan transaksi. Redis dibahas sebagai penyimpanan berbasis memori untuk kebutuhan seperti cache, session, dan antrean sementara.

Redis tidak menggantikan fungsi relasional MySQL/MariaDB. Keduanya memiliki karakteristik dan kegunaan yang berbeda.

## 5. Ringkasan Alur Praktikum

1. Menyiapkan database dan memastikan tabel serta data tersedia.
2. Menjalankan query sebelum optimasi.
3. Mengamati hasil `EXPLAIN` dan menyimpan bukti.
4. Membuat indeks yang diperlukan.
5. Menjalankan query setelah optimasi.
6. Membandingkan hasil dan execution plan.
7. Menguji transaksi `COMMIT` dan `ROLLBACK`.
8. Mendokumentasikan hasil serta menganalisis trade-off.

## 6. Hasil yang Diharapkan

Setelah menyelesaikan praktikum, mahasiswa diharapkan mampu:

- Menjelaskan tujuan optimasi query.
- Memahami fungsi indeks tunggal dan composite index.
- Membaca informasi dasar dari `EXPLAIN`.
- Menggunakan JOIN dan agregasi untuk mengolah data.
- Mempraktikkan transaksi dengan `COMMIT` dan `ROLLBACK`.
- Menjelaskan prinsip ACID.
- Mengidentifikasi keuntungan dan konsekuensi penggunaan indeks serta arsitektur MySQL/MariaDB dan Redis.

## 7. Catatan

- Jalankan skrip pada database praktikum yang sudah disiapkan.
- Periksa nama database, tabel, kolom, dan ID data sebelum menjalankan query.
- Pembuatan indeks dengan nama yang sudah digunakan dapat menghasilkan error.
- Hasil waktu eksekusi dapat berbeda bergantung pada jumlah data, konfigurasi server, dan cache.
- Bukti tangkapan layar pada folder `evidence/` merupakan dokumentasi pengujian praktikum.
