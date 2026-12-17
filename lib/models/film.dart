/// Model data utama untuk merepresentasikan sebuah film dalam katalog MyMovieList.
class Film {
  String id;
  String judul;
  String genre; // Action, Drama, Comedy, Horror, Sci-Fi
  double rating; // 0.0 - 10.0
  DateTime tglTonton;
  String catatan;
  String? posterPath;

  Film({
    required this.id,
    required this.judul,
    required this.genre,
    required this.rating,
    required this.tglTonton,
    required this.catatan,
    this.posterPath,
  });

  /// Membuat salinan objek [Film] dengan beberapa field yang diperbarui.
  Film copyWith({
    String? id,
    String? judul,
    String? genre,
    double? rating,
    DateTime? tglTonton,
    String? catatan,
    String? posterPath,
  }) {
    return Film(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      genre: genre ?? this.genre,
      rating: rating ?? this.rating,
      tglTonton: tglTonton ?? this.tglTonton,
      catatan: catatan ?? this.catatan,
      posterPath: posterPath ?? this.posterPath,
    );
  }
}
