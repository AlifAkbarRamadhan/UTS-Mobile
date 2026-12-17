# MyMovieList

Aplikasi katalog film pribadi berbasis Flutter untuk mencatat, menilai, mengelola, dan mendokumentasikan poster film yang sudah atau ingin ditonton. Dibuat untuk memenuhi tugas **UTS Take-Home Pemrograman Perangkat Bergerak (PPB) 2026/2027 - Fakultas Informatika, Telkom University**.

## Identitas Mahasiswa

- **Nama**: `[Isi Nama Lengkap Anda]`
- **NIM**: `[Isi NIM Anda]`
- **Kelas**: `[Isi Kelas Anda]`
- **Mata Kuliah**: Pemrograman Perangkat Bergerak (PPB)

## Fitur Utama

1. **Fungsi Statistik Dart & Unit Test (Modul 3)**
   - `hitungRataRating(List<Film>)` (mengembalikan `0.0` untuk list kosong, pembulatan 2 desimal)
   - `genreTerbanyak(List<Film>)` (menggunakan `Map`, mengembalikan `"Belum ada"` untuk list kosong)
   - `filterFavorit(List<Film>, double minRating)` (menggunakan `.where()` dan urut descending)
   - Dilengkapi 8 unit test di `test/statistik_test.dart`.
2. **UI Multi-Page & Bottom Navigation (Modul 4-5)**
   - 3 Tab (`Beranda`, `Daftar Film`, `Profil`) menggunakan `IndexedStack` agar state tiap tab tetap terjaga.
   - Tab Beranda memakai `Stack` layout (header gradient + Card statistik tumpang tindih reaktif) + `ListView` horizontal 3 film terbaru.
   - Tab Profil berisi form biodata (Nama Lengkap, NIM, Kelas, Email) dengan icon prefix + tombol Simpan.
3. **Form, Dialog, Snackbar & Validasi (Modul 6)**
   - FAB di tab Daftar Film menampilkan Snackbar `"Mau tambah film?"` dengan action `"TAMBAH"`.
   - Dialog Form berisi TextField Judul, TextField Catatan (`maxLines: 3`), Dropdown Genre (5 pilihan), Slider Rating (`0.0–10.0`, step `0.5`, `divisions: 20`), dan DatePicker Tanggal Tonton.
   - Validasi judul minimal 2 karakter dengan pesan error inline dan `Get.snackbar`.
4. **CRUD, Navigasi & Struktur Multi-file (Modul 7)**
   - `onTap`: Halaman Detail Film (poster/placeholder, judul, chip genre berwarna, rating bintang, tanggal, catatan di Card).
   - `onLongPress`: Halaman Edit Film (form pre-filled + tombol `BATAL` dan `PERBARUI`).
   - `onDoubleTap`: Dialog konfirmasi hapus `"Hapus film [judul]?"`.
5. **State Management GetX (Modul 9)**
   - `GetMaterialApp`, `FilmController extends GetxController`, `Get.put()` di `main.dart`, `Get.find()` di halaman.
   - Reaktif penuh menggunakan `Obx` tanpa `setState` untuk data film.
   - Semua navigasi menggunakan `Get.to()` dan `Get.back()`.
   - Notifikasi `Get.snackbar` dengan warna berbeda untuk aksi tambah, edit, hapus, validasi error, poster, dan profil.
6. **Integrasi Kamera (Modul 10)**
   - Preview kamera belakang (default), tombol Switch Camera (depan/belakang tanpa restart), tombol Capture, thumbnail `60x60` di pojok kanan atas, `ModalBottomSheet` preview full-size + tombol `Close` dan `"Gunakan Foto Ini"`.
7. **Fitur Bonus**
   - Hero Animation pada poster film (`KartuFilm` → `FilmDetailPage`)
   - Search Bar reaktif berdasarkan judul film
   - Dark Mode Toggle menggunakan GetX di tab Profil
   - Opsi Sort berdasarkan Tanggal, Rating, atau Judul (asc/desc)
   - Indikator Loading saat menyimpan/memperbarui data
   - Empty State ilustratif
   - CI/CD GitHub Actions (`flutter analyze` + `flutter test`)

## Tech Stack

- **Framework**: Flutter (Material 3)
- **Bahasa**: Dart
- **State Management & Routing**: `get` (GetX)
- **Kamera**: `camera`
- **Testing**: `flutter_test`

## Struktur Folder

```text
lib/
├── main.dart
├── models/
│   └── film.dart
├── controllers/
│   └── film_controller.dart
├── pages/
│   ├── home_page.dart
│   ├── beranda_page.dart
│   ├── film_list_page.dart
│   ├── profil_page.dart
│   ├── film_detail_page.dart
│   ├── film_edit_page.dart
│   └── kamera_page.dart
├── utils/
│   └── statistik.dart
└── widgets/
    ├── kartu_film.dart
    └── chip_filter.dart
test/
├── statistik_test.dart
└── widget_test.dart
```

## Screenshot Aplikasi

Simpan minimal 5 screenshot aplikasi yang berjalan di emulator ke folder `docs/screenshots/`:

| Beranda | Daftar Film | Detail Film |
| :---: | :---: | :---: |
| ![Beranda](docs/screenshots/01_beranda.png) | ![Daftar Film](docs/screenshots/02_daftar_film.png) | ![Detail Film](docs/screenshots/03_detail_film.png) |

| Form Tambah / Edit | Kamera Poster | Profil & Dark Mode |
| :---: | :---: | :---: |
| ![Form](docs/screenshots/04_form_film.png) | ![Kamera](docs/screenshots/05_kamera.png) | ![Profil](docs/screenshots/06_profil.png) |

## Cara Menjalankan Aplikasi

```bash
# 1. Masuk ke folder project
cd "UTS Mobile"

# 2. Install dependencies
flutter pub get

# 3. Jalankan analisis kode dan unit test
flutter analyze
flutter test

# 4. Jalankan aplikasi di emulator / perangkat
flutter run
```

## Credit & Referensi

- [Flutter Official Documentation](https://docs.flutter.dev/)
- [Dart Language Documentation](https://dart.dev/guides)
- [GetX Package Documentation (pub.dev)](https://pub.dev/packages/get)
- [Camera Package Documentation (pub.dev)](https://pub.dev/packages/camera)
- Modul Praktikum Pemrograman Perangkat Bergerak (Modul 3–10) - Fakultas Informatika, Telkom University
