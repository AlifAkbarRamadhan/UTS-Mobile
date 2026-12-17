/// Halaman Detail Film yang menampilkan poster, judul besar, chip genre berwarna, rating bintang, tanggal, catatan, serta FAB Kamera.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/models/film.dart';
import 'package:my_movie_list/pages/film_edit_page.dart';
import 'package:my_movie_list/pages/kamera_page.dart';
import 'package:my_movie_list/widgets/kartu_film.dart';

class FilmDetailPage extends StatelessWidget {
  final String filmId;

  const FilmDetailPage({super.key, required this.filmId});

  @override
  Widget build(BuildContext context) {
    final FilmController c = Get.find<FilmController>();
    final ThemeData theme = Theme.of(context);

    return Obx(() {
      final Film? film = c.cariFilmById(filmId);
      if (film == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Detail Film')),
          body: const Center(child: Text('Film tidak ditemukan.')),
        );
      }

      final Color genreColor = FilmController.warnaGenre(film.genre);
      final double bintangPenuh = film.rating / 2.0;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Detail Film'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Film',
              onPressed: () => Get.to(() => FilmEditPage(film: film)),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster / Placeholder dengan Hero animation
              Center(
                child: PosterFilm(
                  film: film,
                  width: double.infinity,
                  height: 260,
                  borderRadius: 18,
                ),
              ),
              const SizedBox(height: 18),

              // Judul Besar
              Text(
                film.judul,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              // Chip Genre Berwarna & Tanggal Tonton
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    label: Text(
                      film.genre,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: genreColor,
                    side: BorderSide.none,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_month_outlined,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        FilmController.formatTanggal(film.tglTonton),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Rating Bintang
              Row(
                children: [
                  ...List.generate(5, (index) {
                    if (bintangPenuh >= index + 1) {
                      return const Icon(
                        Icons.star_rounded,
                        color: Colors.amber,
                        size: 26,
                      );
                    } else if (bintangPenuh >= index + 0.5) {
                      return const Icon(
                        Icons.star_half_rounded,
                        color: Colors.amber,
                        size: 26,
                      );
                    }
                    return const Icon(
                      Icons.star_outline_rounded,
                      color: Colors.amber,
                      size: 26,
                    );
                  }),
                  const SizedBox(width: 10),
                  Text(
                    '${film.rating.toStringAsFixed(1)} / 10.0',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Catatan di dalam Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notes_rounded,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Catatan Menonton',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: Text(
                          film.catatan.trim().isEmpty
                              ? 'Belum ada catatan untuk film ini.'
                              : film.catatan,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Get.to(() => KameraFilmPage(filmId: film.id)),
          icon: const Icon(Icons.camera_alt_rounded),
          label: const Text('Foto Poster'),
        ),
      );
    });
  }
}
