/// Halaman Komunitas & Agenda Nobar real-time menggunakan StreamBuilder dan Cloud Firestore (Modul 13).
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/controllers/firestore_controller.dart';
import 'package:my_movie_list/controllers/lokasi_controller.dart';
import 'package:my_movie_list/models/catatan_nobar.dart';
import 'package:my_movie_list/models/lokasi_place.dart';
import 'package:my_movie_list/pages/pilih_lokasi_map_page.dart';

class KomunitasFirestorePage extends StatelessWidget {
  const KomunitasFirestorePage({super.key});

  void _bukaFormNobar(
    BuildContext context,
    FirestoreController controller, {
    CatatanNobar? item,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FormNobarSheet(
        controller: controller,
        item: item,
      ),
    );
  }

  void _konfirmasiHapus(
    BuildContext context,
    FirestoreController controller,
    CatatanNobar item,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text(
          'Hapus catatan nobar "${item.judulFilm}" dari Cloud Firestore?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('BATAL'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () {
              Navigator.pop(ctx);
              controller.deleteCatatan(item.id);
            },
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FirestoreController controller = Get.find<FirestoreController>();
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Komunitas Nobar'),
      ),
      body: StreamBuilder<List<CatatanNobar>>(
        stream: controller.streamCatatan(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_outlined,
                      size: 64,
                      color: Colors.red.shade600,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Firestore Tidak Tersedia',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${snapshot.error}',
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

          final List<CatatanNobar> items = snapshot.data ?? [];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.forum_outlined,
                      size: 64,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum Ada Catatan Nobar',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Bagikan rencana nonton bareng atau ulasan singkat secara real-time dengan menekan tombol +.',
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
            itemCount: items.length,
            itemBuilder: (context, index) {
              final CatatanNobar item = items[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.judulFilm,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            FilmController.formatTanggal(item.updatedAt),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Oleh: ${item.pengirim}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (item.catatan.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(item.catatan),
                      ],
                      if (item.lokasiAlamat != null &&
                          item.lokasiAlamat!.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                item.lokasiAlamat!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () =>
                                _bukaFormNobar(context, controller, item: item),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Edit'),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                _konfirmasiHapus(context, controller, item),
                            icon: Icon(
                              Icons.delete_outline,
                              size: 16,
                              color: Colors.red.shade700,
                            ),
                            label: Text(
                              'Delete',
                              style: TextStyle(color: Colors.red.shade700),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaFormNobar(context, controller),
        tooltip: 'Tambah Catatan Nobar',
        child: const Icon(Icons.add_comment),
      ),
    );
  }
}

class _FormNobarSheet extends StatefulWidget {
  final FirestoreController controller;
  final CatatanNobar? item;

  const _FormNobarSheet({required this.controller, this.item});

  @override
  State<_FormNobarSheet> createState() => _FormNobarSheetState();
}

class _FormNobarSheetState extends State<_FormNobarSheet> {
  final LokasiController _lokasiC = Get.find<LokasiController>();
  late final TextEditingController _judulCtrl;
  late final TextEditingController _pengirimCtrl;
  late final TextEditingController _catatanCtrl;

  String? _lokasiAlamat;
  double? _lokasiLat;
  double? _lokasiLng;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    _judulCtrl = TextEditingController(text: widget.item?.judulFilm ?? '');
    _pengirimCtrl = TextEditingController(text: widget.item?.pengirim ?? '');
    _catatanCtrl = TextEditingController(text: widget.item?.catatan ?? '');
    _lokasiAlamat = widget.item?.lokasiAlamat;
    _lokasiLat = widget.item?.lokasiLat;
    _lokasiLng = widget.item?.lokasiLng;
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _pengirimCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihLokasiPeta() async {
    final Map<String, dynamic>? result =
        await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute<Map<String, dynamic>>(
        builder: (_) => PilihLokasiMapPage(
          existingLocations: _lokasiC.daftarLokasi.toList(),
        ),
      ),
    );
    if (result != null && mounted) {
      final String address = (result['address'] as String?) ?? '';
      final double lat = (result['latitude'] as num).toDouble();
      final double lng = (result['longitude'] as num).toDouble();
      final String nama = (result['nama'] as String?) ?? 'Lokasi Nobar';

      setState(() {
        _lokasiAlamat = address;
        _lokasiLat = lat;
        _lokasiLng = lng;
      });

      await _lokasiC.tambahLokasi(
        LokasiPlace(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          nama: nama,
          address: address,
          latitude: lat,
          longitude: lng,
          createdAt: DateTime.now(),
        ),
      );
    }
  }

  Future<void> _submit() async {
    final String judul = _judulCtrl.text.trim();
    if (judul.isEmpty) {
      Get.snackbar(
        'Validasi',
        'Judul film wajib diisi.',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final CatatanNobar data = CatatanNobar(
      id: widget.item?.id ?? '',
      judulFilm: judul,
      pengirim: _pengirimCtrl.text.trim().isEmpty
          ? 'Mahasiswa'
          : _pengirimCtrl.text.trim(),
      catatan: _catatanCtrl.text.trim(),
      lokasiAlamat: _lokasiAlamat,
      lokasiLat: _lokasiLat,
      lokasiLng: _lokasiLng,
      updatedAt: DateTime.now(),
    );

    Navigator.pop(context);
    if (_isEdit) {
      await widget.controller.updateCatatan(data);
    } else {
      await widget.controller.tambahCatatan(data);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEdit ? 'Edit Catatan Nobar' : 'Tambah Catatan Nobar',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _judulCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul Film',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pengirimCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Pengirim',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _catatanCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan / Jadwal Nobar',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.location_on_outlined),
              title: const Text('Lokasi Nobar'),
              subtitle: Text(
                _lokasiAlamat ?? 'Belum dipilih (opsional)',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: OutlinedButton.icon(
                onPressed: _pilihLokasiPeta,
                icon: const Icon(Icons.map_outlined, size: 18),
                label: const Text('Peta'),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('BATAL'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _submit,
                  child: Text(_isEdit ? 'PERBARUI' : 'SIMPAN'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
