/// Halaman utama Lokasi (Modul 14: Maps & Place) menampilkan daftar lokasi dengan FAB menuju peta OpenStreetMap.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/lokasi_controller.dart';
import 'package:my_movie_list/models/lokasi_place.dart';
import 'package:my_movie_list/pages/pilih_lokasi_map_page.dart';

class LokasiPage extends StatelessWidget {
  const LokasiPage({super.key});

  Future<void> _bukaPetaLokasi(
    BuildContext context,
    LokasiController controller,
  ) async {
    final Map<String, dynamic>? result =
        await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute<Map<String, dynamic>>(
        builder: (_) => PilihLokasiMapPage(
          existingLocations: controller.daftarLokasi.toList(),
        ),
      ),
    );

    if (result != null) {
      final LokasiPlace place = LokasiPlace(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        nama: (result['nama'] as String?) ?? 'Lokasi Nonton',
        address: (result['address'] as String?) ?? '',
        latitude: (result['latitude'] as num).toDouble(),
        longitude: (result['longitude'] as num).toDouble(),
        createdAt: DateTime.now(),
      );
      await controller.tambahLokasi(place);
    }
  }

  void _konfirmasiHapus(
    BuildContext context,
    LokasiController controller,
    LokasiPlace place,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Hapus lokasi "${place.nama}" dari daftar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('BATAL'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () {
              Navigator.pop(ctx);
              controller.hapusLokasi(place.id);
            },
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final LokasiController controller = Get.find<LokasiController>();
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lokasi Nonton'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.daftarLokasi.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.map_outlined,
                    size: 64,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum Ada Lokasi Tersimpan',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tekan tombol + di kanan bawah untuk memilih lokasi bioskop atau tempat nobar di peta OpenStreetMap.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          itemCount: controller.daftarLokasi.length,
          itemBuilder: (context, index) {
            final LokasiPlace place = controller.daftarLokasi[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.location_on,
                    color: theme.colorScheme.primary,
                  ),
                ),
                title: Text(
                  place.nama,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      place.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lat: ${place.latitude.toStringAsFixed(5)}, '
                      'Lng: ${place.longitude.toStringAsFixed(5)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                trailing: IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                  onPressed: () => _konfirmasiHapus(context, controller, place),
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaPetaLokasi(context, controller),
        tooltip: 'Pilih Lokasi di Peta',
        child: const Icon(Icons.add_location_alt),
      ),
    );
  }
}
