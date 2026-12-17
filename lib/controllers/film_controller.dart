/// GetX Controller utama untuk mengelola state katalog film, filter, pencarian, pengurutan, tema, dan profil.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
    _muatDataAwal();
  }

  /// Mengisi data awal katalog film melalui controller agar tidak hardcoded di UI.
  void _muatDataAwal() {
    daftarFilm.assignAll([
      Film(
        id: 'film-1',
        judul: 'Interstellar',
        genre: 'Sci-Fi',
        rating: 9.5,
        tglTonton: DateTime(2026, 10, 12),
        catatan: 'Visual luar angkasa dan musik Hans Zimmer sangat epik.',
      ),
      Film(
        id: 'film-2',
        judul: 'The Dark Knight',
        genre: 'Action',
        rating: 9.0,
        tglTonton: DateTime(2026, 10, 18),
        catatan: 'Akting Joker legendaris dengan alur cerita penuh ketegangan.',
      ),
      Film(
        id: 'film-3',
        judul: 'Parasite',
        genre: 'Drama',
        rating: 8.5,
        tglTonton: DateTime(2026, 10, 25),
        catatan: 'Kritik sosial yang tajam dengan plot twist tak terduga.',
      ),
      Film(
        id: 'film-4',
        judul: 'Agak Laen',
        genre: 'Comedy',
        rating: 8.0,
        tglTonton: DateTime(2026, 11, 2),
        catatan: 'Komedi segar tentang rumah hantu yang penuh kekacauan.',
      ),
      Film(
        id: 'film-5',
        judul: 'A Quiet Place',
        genre: 'Horror',
        rating: 8.0,
        tglTonton: DateTime(2026, 11, 10),
        catatan: 'Ketegangan luar biasa dengan dialog yang sangat minimal.',
      ),
    ]);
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

  /// Menambahkan film baru ke daftar film dan menampilkan notifikasi sukses hijau.
  Future<void> tambahFilm(Film film) async {
    isLoading.value = true;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    daftarFilm.insert(0, film);
    isLoading.value = false;

    Get.snackbar(
      'Film Ditambahkan',
      '"${film.judul}" berhasil ditambahkan ke katalog.',
      backgroundColor: Colors.green.shade600,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      icon: const Icon(Icons.check_circle, color: Colors.white),
    );
  }

  /// Memperbarui data film yang sudah ada dan menampilkan notifikasi sukses biru.
  Future<void> updateFilm(Film filmBaru) async {
    isLoading.value = true;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final int index = daftarFilm.indexWhere((f) => f.id == filmBaru.id);
    if (index != -1) {
      daftarFilm[index] = filmBaru;
      daftarFilm.refresh();
    }
    isLoading.value = false;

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

  /// Menghapus film berdasarkan [id] dan menampilkan notifikasi oranye.
  void hapusFilm(String id) {
    final Film? target = cariFilmById(id);
    daftarFilm.removeWhere((f) => f.id == id);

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

  /// Menyimpan path foto poster hasil tangkapan kamera ke film terkait.
  void setPosterPath(String id, String path) {
    final int index = daftarFilm.indexWhere((f) => f.id == id);
    if (index != -1) {
      daftarFilm[index] = daftarFilm[index].copyWith(posterPath: path);
      daftarFilm.refresh();
      Get.snackbar(
        'Poster Diperbarui',
        'Poster untuk "${daftarFilm[index].judul}" berhasil disimpan.',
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
