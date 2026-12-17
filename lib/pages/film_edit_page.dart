/// Halaman Edit Film dengan form pre-filled, validasi judul, serta tombol BATAL dan PERBARUI.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/models/film.dart';

class FilmEditPage extends StatefulWidget {
  final Film film;

  const FilmEditPage({super.key, required this.film});

  @override
  State<FilmEditPage> createState() => _FilmEditPageState();
}

class _FilmEditPageState extends State<FilmEditPage> {
  final FilmController _c = Get.find<FilmController>();
  late final TextEditingController _judulController;
  late final TextEditingController _catatanController;

  late final RxString _genreTerpilih;
  late final RxDouble _rating;
  late final Rx<DateTime> _tglTonton;
  final RxnString _errorJudul = RxnString();

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(text: widget.film.judul);
    _catatanController = TextEditingController(text: widget.film.catatan);
    _genreTerpilih = widget.film.genre.obs;
    _rating = widget.film.rating.obs;
    _tglTonton = widget.film.tglTonton.obs;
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

  Future<void> _perbaruiFilm() async {
    final String judul = _judulController.text.trim();
    if (judul.length < 2) {
      _errorJudul.value = 'Judul wajib diisi minimal 2 karakter';
      _c.tampilkanErrorValidasi('Judul film wajib diisi minimal 2 karakter.');
      return;
    }
    _errorJudul.value = null;

    final Film filmTerbaru = widget.film.copyWith(
      judul: judul,
      genre: _genreTerpilih.value,
      rating: _rating.value,
      tglTonton: _tglTonton.value,
      catatan: _catatanController.text.trim(),
    );

    await _c.updateFilm(filmTerbaru);
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Film')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                  errorText: _errorJudul.value,
                  prefixIcon: const Icon(Icons.movie_outlined),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _catatanController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                prefixIcon: Icon(Icons.notes_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            Obx(
              () => InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Genre',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value:
                        FilmController.daftarGenre.contains(
                          _genreTerpilih.value,
                        )
                        ? _genreTerpilih.value
                        : FilmController.daftarGenre.first,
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
            const SizedBox(height: 14),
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
            const SizedBox(height: 6),
            Obx(
              () => Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Tanggal Tonton'),
                  subtitle: Text(
                    FilmController.formatTanggal(_tglTonton.value),
                  ),
                  trailing: OutlinedButton(
                    onPressed: _pilihTanggal,
                    child: const Text('Ubah'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back<void>(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('BATAL'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(
                    () => FilledButton(
                      onPressed: _c.isLoading.value ? null : _perbaruiFilm,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _c.isLoading.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('PERBARUI'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
