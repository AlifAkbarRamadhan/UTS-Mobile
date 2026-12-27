/// Model data untuk Rekomendasi Film dari REST API mockapi.io (Modul 12: HTTP).
class RekomendasiFilm {
  final String id;
  final String judul;
  final String genre;
  final String tahun;
  final String alasan;

  const RekomendasiFilm({
    required this.id,
    required this.judul,
    required this.genre,
    required this.tahun,
    required this.alasan,
  });

  factory RekomendasiFilm.fromJson(Map<String, dynamic> json) {
    return RekomendasiFilm(
      id: (json['id'] ?? '').toString(),
      judul: (json['judul'] ?? '').toString(),
      genre: (json['genre'] ?? 'Drama').toString(),
      tahun: (json['tahun'] ?? '').toString(),
      alasan: (json['alasan'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'genre': genre,
      'tahun': tahun,
      'alasan': alasan,
    };
  }
}
