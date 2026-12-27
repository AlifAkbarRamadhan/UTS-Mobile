/// Model data untuk lokasi bioskop atau tempat menonton (Modul 14: Maps & Place).
class LokasiPlace {
  final String id;
  final String nama;
  final String address;
  final double latitude;
  final double longitude;
  final DateTime createdAt;

  const LokasiPlace({
    required this.id,
    required this.nama,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory LokasiPlace.fromMap(Map<String, dynamic> map) {
    return LokasiPlace(
      id: map['id'] as String,
      nama: map['nama'] as String,
      address: map['address'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
