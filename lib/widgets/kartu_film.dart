/// Widget reusable untuk menampilkan kartu film dan poster film dengan Hero animation.
import 'package:flutter/material.dart';
import 'package:my_movie_list/controllers/film_controller.dart';
import 'package:my_movie_list/models/film.dart';
import 'package:my_movie_list/widgets/platform_image.dart';

/// Widget poster film yang menampilkan foto dari [posterPath] atau placeholder bertema genre.
class PosterFilm extends StatelessWidget {
  final Film film;
  final double width;
  final double height;
  final double borderRadius;
  final bool useHero;

  const PosterFilm({
    super.key,
    required this.film,
    required this.width,
    required this.height,
    this.borderRadius = 10,
    this.useHero = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color genreColor = FilmController.warnaGenre(film.genre);
    final bool hasFile = posterPathExists(film.posterPath);

    final Widget content = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: hasFile
          ? buildPlatformImage(
              film.posterPath!,
              width: width,
              height: height,
              fit: BoxFit.cover,
            )
          : Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    genreColor.withValues(alpha: 0.85),
                    genreColor.withValues(alpha: 0.55),
                  ],
                ),
              ),
              child: Icon(
                Icons.movie_creation_outlined,
                color: Colors.white.withValues(alpha: 0.9),
                size: (width * 0.42).clamp(24.0, 64.0),
              ),
            ),
    );

    if (!useHero) return content;
    return Hero(tag: 'poster_${film.id}', child: content);
  }
}

/// Kartu film reusable untuk daftar vertikal dengan dukungan onTap, onLongPress, dan onDoubleTap.
class KartuFilm extends StatelessWidget {
  final Film film;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onDoubleTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const KartuFilm({
    super.key,
    required this.film,
    required this.onTap,
    required this.onLongPress,
    required this.onDoubleTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final Color genreColor = FilmController.warnaGenre(film.genre);
    final ThemeData theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        onDoubleTap: onDoubleTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PosterFilm(film: film, width: 68, height: 94, borderRadius: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            film.judul,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Colors.amber,
                                size: 16,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                film.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: genreColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: genreColor.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            film.genre,
                            style: TextStyle(
                              color: genreColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              FilmController.formatTanggal(film.tglTonton),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (film.catatan.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        film.catatan,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (film.lokasiAlamat != null &&
                        film.lokasiAlamat!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              film.lokasiAlamat!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (onEdit != null || onDelete != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (onEdit != null)
                            TextButton.icon(
                              onPressed: onEdit,
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: const Text('Edit'),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          if (onDelete != null)
                            TextButton.icon(
                              onPressed: onDelete,
                              icon: Icon(
                                Icons.delete_outline,
                                size: 16,
                                color: Colors.red.shade700,
                              ),
                              label: Text(
                                'Delete',
                                style: TextStyle(color: Colors.red.shade700),
                              ),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                        ],
                      ),
                    ],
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
