/// Tab Beranda dengan Stack layout (header gradient + Card statistik tumpang tindih) dan ListView horizontal 3 film terbaru.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/models/film.dart';
import 'package:my_movie_list/pages/film_detail_page.dart';
import 'package:my_movie_list/pages/profil_page.dart';
import 'package:my_movie_list/utils/statistik.dart';
import 'package:my_movie_list/widgets/kartu_film.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final FilmController c = Get.find<FilmController>();
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stack layout: header gradient + Card statistik tumpang tindih
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: double.infinity,
                  height: 175,
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colorScheme.primary,
                        colorScheme.primaryContainer,
                      ],
                    ),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.local_movies_rounded,
                            color: colorScheme.onPrimary,
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'MyMovieList',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Profil & Pengaturan',
                            onPressed: () => Get.to(() => const ProfilPage()),
                            icon: Icon(
                              Icons.person_outline_rounded,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Obx(() {
                        final String sapaan = c.namaLengkap.value.isEmpty
                            ? 'Katalog film pribadi Anda'
                            : 'Halo, ${c.namaLengkap.value}!';
                        return Text(
                          sapaan,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onPrimary.withValues(alpha: 0.9),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  top: 118,
                  child: Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                      child: Obx(
                        () => Row(
                          children: [
                            _StatItem(
                              icon: Icons.movie_filter_rounded,
                              label: 'Total Film',
                              value: '${c.daftarFilm.length}',
                              color: colorScheme.primary,
                            ),
                            _buildVerticalDivider(theme),
                            _StatItem(
                              icon: Icons.star_rounded,
                              label: 'Rata Rating',
                              value: c.rataRating.toStringAsFixed(2),
                              color: Colors.amber.shade700,
                            ),
                            _buildVerticalDivider(theme),
                            _StatItem(
                              icon: Icons.category_rounded,
                              label: 'Genre Top',
                              value: c.genreTop,
                              color: Colors.teal.shade600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 76),

            // Bagian ListView horizontal 3 film terbaru
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '3 Film Terbaru',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Geser →',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: Obx(() {
                final List<Film> terbaru = c.tigaFilmTerbaru;
                if (terbaru.isEmpty) {
                  return Center(
                    child: Text(
                      'Belum ada film yang dicatat.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: terbaru.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final Film film = terbaru[index];
                    return _KartuFilmHorizontal(
                      film: film,
                      onTap: () =>
                          Get.to(() => FilmDetailPage(filmId: film.id)),
                    );
                  },
                );
              }),
            ),
            const SizedBox(height: 20),

            // Ringkasan Film Favorit (memanfaatkan fungsi filterFavorit dari statistik.dart)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Film Favorit (Rating ≥ 8.5)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Obx(() {
              final List<Film> favorit = filterFavorit(c.daftarFilm, 8.5);
              if (favorit.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    'Belum ada film dengan rating 8.5 ke atas.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }
              return Column(
                children: favorit.take(3).map((film) {
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: PosterFilm(
                      film: film,
                      width: 44,
                      height: 58,
                      borderRadius: 8,
                      useHero: false,
                    ),
                    title: Text(
                      film.judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${film.genre} • ${FilmController.formatTanggal(film.tglTonton)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.amber,
                          size: 18,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          film.rating.toStringAsFixed(1),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    onTap: () => Get.to(() => FilmDetailPage(filmId: film.id)),
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalDivider(ThemeData theme) {
    return Container(
      height: 36,
      width: 1,
      color: theme.dividerColor.withValues(alpha: 0.4),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuFilmHorizontal extends StatelessWidget {
  final Film film;
  final VoidCallback onTap;

  const _KartuFilmHorizontal({required this.film, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SizedBox(
      width: 146,
      child: Card(
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PosterFilm(
                film: film,
                width: 146,
                height: 125,
                borderRadius: 0,
                useHero: false,
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      film.judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            film.genre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: FilmController.warnaGenre(film.genre),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          film.rating.toStringAsFixed(1),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      FilmController.formatTanggal(film.tglTonton),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
