# MyMovieList — TUBES UAS Pemrograman Perangkat Bergerak (Modul 11–14)

**MyMovieList** adalah aplikasi Flutter untuk mencatat katalog film yang telah ditonton, mengelola rekomendasi film dari REST API, berbagi agenda/catatan nonton bareng (nobar) secara *real-time*, serta memilih lokasi bioskop/tempat menonton melalui peta OpenStreetMap.

---

## Deskripsi Singkat Aplikasi (UTS & Fitur Baru UAS)

### Fitur UTS yang Dipertahankan
- **Beranda**: Ringkasan statistik film (total film, rata-rata rating, genre terbanyak) dan daftar 3 film terbaru, serta akses ke halaman **Profil & Pengaturan** (biodata dan mode gelap/terang).
- **Daftar Film**: Pencarian judul secara reaktif, filter genre, pengurutan (tanggal, rating, judul), detail film, dan pengambilan poster menggunakan kamera.

### Fitur Baru UAS (Modul 11–14)
1. **Penyimpanan Lokal SQLite (Modul 11)** pada katalog film dan daftar lokasi bioskop.
2. **Integrasi REST API `mockapi.io` (Modul 12)** untuk daftar rekomendasi film.
3. **Cloud Firestore Real-Time (Modul 13)** untuk catatan dan agenda nobar komunitas.
4. **Pemilihan Lokasi OpenStreetMap (Modul 14)** yang terhubung ke data film (SQLite) dan catatan nobar (Firestore).

---

## Implementasi Tiap Soal

### Soal 1 — Modul 11: Data Storage Part 1 (SQLite)
- **Implementasi Kode**:
  - `lib/helpers/database_helper.dart` (`DatabaseHelper`) menyediakan fungsi `db()`, `createTable()`, `addItem()`, `readItem()`, `updateItem()`, dan `deleteItem()` untuk tabel `films`.
  - `lib/controllers/film_controller.dart` menghubungkan state reaktif GetX dengan operasi CRUD SQLite sehingga data tetap tersimpan setelah aplikasi ditutup.
  - `lib/pages/film_list_page.dart` dan `lib/widgets/kartu_film.dart` menyediakan form `ModalBottomSheet` yang sama untuk tambah dan edit (terisi data sebelumnya saat edit), serta dialog konfirmasi sebelum menghapus data berdasarkan `id`.
- **Tangkapan Layar**:
  - *(Tambahkan screenshot halaman Daftar Film, ModalBottomSheet Edit, dan Dialog Konfirmasi Hapus di sini)*

### Soal 2 — Modul 12: Data Storage Part 2 (HTTP)
- **Implementasi Kode**:
  - `lib/models/rekomendasi_film.dart` mendefinisikan model `RekomendasiFilm` (`id`, `judul`, `genre`, `tahun`, `alasan`).
  - `lib/controllers/http_controller.dart` (`HttpController`) mengelola `GET`, `POST`, `PUT`, dan `DELETE` ke resource `rekomendasi_film` pada `mockapi.io`, serta menolak semua respons dengan status selain `2xx`.
  - `lib/pages/rekomendasi_api_page.dart` menampilkan data dengan `ListView.builder`, menangani kondisi *loading*, *error*, dan *empty*, serta menyediakan form `TextField` untuk tambah/edit dan dialog konfirmasi hapus.
- **Tangkapan Layar**:
  - *(Tambahkan screenshot halaman Rekomendasi API saat loading/error/berisi data di sini)*

### Soal 3 — Modul 13: Firebase (Cloud Firestore)
- **Implementasi Kode**:
  - `lib/models/catatan_nobar.dart` mendefinisikan model `CatatanNobar` untuk koleksi `catatan_nobar`.
  - `lib/controllers/firestore_controller.dart` (`FirestoreController`) menyediakan `streamCatatan()`, `tambahCatatan()`, `updateCatatan()`, dan `deleteCatatan()`.
  - `lib/pages/komunitas_firestore_page.dart` menggunakan `StreamBuilder` untuk menampilkan pembaruan data secara *real-time* tanpa reload manual, dilengkapi `ModalBottomSheet` untuk edit dan dialog konfirmasi untuk hapus.
- **Tangkapan Layar**:
  - *(Tambahkan screenshot halaman Komunitas Nobar dan Console Firestore di sini)*

### Soal 4 — Modul 14: Maps & Place (OpenStreetMap)
- **Implementasi Kode**:
  - `lib/pages/lokasi_page.dart` menampilkan daftar lokasi tersimpan (`ListView`) dengan `FloatingActionButton` untuk membuka halaman peta.
  - `lib/pages/pilih_lokasi_map_page.dart` menampilkan peta OpenStreetMap (`flutter_map`), marker seluruh lokasi yang telah ditambahkan, serta mengambil `address` (via Nominatim reverse geocoding), `latitude`, dan `longitude` ketika titik peta diketuk, lalu mengembalikannya via `Navigator.pop`.
  - Data lokasi terhubung ke `Film` (disimpan di SQLite) dan `CatatanNobar` (disimpan di Firestore).
- **Tangkapan Layar**:
  - *(Tambahkan screenshot halaman Daftar Lokasi dan Peta OpenStreetMap di sini)*

---

## Justifikasi Pembagian Penyimpanan Data

| Penyimpanan | Data yang Disimpan | Alasan Pemilihan |
|---|---|---|
| **SQLite** | Katalog Film Pribadi & Daftar Lokasi Tersimpan | Data bersifat personal milik pengguna dan perlu selalu tersedia secara *offline* dengan akses cepat di perangkat lokal. |
| **mockapi.io (REST API)** | Rekomendasi Film | Data bersifat katalog referensi eksternal dari server yang diambil dan diperbarui melalui protokol HTTP standar. |
| **Cloud Firestore** | Catatan & Agenda Nobar Komunitas | Data perlu dibagikan dan disinkronkan secara *real-time* antar pengguna sehingga membutuhkan basis data *cloud* dengan dukungan *stream* langsung. |

---

## Kendala yang Dihadapi dan Solusinya

1. **Sinkronisasi Keamanan Berkas Konfigurasi Firebase**:
   - *Kendala*: Berkas `google-services.json` dan `.env` tidak boleh diunggah ke repositori GitHub publik.
   - *Solusi*: Menambahkan `google-services.json` dan `.env` ke dalam `.gitignore` serta menerapkan plugin `com.google.gms.google-services` secara kondisional di `android/app/build.gradle.kts` saat berkas tersedia secara lokal.
2. **Reverse Geocoding OpenStreetMap saat Koneksi Terbatas**:
   - *Kendala*: Permintaan alamat ke Nominatim dapat mengalami *timeout* atau *rate limit*.
   - *Solusi*: Menambahkan batas waktu (`timeout`) dan mekanisme *fallback* ke string koordinat `latitude, longitude` agar pemilihan lokasi tetap berjalan lancar.
