/// Halaman kedua untuk memilih titik lokasi melalui peta OpenStreetMap dan mengembalikan data via Navigator.pop.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:my_movie_list/models/lokasi_place.dart';

class PilihLokasiMapPage extends StatefulWidget {
  final List<LokasiPlace> existingLocations;
  final LatLng? initialCenter;

  const PilihLokasiMapPage({
    super.key,
    this.existingLocations = const [],
    this.initialCenter,
  });

  @override
  State<PilihLokasiMapPage> createState() => _PilihLokasiMapPageState();
}

class _PilihLokasiMapPageState extends State<PilihLokasiMapPage> {
  final MapController _mapController = MapController();
  final TextEditingController _namaController = TextEditingController();

  LatLng? _selectedPoint;
  String? _selectedAddress;
  bool _isGeocoding = false;

  static const LatLng _defaultCenter = LatLng(-6.9175, 107.6191); // Bandung

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  Future<void> _onMapTap(TapPosition tapPosition, LatLng point) async {
    setState(() {
      _selectedPoint = point;
      _selectedAddress = null;
      _isGeocoding = true;
    });

    final String address = await _reverseGeocode(point);
    if (!mounted) return;
    setState(() {
      _selectedAddress = address;
      _isGeocoding = false;
    });
  }

  /// Mengambil alamat dari koordinat menggunakan Nominatim OpenStreetMap.
  Future<String> _reverseGeocode(LatLng point) async {
    try {
      final Uri uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?format=json&lat=${point.latitude}&lon=${point.longitude}&zoom=18&addressdetails=1',
      );
      final http.Response response = await http
          .get(
            uri,
            headers: const {
              'User-Agent': 'MyMovieListApp/1.0 (student-uas-project)',
              'Accept-Language': 'id,en',
            },
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final Map<String, dynamic> data =
            jsonDecode(response.body) as Map<String, dynamic>;
        final String? displayName = data['display_name'] as String?;
        if (displayName != null && displayName.trim().isNotEmpty) {
          return displayName;
        }
      }
    } catch (_) {
      // Fallback ke koordinat bila offline atau layanan Nominatim gagal.
    }
    return 'Lokasi (${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)})';
  }

  void _konfirmasiPilihLokasi() {
    if (_selectedPoint == null) return;
    final String nama = _namaController.text.trim().isEmpty
        ? 'Lokasi Nonton'
        : _namaController.text.trim();
    final String address =
        _selectedAddress ??
        '(${_selectedPoint!.latitude.toStringAsFixed(5)}, ${_selectedPoint!.longitude.toStringAsFixed(5)})';

    Navigator.pop(context, <String, dynamic>{
      'nama': nama,
      'address': address,
      'latitude': _selectedPoint!.latitude,
      'longitude': _selectedPoint!.longitude,
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final LatLng center =
        widget.initialCenter ??
        (widget.existingLocations.isNotEmpty
            ? LatLng(
                widget.existingLocations.first.latitude,
                widget.existingLocations.first.longitude,
              )
            : _defaultCenter);

    final List<Marker> markers = [
      for (final loc in widget.existingLocations)
        Marker(
          point: LatLng(loc.latitude, loc.longitude),
          width: 40,
          height: 40,
          child: Tooltip(
            message: '${loc.nama}\n${loc.address}',
            child: const Icon(
              Icons.location_on,
              color: Colors.indigo,
              size: 36,
            ),
          ),
        ),
      if (_selectedPoint != null)
        Marker(
          point: _selectedPoint!,
          width: 44,
          height: 44,
          child: const Icon(
            Icons.add_location_alt,
            color: Colors.red,
            size: 40,
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Lokasi di Peta'),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 13.0,
              onTap: _onMapTap,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.mymovielist.my_movie_list',
              ),
              MarkerLayer(markers: markers),
            ],
          ),
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(Icons.touch_app, color: theme.colorScheme.primary),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Ketuk titik pada peta OpenStreetMap untuk memilih lokasi.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_selectedPoint != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 16,
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _namaController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lokasi / Bioskop (Opsional)',
                          hintText: 'Contoh: CGV PVJ / Rumah',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_isGeocoding)
                        const Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Mengambil alamat lokasi...'),
                          ],
                        )
                      else ...[
                        Text(
                          _selectedAddress ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Lat: ${_selectedPoint!.latitude.toStringAsFixed(6)}, '
                          'Lng: ${_selectedPoint!.longitude.toStringAsFixed(6)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _isGeocoding
                              ? null
                              : _konfirmasiPilihLokasi,
                          icon: const Icon(Icons.check),
                          label: const Text('Gunakan Lokasi Ini'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
