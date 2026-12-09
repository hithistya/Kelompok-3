# Key Design Redis – Migrasi Selektif dari MySQL

Sistem Informasi Pelaporan dan Deteksi Kerusakan Jalan Berbasis AI
Kelompok ZORIN · Kelas 1C · TRPL · Politeknik Negeri Madiun

- **DBMS sumber:** MySQL 8.0.30 (InnoDB), database `db_laporan_kerusakan_jalan`, tetap menjadi sumber kebenaran data transaksi.
- **DBMS tujuan:** Redis (Key-Value Store, data di memori), dipakai sebagai lapisan baca cepat untuk peta sebaran dan dashboard.

## 1. Daftar key

| Key | Tipe | Isi | Sumber MySQL | Dipakai untuk |
|---|---|---|---|---|
| `laporan:{id_laporan}` | HASH | detail satu laporan | `laporan` | halaman detail |
| `hasil_deteksi:{id_laporan}` | HASH | deteksi AI terbaru laporan itu | `hasil_deteksi` | halaman detail |
| `pengguna:{id_pengguna}` | HASH | nama dan nama peran | `pengguna` + `role` | tampilan pelapor/petugas |
| `idx:status:{status}:laporan` | ZSET | member `id_laporan`, skor waktu lapor | `laporan.status`, `waktu_lapor` | daftar laporan per status |
| `stats:status` | HASH | jumlah laporan per status | hitungan dari `laporan` | penghitung dashboard |
| `idx:prioritas:laporan` | ZSET | member `id_laporan`, skor prioritas | `tingkat_keparahan`, `tingkat_keyakinan` | antrean penanganan |
| `idx:lokasi:laporan` | GEO | titik koordinat per laporan | `latitude`, `longitude` | peta sebaran |
| `riwayat:laporan:{id_laporan}` | LIST | daftar `id_riwayat` urut waktu | `riwayat_status` | riwayat per laporan |
| `riwayat:{id_riwayat}` | HASH | detail satu perubahan status | `riwayat_status` | detail riwayat |
| `seq:riwayat` | STRING | `id_riwayat` terakhir | `MAX(id_riwayat)` | penomoran dengan `INCR` |

Nilai `{status}` yang dipakai: `Menunggu`, `Diproses`, `Selesai`.

## 2. Isi field tiap key

### `laporan:{id_laporan}` (HASH)

| Field | Contoh | Keterangan |
|---|---|---|
| `id_pengguna` | `1` | pelapor |
| `tingkat_keparahan` | `Tinggi` | Rendah / Sedang / Tinggi |
| `foto` | `jalan_rusak1.jpg` | hanya nama file; file foto tetap di server |
| `latitude` | `-7.4700000` | DECIMAL menjadi string |
| `longitude` | `112.4400000` | DECIMAL menjadi string |
| `alamat` | `Jl. Raya Mojokerto` | |
| `waktu_lapor` | `2026-11-01 08:30:00` | DATETIME menjadi string |
| `status` | `Diproses` | |

Field `keterangan` tidak disalin.

### `hasil_deteksi:{id_laporan}` (HASH)

| Field | Contoh | Keterangan |
|---|---|---|
| `id_deteksi` | `1` | id terbesar untuk laporan itu |
| `jenis_kerusakan` | `Lubang Jalan` | |
| `kotak_batas` | `{"x": 120, "y": 80, "width": 200, "height": 150}` | JSON disimpan sebagai string |
| `tingkat_keyakinan` | `95.50` | DECIMAL menjadi string |
| `detail_deteksi` | `{"diameter_cm": 45, "kedalaman_cm": 8}` | JSON disimpan sebagai string |

Key memakai `id_laporan`, bukan `id_deteksi`, supaya hubungan laporan–deteksi cukup satu `HGETALL`/`HMGET` tanpa JOIN. Jika laporan punya beberapa deteksi (misalnya laporan 2: id 2 dan 13), hanya id terbesar yang disalin. Nilai NULL menjadi string kosong.

### `pengguna:{id_pengguna}` (HASH)

| Field | Contoh |
|---|---|
| `nama` | `Andi` |
| `nama_role` | `Pelapor` |

`id_role` diganti `nama_role` (hasil JOIN dengan tabel `role`). `email` dan `password` tidak disalin.

### `idx:status:{status}:laporan` (ZSET)

- Member: `id_laporan`
- Skor: waktu lapor dalam Unix epoch (UTC), contoh `1793521800` untuk `2026-11-01 08:30:00`
- Contoh: `ZADD idx:status:Diproses:laporan 1793521800 1`

### `stats:status` (HASH)

| Field | Keterangan |
|---|---|
| `Menunggu`, `Diproses`, `Selesai` | jumlah laporan per status; nilai awal dihitung dari jumlah anggota tiap ZSET status, lalu diubah dengan `HINCRBY` |

### `idx:prioritas:laporan` (ZSET)

- Member: `id_laporan`
- Skor: bobot keparahan × `tingkat_keyakinan` (Rendah = 1, Sedang = 2, Tinggi = 3)
- Contoh: laporan 1 (Tinggi, keyakinan 95,50) → skor `286.5`
- Hanya laporan yang belum `Selesai` dan sudah punya deteksi yang dimasukkan.

### `idx:lokasi:laporan` (GEO)

- Member: `id_laporan`
- Perintah: `GEOADD idx:lokasi:laporan {longitude} {latitude} {id_laporan}` (urutan longitude dulu)
- Pencarian: `GEOSEARCH ... FROMLONLAT ... BYRADIUS ...`

### `riwayat:laporan:{id_laporan}` (LIST) dan `riwayat:{id_riwayat}` (HASH)

LIST berisi `id_riwayat` urut berdasarkan `waktu_perubahan`. HASH riwayat berisi:

| Field | Contoh |
|---|---|
| `id_laporan` | `1` |
| `id_pengguna` | `4` |
| `waktu_perubahan` | `2026-11-02 08:30:00` |
| `status_baru` | `Diproses` |
| `catatan` | `Laporan diverifikasi petugas` |

### `seq:riwayat` (STRING)

Menyimpan `id_riwayat` terakhir. Riwayat baru memakai `INCR seq:riwayat`.

## 3. Pemetaan MySQL ke Redis

| Data MySQL | Struktur Redis | Aturan transformasi |
|---|---|---|
| `laporan` | HASH `laporan:{id}` | satu baris menjadi satu hash; `keterangan` tidak disalin; DECIMAL dan DATETIME menjadi string |
| `hasil_deteksi` | HASH `hasil_deteksi:{id_laporan}` | hanya id terbesar per laporan; JSON menjadi string; NULL menjadi string kosong |
| `pengguna` + `role` | HASH `pengguna:{id}` | `id_role` menjadi `nama_role`; `email` dan `password` tidak disalin |
| `status` + `waktu_lapor` | ZSET `idx:status:{status}:laporan`, HASH `stats:status` | skor = Unix epoch UTC |
| keparahan × keyakinan | ZSET `idx:prioritas:laporan` | skor = bobot × keyakinan |
| `latitude`, `longitude` | GEO `idx:lokasi:laporan` | longitude dulu, lalu latitude |
| `riwayat_status` | LIST, HASH, STRING `seq:riwayat` | urut `waktu_perubahan` |

Identitas dan hubungan: `id_laporan`, `id_pengguna`, dan `id_riwayat` dari MySQL menjadi akhiran nama key atau member set. Tidak ada FK; hubungan dijaga dengan kesamaan id pada nama key.

## 4. Aturan penamaan

- Pemisah memakai titik dua `:`; huruf kecil, kecuali nilai status (`Menunggu`, `Diproses`, `Selesai`).
- Awalan `idx:` untuk indeks turunan, `stats:` untuk penghitung, `seq:` untuk penomoran, tanpa awalan untuk data utama.
- Id MySQL dipakai apa adanya sebagai akhiran key.

## 5. Menjaga data tetap sinkron

Setiap perubahan di MySQL harus diikuti perubahan di Redis setelah COMMIT, dalam satu `MULTI ... EXEC`.

| Kejadian | Key yang berubah |
|---|---|
| Laporan baru | `laporan`, `idx:status:Menunggu`, `idx:lokasi`, `stats:status`, `riwayat:*`, `seq:riwayat` |
| Deteksi AI selesai | `hasil_deteksi`, `idx:prioritas` |
| Status berubah | `laporan.status`, kedua `idx:status:*`, `stats:status`, `riwayat:*`; `idx:prioritas` dihapus jika `Selesai` |
| Laporan dihapus | semua key laporan itu |

## 6. Yang tidak disimpan di Redis

`email`, `password`, `keterangan`, deteksi lama, tabel `role`, file foto, serta integritas FK dan UNIQUE tetap menjadi tanggung jawab MySQL. Redis tidak memiliki FK, UNIQUE, maupun JOIN, sehingga integritas dijaga oleh aplikasi.