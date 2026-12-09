<div align="center">

# 🛣️ Praktikum Basis Data – Migrasi Selektif MySQL ke Redis

### Sistem Informasi Pelaporan dan Deteksi Kerusakan Jalan Berbasis AI

[![MySQL](https://img.shields.io/badge/Source_DBMS-MySQL_8.0.30-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com/)
[![Redis](https://img.shields.io/badge/Target_DBMS-Redis_In--Memory-DC382D?style=for-the-badge&logo=redis&logoColor=white)](https://redis.io/)
[![Python](https://img.shields.io/badge/ETL_Pipeline-Python_3-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![Institusi](https://img.shields.io/badge/Politeknik_Negeri_Madiun-TRPL_1C-0A66C2?style=for-the-badge)](#)

**Kelompok ZORIN · Kelas 1C · Teknologi Rekayasa Perangkat Lunak (TRPL) · Politeknik Negeri Madiun**

</div>

---

## 👥 Anggota Kelompok

| No | Nama Mahasiswa | NPM | Peran / Kelas |
| :---: | :--- | :---: | :---: |
| 1 | **Izzata Wihanangku** | `264311072` | TRPL · Kelas 1C |
| 2 | **Mutya Yuwan Ramadhani** | `264311078` | TRPL · Kelas 1C |
| 3 | **Putri Nurhaliza** | `264311081` | TRPL · Kelas 1C |

---

## 📋 Daftar Isi

- [1. Ringkasan Proses Bisnis](#-1-ringkasan-proses-bisnis)
- [2. Rancangan Basis Data & Pemetaan Skema](#-2-rancangan-basis-data--pemetaan-skema)
- [3. Struktur Repositori](#-3-struktur-repositori)
- [4. Alur Pipeline Migrasi](#-4-alur-pipeline-migrasi)
- [5. Cara Menjalankan](#-5-cara-menjalankan)
- [6. Analisis Trade-Off Arsitektur](#-6-analisis-trade-off-arsitektur)

---

## 🔄 1. Ringkasan Proses Bisnis

Sistem ini memfasilitasi pelaporan infrastruktur jalan rusak oleh masyarakat secara *real-time* yang didukung oleh deteksi berbasis kecerdasan buatan (AI):

1. **📸 Pelaporan Warga:** Warga mengirimkan laporan kerusakan jalan dilengkapi foto dan titik koordinat lokasi (*latitude* & *longitude*).
2. **🤖 Klasifikasi AI:** Data tersimpan di MySQL, kemudian model AI mendeteksi serta mengklasifikasikan jenis kerusakan jalan (misalnya **lubang** atau **retakan**) beserta tingkat keparahan dan skor keyakinan.
3. **🛠️ Penanganan Petugas:** Petugas memantau antrean prioritas dan memperbarui siklus status laporan secara bertahap:
   > `Menunggu` ➔ `Diproses` ➔ `Selesai`
4. **📜 Audit Trail:** Setiap transisi status oleh petugas dicatat secara kronologis ke dalam tabel `riwayat_status`.

---

## 🗄️ 2. Rancangan Basis Data & Pemetaan Skema

### Spesifikasi DBMS
- **🛢️ DBMS Sumber (Source of Truth):** `MySQL 8.0.30` (Engine `InnoDB`), database `db_laporan_kerusakan_jalan` — tetap dipertahankan sebagai sumber kebenaran transaksi utama.
- **⚡ DBMS Tujuan (Read & Geo Cache):** `Redis` (*In-Memory Key-Value Store*) — dioptimalkan untuk pembacaan cepat tanpa `JOIN`, pengurutan prioritas, dan kueri geospasial.

### 📊 Tabel Sumber MySQL (5 Tabel)

> *Jumlah baris dihitung berdasarkan dump `mysql/db_laporan_kerusakan_jalan.sql` (ekspor 5 Desember 2026).*

| Tabel | Kunci (Keys) | Jumlah Baris | Keterangan |
| :--- | :--- | :---: | :--- |
| `role` | `PK` `id_role`, `UNIQUE` `nama_role` | **3** | Master hak akses pengguna |
| `pengguna` | `PK` `id_pengguna`, `FK` `id_role`, `UNIQUE` `email` | **69** | Data warga dan petugas |
| `laporan` | `PK` `id_laporan`, `FK` `id_pengguna` | **812** | Data utama laporan kerusakan & koordinat |
| `hasil_deteksi` | `PK` `id_deteksi`, `FK` `id_laporan` | **814** | Kolom `kotak_batas` & `detail_deteksi` bertipe `JSON` |
| `riwayat_status` | `PK` `id_riwayat`, `FK` `id_laporan`, `id_pengguna` | **1.494** | Log kronologis perubahan status laporan |

### 🔀 Pemetaan Data Selektif (MySQL ➔ Redis)

| Data Sumber (MySQL) | Tipe Struktur Redis | Pola Key & Perintah Utama | Tujuan Penggunaan |
| :--- | :---: | :--- | :--- |
| `laporan` | **HASH** | `laporan:{id_laporan}` | Detail utama laporan tanpa `JOIN` |
| `hasil_deteksi` *(terbaru/laporan)* | **HASH** | `hasil_deteksi:{id_laporan}` | Hasil inferensi AI terkini per laporan |
| `pengguna` + `role` *(denormalisasi)* | **HASH** | `pengguna:{id_pengguna}` | Profil pelapor/petugas beserta `nama_role` |
| `status` + `waktu_lapor` | **ZSET** & **HASH** | `idx:status:{status}:laporan`<br>`stats:status` | Filter daftar per status & rekap jumlah atomik |
| `tingkat_keparahan` × `tingkat_keyakinan` | **ZSET** | `idx:prioritas:laporan` | Pemeringkatan urgensi perbaikan jalan |
| `latitude`, `longitude` | **GEO** | `idx:lokasi:laporan` | Pencarian laporan kerusakan dalam radius tertentu |
| `riwayat_status` | **LIST**, **HASH**, **STRING** | `riwayat:laporan:{id}`<br>`riwayat:{id_riwayat}`<br>`seq:riwayat` | Urutan log status, detail riwayat, & *auto-increment ID* |

> **🔒 Data yang Tetap Dipertahankan di MySQL (Tidak Dimigrasikan):**
> `email`, `password` (kredensial sensitif), `keterangan`, riwayat deteksi AI lama, tabel master `role`, serta berkas fisik foto kerusakan.

---

## 📁 3. Struktur Repositori

```text
Praktikum-basis-data-Modul_15/
│
├── README.md                  # Ringkasan proses bisnis, rancangan, & panduan jalan
├── design/                    # Diagram/rancangan basis data berbasis proses bisnis
├── mysql/                     # Skrip DDL & data uji MySQL/MariaDB
├── target-db/                 # Struktur, data migrasi, & skrip CRUD (SELECT/INSERT/UPDATE/DELETE)
├── evidence/                  # Screenshot bukti unjuk kerja CRUD DBMS tujuan
└── docs/
    └── lembar_kerja_modul_15.md