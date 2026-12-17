/// Unit test untuk fungsi statistik film di lib/utils/statistik.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie_list/models/film.dart';
import 'package:my_movie_list/utils/statistik.dart';

void main() {
  final List<Film> sampleFilms = [
    Film(
      id: '1',
      judul: 'Inception',
      genre: 'Sci-Fi',
      rating: 9.0,
      tglTonton: DateTime(2026, 1, 10),
      catatan: 'Mind-bending',
    ),
    Film(
      id: '2',
      judul: 'Interstellar',
      genre: 'Sci-Fi',
      rating: 9.5,
      tglTonton: DateTime(2026, 2, 14),
      catatan: 'Visual luar biasa',
    ),
    Film(
      id: '3',
      judul: 'The Dark Knight',
      genre: 'Action',
      rating: 8.8,
      tglTonton: DateTime(2026, 3, 2),
      catatan: 'Aksi intens',
    ),
    Film(
      id: '4',
      judul: 'The Hangover',
      genre: 'Comedy',
      rating: 7.0,
      tglTonton: DateTime(2026, 4, 1),
      catatan: 'Lucu sekali',
    ),
  ];

  group('hitungRataRating', () {
    test('mengembalikan 0.0 untuk list kosong', () {
      expect(hitungRataRating([]), 0.0);
    });

    test('menghitung rata-rata rating dan membulatkan ke 2 desimal', () {
      // (9.0 + 9.5 + 8.8 + 7.0) / 4 = 34.3 / 4 = 8.575 -> 8.58
      expect(hitungRataRating(sampleFilms), 8.58);
    });

    test('membulatkan dengan benar untuk pembagian desimal berulang', () {
      final films = [
        Film(
          id: 'a',
          judul: 'Film A',
          genre: 'Drama',
          rating: 8.0,
          tglTonton: DateTime(2026, 1, 1),
          catatan: '',
        ),
        Film(
          id: 'b',
          judul: 'Film B',
          genre: 'Drama',
          rating: 8.0,
          tglTonton: DateTime(2026, 1, 2),
          catatan: '',
        ),
        Film(
          id: 'c',
          judul: 'Film C',
          genre: 'Drama',
          rating: 9.0,
          tglTonton: DateTime(2026, 1, 3),
          catatan: '',
        ),
      ];
      // 25 / 3 = 8.3333... -> 8.33
      expect(hitungRataRating(films), 8.33);
    });
  });

  group('genreTerbanyak', () {
    test('mengembalikan "Belum ada" untuk list kosong', () {
      expect(genreTerbanyak([]), 'Belum ada');
    });

    test('mengembalikan genre dengan frekuensi terbanyak', () {
      expect(genreTerbanyak(sampleFilms), 'Sci-Fi');
    });
  });

  group('filterFavorit', () {
    test('menyaring film dengan rating >= minRating dan urut descending', () {
      final favorit = filterFavorit(sampleFilms, 8.5);
      expect(favorit.length, 3);
      expect(favorit[0].judul, 'Interstellar');
      expect(favorit[1].judul, 'Inception');
      expect(favorit[2].judul, 'The Dark Knight');
    });

    test('mengembalikan list kosong jika tidak ada film yang memenuhi', () {
      final favorit = filterFavorit(sampleFilms, 9.8);
      expect(favorit, isEmpty);
    });

    test('menyertakan film yang rating-nya tepat sama dengan minRating', () {
      final favorit = filterFavorit(sampleFilms, 9.0);
      expect(favorit.length, 2);
      expect(favorit.map((f) => f.judul).toList(), [
        'Interstellar',
        'Inception',
      ]);
    });
  });
}
