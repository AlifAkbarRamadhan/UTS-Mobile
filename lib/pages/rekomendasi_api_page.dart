/// Halaman Rekomendasi Film dari REST API mockapi.io (Modul 12: HTTP).
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/http_controller.dart';
import 'package:my_movie_list/models/rekomendasi_film.dart';

class RekomendasiApiPage extends StatelessWidget {
  const RekomendasiApiPage({super.key});

  void _bukaFormRekomendasi(
    BuildContext context,
    HttpController controller, {
    RekomendasiFilm? item,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FormRekomendasiSheet(
        controller: controller,
        item: item,
      ),
    );
  }

  void _konfirmasiHapus(
    BuildContext context,
    HttpController controller,
    RekomendasiFilm item,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Hapus rekomendasi "${item.judul}" dari server API?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('BATAL'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () {
              Navigator.pop(ctx);
              controller.hapusRekomendasi(item.id);
            },
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }

  void _bukaDialogUrl(BuildContext context, HttpController controller) {
    final TextEditingController urlCtrl = TextEditingController(
      text: controller.endpointUrl.value,
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Endpoint MockAPI'),
        content: TextField(
          controller: urlCtrl,
          decoration: const InputDecoration(
            labelText: 'URL Resource mockapi.io',
            hintText: 'https://<project>.mockapi.io/api/v1/rekomendasi_film',
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('BATAL'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              controller.gantiEndpointUrl(urlCtrl.text);
            },
            child: const Text('SIMPAN'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final HttpController controller = Get.find<HttpController>();
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekomendasi API'),
        actions: [
          IconButton(
            tooltip: 'Atur URL MockAPI',
            icon: const Icon(Icons.link),
            onPressed: () => _bukaDialogUrl(context, controller),
          ),
          IconButton(
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchRekomendasi,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Memuat data dari REST API...'),
              ],
            ),
          );
        }

        if (controller.errorMessage.value != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off,
                    size: 64,
                    color: Colors.red.shade600,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Gagal Memuat Data API',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    controller.errorMessage.value!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: controller.fetchRekomendasi,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        if (controller.daftarRekomendasi.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 64,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Data Rekomendasi Kosong',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Belum ada rekomendasi film di server mockapi.io. Tekan + untuk menambahkan.',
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

        return RefreshIndicator(
          onRefresh: controller.fetchRekomendasi,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: controller.daftarRekomendasi.length,
            itemBuilder: (context, index) {
              final RekomendasiFilm item = controller.daftarRekomendasi[index];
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
                              item.judul,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text('${item.genre} • ${item.tahun}'),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      if (item.alasan.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          item.alasan,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () => _bukaFormRekomendasi(
                              context,
                              controller,
                              item: item,
                            ),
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
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaFormRekomendasi(context, controller),
        tooltip: 'Tambah Rekomendasi',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FormRekomendasiSheet extends StatefulWidget {
  final HttpController controller;
  final RekomendasiFilm? item;

  const _FormRekomendasiSheet({required this.controller, this.item});

  @override
  State<_FormRekomendasiSheet> createState() => _FormRekomendasiSheetState();
}

class _FormRekomendasiSheetState extends State<_FormRekomendasiSheet> {
  late final TextEditingController _judulCtrl;
  late final TextEditingController _genreCtrl;
  late final TextEditingController _tahunCtrl;
  late final TextEditingController _alasanCtrl;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    _judulCtrl = TextEditingController(text: widget.item?.judul ?? '');
    _genreCtrl = TextEditingController(text: widget.item?.genre ?? 'Drama');
    _tahunCtrl = TextEditingController(text: widget.item?.tahun ?? '2026');
    _alasanCtrl = TextEditingController(text: widget.item?.alasan ?? '');
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _genreCtrl.dispose();
    _tahunCtrl.dispose();
    _alasanCtrl.dispose();
    super.dispose();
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

    Navigator.pop(context);
    if (_isEdit) {
      await widget.controller.updateRekomendasi(
        RekomendasiFilm(
          id: widget.item!.id,
          judul: judul,
          genre: _genreCtrl.text.trim().isEmpty
              ? 'Drama'
              : _genreCtrl.text.trim(),
          tahun: _tahunCtrl.text.trim().isEmpty
              ? '2026'
              : _tahunCtrl.text.trim(),
          alasan: _alasanCtrl.text.trim(),
        ),
      );
    } else {
      await widget.controller.tambahRekomendasi(
        judul: judul,
        genre: _genreCtrl.text.trim().isEmpty
            ? 'Drama'
            : _genreCtrl.text.trim(),
        tahun: _tahunCtrl.text.trim().isEmpty
            ? '2026'
            : _tahunCtrl.text.trim(),
        alasan: _alasanCtrl.text.trim(),
      );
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
              _isEdit ? 'Edit Rekomendasi API' : 'Tambah Rekomendasi API',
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
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _genreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Genre',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _tahunCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Tahun Rilis',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _alasanCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Alasan Rekomendasi',
                border: OutlineInputBorder(),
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
