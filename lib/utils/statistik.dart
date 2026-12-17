/// Utilitas perhitungan statistik katalog film (rata-rata rating, genre terbanyak, dan filter favorit).
import 'package:my_movie_list/models/film.dart';

/// Menghitung rata-rata rating dari daftar [films].
/// Mengembalikan `0.0` jika daftar kosong, dan membulatkan hasil ke 2 angka desimal.
double hitungRataRating(List<Film> films) {
  if (films.isEmpty) {
    return 0.0;
  }
  final double total = films.fold(0.0, (sum, film) => sum + film.rating);
  final double rataRata = total / films.length;
  return double.parse(rataRata.toStringAsFixed(2));
}

/// Menentukan nama genre yang paling sering muncul pada daftar [films] menggunakan [Map].
/// Mengembalikan `"Belum ada"` jika daftar kosong.
String genreTerbanyak(List<Film> films) {
  if (films.isEmpty) {
    return 'Belum ada';
  }
  final Map<String, int> frekuensi = {};
  for (final film in films) {
    frekuensi[film.genre] = (frekuensi[film.genre] ?? 0) + 1;
  }

  String genreTop = frekuensi.keys.first;
  int jumlahMax = frekuensi[genreTop]!;
  frekuensi.forEach((genre, jumlah) {
    if (jumlah > jumlahMax) {
      jumlahMax = jumlah;
      genreTop = genre;
    }
  });
  return genreTop;
}

/// Menyaring film dengan rating >= [minRating] menggunakan `.where()`
/// dan mengurutkannya secara descending berdasarkan rating tertinggi.
List<Film> filterFavorit(List<Film> films, double minRating) {
  final List<Film> hasil = films
      .where((film) => film.rating >= minRating)
      .toList();
  hasil.sort((a, b) => b.rating.compareTo(a.rating));
  return hasil;
}
