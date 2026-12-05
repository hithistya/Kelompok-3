# Performance & Trade-Off Analysis
**Proyek:** Pelaporan Kerusakan Jalan Berbasis AI  
**Kelompok:** Kelompok Zorin  
**DBMS:** MySQL/MariaDB (Utama) & Redis (Tambahan)  

---

## 1. Perbandingan Performa Query (`laporan`)

**Kebutuhan Query:** Menampilkan data satu laporan kerusakan jalan berdasarkan `id_laporan` (contoh: `id_laporan = 12`) untuk halaman detail laporan.

### Strategi Optimasi yang Diterapkan
1. **Seleksi Kolom Spesifik (*Column Pruning*):** Mengganti `SELECT *` (10 kolom) menjadi hanya kolom yang dibutuhkan (`id_laporan`, `id_pengguna`, `waktu_lapor`, dan `status`) agar tidak membaca kolom teks panjang seperti `alamat` dan `keterangan`.
2. **Pemanfaatan Indeks `PRIMARY KEY`:** Memastikan pencarian langsung mengarah ke baris spesifik tanpa pemindaian seluruh tabel (*Full Table Scan*). *(Sebagai pembanding kondisi sebelum optimasi, digunakan `IGNORE INDEX (PRIMARY)`).*

### Hasil Evaluasi `EXPLAIN` & Waktu Eksekusi Aktual (Before vs After)

| Indikator | Sebelum Optimasi | Setelah Optimasi |
| :--- | :--- | :--- |
| **Query** | `SELECT * FROM laporan IGNORE INDEX (PRIMARY) WHERE id_laporan = 12;` | `SELECT id_laporan, id_pengguna, waktu_lapor FROM laporan WHERE id_laporan = 12;` |
| **Access Type (`type`)** | `ALL` (scan seluruh tabel) | `const` |
| **Indeks Digunakan (`key`)** | Tidak ada (`key = NULL`) | `PRIMARY` |
| **Estimasi Baris (`rows`)** | ± 812 baris | 1 baris |
| **Extra** | `Using where` | `-` (Tidak ada overhead tambahan) |
| **Waktu Eksekusi Aktual** | **0.0026 detik** | **0.0006 detik** *(± 4,3x lebih cepat)* |

### Analisis Hasil
* **Peningkatan Efisiensi:** Estimasi baris yang diperiksa turun drastis dari **812 baris menjadi 1 baris**, dan `access type` membaik dari `ALL` menjadi `const` karena indeks `PRIMARY KEY` langsung menunjuk ke lokasi data.
* **Bukti Waktu Aktual:** Pengujian langsung di phpMyAdmin menunjukkan penurunan waktu eksekusi dari **0.0026 detik menjadi 0.0006 detik**.
* **Catatan Teknis:** Angka `rows` pada `EXPLAIN` bersifat estimasi statistik, sehingga kecepatan aktual di lingkungan produksi tetap dipengaruhi oleh ukuran data, *buffer/cache*, dan beban server.

---

## 2. Konsistensi & Performa Transaksi (ACID)

Pengujian dilakukan pada tabel simulasi `laporan_test` dan `riwayat_status_test` dengan verifikasi data sebelum dan sesudah transaksi:

1. **Transaksi Berhasil (`UPDATE` + `INSERT` + `COMMIT`):** Status `id_laporan = 2` diubah menjadi `'Diproses'` dan log riwayat dicatat oleh petugas (`id_pengguna = 4`). Setelah `COMMIT`, kedua perubahan tersimpan permanen.
2. **Transaksi Dibatalkan (`UPDATE` + `INSERT` + `ROLLBACK`):** Perubahan status `id_laporan = 5` menjadi `'Selesai'` beserta log riwayatnya dibatalkan melalui `ROLLBACK`, sehingga status kembali ke `'Menunggu'` dan log riwayat tetap `0`.
3. **Batch Operasi (`IN (6, 9)` + `COMMIT`):** Pembaruan status pada beberapa laporan (`id_laporan = 6` dan `9`) beserta pencatatan dua baris riwayat dieksekusi dalam satu transaksi atomik.

---

## 3. Analisis Trade-Off (Keuntungan vs Konsekuensi)

### A. Penggunaan Indeks (`PRIMARY KEY` & Indeks Tambahan)
* **Keuntungan (Read Performance):** Kueri pencarian detail laporan (`WHERE id_laporan = ...`) berjalan jauh lebih cepat (`type: const`, 1 baris) tanpa membebani I/O disk.
* **Trade-Off / Konsekuensi:**
  * **Konsumsi Ruang Penyimpanan:** Struktur indeks memakan ruang penyimpanan tambahan di disk.
  * **Beban Operasi Tulis (`Write Overhead`):** Setiap operasi `INSERT`, `UPDATE`, atau `DELETE` membutuhkan waktu ekstra karena database harus memperbarui data tabel sekaligus memperbarui struktur indeksnya, sehingga tidak selalu menguntungkan untuk semua jenis kueri.

### B. Arsitektur Hybrid: MySQL/MariaDB + Redis
* **Keuntungan:**
  * **MySQL/MariaDB** menjamin integritas relasional (*Foreign Key*), transaksi ACID, serta kueri `JOIN` dan agregasi untuk data inti yang bersifat permanen (`pengguna`, `role`, `laporan`, `hasil_deteksi`, `riwayat_status`).
  * **Redis** mempercepat beban baca berulang (*cache* daftar laporan terbaru dan jumlah laporan per status), menyimpan *session* login, serta antrean sementara analisis AI berbasis memori dengan dukungan *TTL* (*Time-To-Live*).
* **Trade-Off / Konsekuensi:**
  * **Keterbatasan Query di Redis:** Redis tidak mendukung relasi antar tabel maupun `JOIN`, dan pencarian hanya terbatas berdasarkan *key*.
  * **Kapasitas & Volatilitas RAM:** Penyimpanan Redis dibatasi oleh kapasitas RAM server dan data berisiko hilang jika tidak menggunakan *persistence* (sehingga data inti wajib tetap berada di MySQL agar dapat dibangun ulang kapan saja).
  * **Ketiadaan `ROLLBACK` SQL di Redis:** Transaksi Redis (`MULTI`/`EXEC`) tidak menyediakan fitur pembatalan (`ROLLBACK`) seperti transaksi relasional pada MySQL/MariaDB.
