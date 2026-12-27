/// GetX Controller utama untuk mengelola state katalog film, filter, pencarian, pengurutan, tema, dan profil.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/helpers/database_helper.dart';
import 'package:my_movie_list/models/film.dart';
import 'package:my_movie_list/utils/statistik.dart';

class FilmController extends GetxController {
  /// Daftar genre standar yang tersedia di seluruh aplikasi.
  static const List<String> daftarGenre = [
    'Action',
    'Drama',
    'Comedy',
    'Horror',
    'Sci-Fi',
  ];

  /// Daftar film reaktif.
  var daftarFilm = <Film>[].obs;

  /// Genre yang sedang dipilih untuk filter (kosong berarti semua genre).
  var filterGenre = ''.obs;

  /// Kata kunci pencarian judul film secara reaktif.
  var searchQuery = ''.obs;

  /// Kriteria pengurutan: 'tanggal', 'rating', atau 'judul'.
  var sortBy = 'tanggal'.obs;

  /// Arah pengurutan: true = ascending, false = descending.
  var sortAsc = false.obs;

  /// Status mode gelap aplikasi.
  var isDarkMode = false.obs;

  /// Status loading untuk feedback penyimpanan data.
  var isLoading = false.obs;

  /// Data profil pengguna (Tab Profil).
  var namaLengkap = ''.obs;
  var nim = ''.obs;
  var kelas = ''.obs;
  var email = ''.obs;

  @override
  void onInit() {
    super.onInit();
    muatDariDatabase();
  }

  /// Memuat seluruh data film dari SQLite melalui [DatabaseHelper].
  Future<void> muatDariDatabase() async {
    isLoading.value = true;
    try {
      final List<Film> items = await DatabaseHelper.instance.readItem();
      daftarFilm.assignAll(items);
    } finally {
      isLoading.value = false;
    }
  }

  /// Mengembalikan daftar film hasil filter genre, pencarian, dan pengurutan.
  List<Film> get filmTerfilter {
    final String query = searchQuery.value.trim().toLowerCase();
    final List<Film> hasil = daftarFilm.where((film) {
      final bool cocokGenre =
          filterGenre.value.isEmpty || film.genre == filterGenre.value;
      final bool cocokJudul =
          query.isEmpty || film.judul.toLowerCase().contains(query);
      return cocokGenre && cocokJudul;
    }).toList();

    hasil.sort((a, b) {
      int cmp;
      switch (sortBy.value) {
        case 'rating':
          cmp = a.rating.compareTo(b.rating);
          break;
        case 'judul':
          cmp = a.judul.toLowerCase().compareTo(b.judul.toLowerCase());
          break;
        case 'tanggal':
        default:
          cmp = a.tglTonton.compareTo(b.tglTonton);
          break;
      }
      return sortAsc.value ? cmp : -cmp;
    });

    return hasil;
  }

  /// Mengembalikan maksimal 3 film terbaru berdasarkan tanggal tonton.
  List<Film> get tigaFilmTerbaru {
    final List<Film> urut = List<Film>.from(daftarFilm)
      ..sort((a, b) => b.tglTonton.compareTo(a.tglTonton));
    return urut.take(3).toList();
  }

  /// Menghitung rata-rata rating seluruh film secara reaktif.
  double get rataRating => hitungRataRating(daftarFilm);

  /// Menentukan genre terbanyak secara reaktif.
  String get genreTop => genreTerbanyak(daftarFilm);

  /// Mencari film berdasarkan [id].
  Film? cariFilmById(String id) {
    for (final film in daftarFilm) {
      if (film.id == id) return film;
    }
    return null;
  }

  /// Menambahkan film baru ke SQLite, memperbarui list reaktif, dan menampilkan notifikasi sukses hijau.
  Future<void> tambahFilm(Film film) async {
    isLoading.value = true;
    await DatabaseHelper.instance.addItem(film);
    await muatDariDatabase();

    Get.snackbar(
      'Film Ditambahkan',
      '"${film.judul}" berhasil disimpan ke SQLite.',
      backgroundColor: Colors.green.shade600,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      icon: const Icon(Icons.check_circle, color: Colors.white),
    );
  }

  /// Memperbarui data film di SQLite berdasarkan ID dan menampilkan notifikasi sukses biru.
  Future<void> updateFilm(Film filmBaru) async {
    isLoading.value = true;
    await DatabaseHelper.instance.updateItem(filmBaru);
    await muatDariDatabase();

    Get.snackbar(
      'Film Diperbarui',
      'Perubahan pada "${filmBaru.judul}" berhasil disimpan.',
      backgroundColor: Colors.blue.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      icon: const Icon(Icons.edit_note, color: Colors.white),
    );
  }

  /// Menghapus film berdasarkan [id] dari SQLite dan menampilkan notifikasi oranye.
  Future<void> hapusFilm(String id) async {
    final Film? target = cariFilmById(id);
    await DatabaseHelper.instance.deleteItem(id);
    await muatDariDatabase();

    Get.snackbar(
      'Film Dihapus',
      '"${target?.judul ?? 'Film'}" telah dihapus dari daftar.',
      backgroundColor: Colors.deepOrange.shade600,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      icon: const Icon(Icons.delete_outline, color: Colors.white),
    );
  }

  /// Menyimpan path foto poster hasil tangkapan kamera ke film terkait di SQLite.
  Future<void> setPosterPath(String id, String path) async {
    final Film? existing = cariFilmById(id);
    if (existing != null) {
      final Film updated = existing.copyWith(posterPath: path);
      await DatabaseHelper.instance.updateItem(updated);
      await muatDariDatabase();
      Get.snackbar(
        'Poster Diperbarui',
        'Poster untuk "${updated.judul}" berhasil disimpan.',
        backgroundColor: Colors.teal.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        icon: const Icon(Icons.photo_camera, color: Colors.white),
      );
    }
  }

  /// Mengubah filter genre aktif. Jika genre sama diklik lagi, reset ke semua ('').
  void gantiFilter(String genre) {
    if (filterGenre.value == genre) {
      filterGenre.value = '';
    } else {
      filterGenre.value = genre;
    }
  }

  /// Mengubah kriteria atau arah pengurutan film.
  void gantiUrutan(String kriteria) {
    if (sortBy.value == kriteria) {
      sortAsc.value = !sortAsc.value;
    } else {
      sortBy.value = kriteria;
      sortAsc.value = kriteria == 'judul';
    }
  }

  /// Mengaktifkan atau menonaktifkan tema gelap menggunakan GetX.
  void toggleDarkMode(bool value) {
    isDarkMode.value = value;
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }

  /// Menyimpan biodata pengguna di tab Profil.
  void simpanProfil({
    required String nama,
    required String nimBaru,
    required String kelasBaru,
    required String emailBaru,
  }) {
    namaLengkap.value = nama.trim();
    nim.value = nimBaru.trim();
    kelas.value = kelasBaru.trim();
    email.value = emailBaru.trim();

    Get.snackbar(
      'Profil Disimpan',
      'Biodata ${namaLengkap.value.isEmpty ? 'pengguna' : namaLengkap.value} berhasil disimpan.',
      backgroundColor: Colors.indigo.shade600,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      icon: const Icon(Icons.person_pin, color: Colors.white),
    );
  }

  /// Menampilkan notifikasi error validasi berwarna merah.
  void tampilkanErrorValidasi(String pesan) {
    Get.snackbar(
      'Validasi Gagal',
      pesan,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      icon: const Icon(Icons.error_outline, color: Colors.white),
    );
  }

  /// Mengembalikan warna identitas untuk masing-masing genre film.
  static Color warnaGenre(String genre) {
    switch (genre) {
      case 'Action':
        return Colors.redAccent.shade700;
      case 'Drama':
        return Colors.indigo;
      case 'Comedy':
        return Colors.amber.shade800;
      case 'Horror':
        return Colors.deepPurple;
      case 'Sci-Fi':
        return Colors.teal.shade700;
      default:
        return Colors.blueGrey;
    }
  }

  /// Memformat [DateTime] menjadi string tanggal lokal Indonesia yang ringkas.
  static String formatTanggal(DateTime date) {
    const List<String> bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final String hari = date.day.toString().padLeft(2, '0');
    return '$hari ${bulan[date.month - 1]} ${date.year}';
  }
}
