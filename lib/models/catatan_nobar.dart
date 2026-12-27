/// Model data untuk Catatan & Agenda Nobar Komunitas di Cloud Firestore (Modul 13).
import 'package:cloud_firestore/cloud_firestore.dart';

class CatatanNobar {
  final String id;
  final String judulFilm;
  final String pengirim;
  final String catatan;
  final String? lokasiAlamat;
  final double? lokasiLat;
  final double? lokasiLng;
  final DateTime updatedAt;

  const CatatanNobar({
    required this.id,
    required this.judulFilm,
    required this.pengirim,
    required this.catatan,
    this.lokasiAlamat,
    this.lokasiLat,
    this.lokasiLng,
    required this.updatedAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'judul_film': judulFilm,
      'pengirim': pengirim,
      'catatan': catatan,
      'lokasi_alamat': lokasiAlamat,
      'lokasi_lat': lokasiLat,
      'lokasi_lng': lokasiLng,
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  factory CatatanNobar.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
    final dynamic ts = data['updated_at'];
    final DateTime parsedTime = ts is Timestamp ? ts.toDate() : DateTime.now();

    return CatatanNobar(
      id: doc.id,
      judulFilm: (data['judul_film'] as String?) ?? '',
      pengirim: (data['pengirim'] as String?) ?? 'Anonim',
      catatan: (data['catatan'] as String?) ?? '',
      lokasiAlamat: data['lokasi_alamat'] as String?,
      lokasiLat: (data['lokasi_lat'] as num?)?.toDouble(),
      lokasiLng: (data['lokasi_lng'] as num?)?.toDouble(),
      updatedAt: parsedTime,
    );
  }
}
