/// Tab Daftar Film berisi search bar reaktif, filter genre, opsi sort, ListView film, dan FAB + Dialog tambah film.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/controllers/lokasi_controller.dart';
import 'package:my_movie_list/models/film.dart';
import 'package:my_movie_list/models/lokasi_place.dart';
import 'package:my_movie_list/pages/film_detail_page.dart';
import 'package:my_movie_list/pages/film_edit_page.dart';
import 'package:my_movie_list/pages/pilih_lokasi_map_page.dart';
import 'package:my_movie_list/widgets/chip_filter.dart';
import 'package:my_movie_list/widgets/kartu_film.dart';

class FilmListPage extends StatefulWidget {
  const FilmListPage({super.key});

  @override
  State<FilmListPage> createState() => _FilmListPageState();
}

class _FilmListPageState extends State<FilmListPage> {
  final FilmController _c = Get.find<FilmController>();
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _tampilkanSnackbarTambah() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Mau tambah film?'),
          action: SnackBarAction(
            label: 'TAMBAH',
            onPressed: () => _bukaFormFilm(),
          ),
        ),
      );
  }

  void _bukaFormFilm({Film? film}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _FormFilmBottomSheet(film: film),
    );
  }

  void _konfirmasiHapus(Film film) {
    Get.dialog<void>(
      AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Hapus film ${film.judul}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back<void>(),
            child: const Text('BATAL'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () {
              _c.hapusFilm(film.id);
              Get.back<void>();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Film'),
        actions: [
          Obx(
            () => _c.isLoading.value
                ? const Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar Reaktif (Bonus X.2)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => _c.searchQuery.value = val,
              decoration: InputDecoration(
                hintText: 'Cari judul film...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Obx(
                  () => _c.searchQuery.value.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _c.searchQuery.value = '';
                          },
                        ),
                ),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          // Chip Filter Genre Reaktif
          const ChipFilter(),

          // Opsi Pengurutan (Bonus X.4)
          SizedBox(
            height: 40,
            child: Obx(() {
              final String aktif = _c.sortBy.value;
              final bool asc = _c.sortAsc.value;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _SortChip(
                    label: 'Tanggal',
                    selected: aktif == 'tanggal',
                    ascending: asc,
                    onTap: () => _c.gantiUrutan('tanggal'),
                  ),
                  const SizedBox(width: 8),
                  _SortChip(
                    label: 'Rating',
                    selected: aktif == 'rating',
                    ascending: asc,
                    onTap: () => _c.gantiUrutan('rating'),
                  ),
                  const SizedBox(width: 8),
                  _SortChip(
                    label: 'Judul',
                    selected: aktif == 'judul',
                    ascending: asc,
                    onTap: () => _c.gantiUrutan('judul'),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 4),

          // Daftar Film Reaktif via Obx
          Expanded(
            child: Obx(() {
              final List<Film> films = _c.filmTerfilter;
              if (films.isEmpty) {
                return _EmptyFilmState(
                  adaFilter:
                      _c.filterGenre.value.isNotEmpty ||
                      _c.searchQuery.value.isNotEmpty,
                  onReset: () {
                    _searchController.clear();
                    _c.searchQuery.value = '';
                    _c.filterGenre.value = '';
                  },
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.only(top: 4, bottom: 88),
                itemCount: films.length,
                itemBuilder: (context, index) {
                  final Film film = films[index];
                  return KartuFilm(
                    film: film,
                    onTap: () => Get.to(() => FilmDetailPage(filmId: film.id)),
                    onLongPress: () => Get.to(() => FilmEditPage(film: film)),
                    onDoubleTap: () => _konfirmasiHapus(film),
                    onEdit: () => _bukaFormFilm(film: film),
                    onDelete: () => _konfirmasiHapus(film),
                  );
                },
              );
            }),
          ),

          // Petunjuk gestur singkat
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              'Tap: Detail • Tahan: Edit • Tap 2x: Hapus',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tampilkanSnackbarTambah,
        tooltip: 'Tambah Film',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool ascending;
  final VoidCallback onTap;

  const _SortChip({
    required this.label,
    required this.selected,
    required this.ascending,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(
        selected
            ? (ascending ? Icons.arrow_upward : Icons.arrow_downward)
            : Icons.sort,
        size: 15,
      ),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: selected
          ? Theme.of(context).colorScheme.secondaryContainer
          : null,
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
    );
  }
}

class _EmptyFilmState extends StatelessWidget {
  final bool adaFilter;
  final VoidCallback onReset;

  const _EmptyFilmState({required this.adaFilter, required this.onReset});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(
                  alpha: 0.45,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.movie_filter_outlined,
                size: 56,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              adaFilter ? 'Film tidak ditemukan' : 'Katalog Film Masih Kosong',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              adaFilter ? 'Coba ubah kata kunci pencarian atau filter genre.' : 'Tekan tombol + di pojok kanan bawah untuk menambahkan film pertama Anda.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (adaFilter) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Filter'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// ModalBottomSheet Form untuk menambah atau mengubah data film di SQLite.
class _FormFilmBottomSheet extends StatefulWidget {
  final Film? film;

  const _FormFilmBottomSheet({this.film});

  @override
  State<_FormFilmBottomSheet> createState() => _FormFilmBottomSheetState();
}

class _FormFilmBottomSheetState extends State<_FormFilmBottomSheet> {
  final FilmController _c = Get.find<FilmController>();
  final LokasiController _lokasiC = Get.find<LokasiController>();
  late final TextEditingController _judulController;
  late final TextEditingController _catatanController;

  late final RxString _genreTerpilih;
  late final RxDouble _rating;
  late final Rx<DateTime> _tglTonton;
  final RxnString _errorJudul = RxnString();
  final RxnString _lokasiAlamat = RxnString();
  final RxnDouble _lokasiLat = RxnDouble();
  final RxnDouble _lokasiLng = RxnDouble();

  bool get _isEdit => widget.film != null;

  @override
  void initState() {
    super.initState();
    final Film? f = widget.film;
    _judulController = TextEditingController(text: f?.judul ?? '');
    _catatanController = TextEditingController(text: f?.catatan ?? '');
    _genreTerpilih = (f?.genre ?? FilmController.daftarGenre.first).obs;
    _rating = (f?.rating ?? 7.5).obs;
    _tglTonton = (f?.tglTonton ?? DateTime.now()).obs;
    _lokasiAlamat.value = f?.lokasiAlamat;
    _lokasiLat.value = f?.lokasiLat;
    _lokasiLng.value = f?.lokasiLng;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _tglTonton.value,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      _tglTonton.value = picked;
    }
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
      final String nama = (result['nama'] as String?) ?? 'Lokasi Nonton';

      _lokasiAlamat.value = address;
      _lokasiLat.value = lat;
      _lokasiLng.value = lng;

      // Simpan juga ke daftar lokasi SQLite agar marker peta selalu lengkap.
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

  Future<void> _simpanFilm() async {
    final String judul = _judulController.text.trim();
    if (judul.length < 2) {
      _errorJudul.value = 'Judul wajib diisi minimal 2 karakter';
      _c.tampilkanErrorValidasi('Judul film wajib diisi minimal 2 karakter.');
      return;
    }
    _errorJudul.value = null;

    if (_isEdit) {
      final Film updated = widget.film!.copyWith(
        judul: judul,
        genre: _genreTerpilih.value,
        rating: _rating.value,
        tglTonton: _tglTonton.value,
        catatan: _catatanController.text.trim(),
        lokasiAlamat: _lokasiAlamat.value,
        lokasiLat: _lokasiLat.value,
        lokasiLng: _lokasiLng.value,
      );
      Navigator.pop(context);
      await _c.updateFilm(updated);
    } else {
      final Film filmBaru = Film(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        judul: judul,
        genre: _genreTerpilih.value,
        rating: _rating.value,
        tglTonton: _tglTonton.value,
        catatan: _catatanController.text.trim(),
        lokasiAlamat: _lokasiAlamat.value,
        lokasiLat: _lokasiLat.value,
        lokasiLng: _lokasiLng.value,
      );
      Navigator.pop(context);
      await _c.tambahFilm(filmBaru);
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
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(
              _isEdit ? 'Edit Film' : 'Tambah Film Baru',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // 1. TextField Judul + Validasi inline
            Obx(
              () => TextField(
                controller: _judulController,
                onChanged: (_) {
                  if (_errorJudul.value != null &&
                      _judulController.text.trim().length >= 2) {
                    _errorJudul.value = null;
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Judul Film',
                  hintText: 'Contoh: Inception',
                  errorText: _errorJudul.value,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 2. TextField Catatan (maxLines: 3)
            TextField(
              controller: _catatanController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                hintText: 'Tulis ulasan singkat atau kesan Anda...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // 3. Dropdown Genre (5 pilihan)
            Obx(
              () => InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Genre',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _genreTerpilih.value,
                    isExpanded: true,
                    items: FilmController.daftarGenre
                        .map(
                          (genre) => DropdownMenuItem<String>(
                            value: genre,
                            child: Text(genre),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) _genreTerpilih.value = value;
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 4. Slider Rating (0.0 - 10.0, step 0.5, divisions 20)
            Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Rating',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${_rating.value.toStringAsFixed(1)} / 10.0',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Slider(
                    value: _rating.value,
                    min: 0.0,
                    max: 10.0,
                    divisions: 20,
                    label: _rating.value.toStringAsFixed(1),
                    onChanged: (val) => _rating.value = val,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),

            // 5. DatePicker Tanggal Tonton
            Obx(
              () => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Tanggal Tonton'),
                subtitle: Text(FilmController.formatTanggal(_tglTonton.value)),
                trailing: OutlinedButton(
                  onPressed: _pilihTanggal,
                  child: const Text('Pilih'),
                ),
              ),
            ),

            // 6. Lokasi Nonton (OpenStreetMap Soal 4 terhubung ke SQLite Soal 1)
            Obx(
              () => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_on_outlined),
                title: const Text('Lokasi Nonton'),
                subtitle: Text(
                  _lokasiAlamat.value ?? 'Belum dipilih (opsional)',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: OutlinedButton.icon(
                  onPressed: _pilihLokasiPeta,
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Peta'),
                ),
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
                  onPressed: _simpanFilm,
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
