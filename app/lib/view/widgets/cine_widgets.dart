import 'package:flutter/material.dart';

import '../../model/movie.dart';
import '../../model/review_stats.dart';
import '../theme/app_theme.dart';

String formatRating(double value) => value.toStringAsFixed(1).replaceAll('.', ',');

String timeAgo(DateTime date) {
  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 1) return 'agora';
  if (diff.inMinutes < 60) return 'há ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'há ${diff.inHours} h';
  if (diff.inDays == 1) return 'há 1 dia';
  return 'há ${diff.inDays} dias';
}

/// Pôster do filme. Se não houver imagem (ou ela falhar), mostra um gradiente.
class MoviePoster extends StatelessWidget {
  const MoviePoster({
    required this.movie,
    this.width,
    this.height,
    this.radius = 12,
    super.key,
  });

  final Movie movie;
  final double? width;
  final double? height;
  final double radius;

  static const _palettes = [
    [Color(0xFFB45309), Color(0xFF1F2937)],
    [Color(0xFF6D28D9), Color(0xFF111827)],
    [Color(0xFF047857), Color(0xFF0F172A)],
    [Color(0xFFBE123C), Color(0xFF1E1B4B)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _palettes[movie.id.hashCode.abs() % _palettes.length];
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: const Center(
        child: Icon(Icons.movie_outlined, color: Colors.white70),
      ),
    );
    final url = movie.posterUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: url == null
            ? fallback
            : Image.asset(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback,
              ),
      ),
    );
  }
}

/// Estrela + nota média (ex.: ★ 4,6).
class RatingLabel extends StatelessWidget {
  const RatingLabel(this.stats, {this.fontSize = 14, super.key});

  final ReviewStats stats;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    if (stats.count == 0) {
      return const Text(
        'Sem notas',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, color: AppColors.amber, size: fontSize + 4),
        const SizedBox(width: 4),
        Text(
          formatRating(stats.average),
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Fileira de 5 estrelas pequenas (suporta meia estrela).
class StarsRow extends StatelessWidget {
  const StarsRow(this.value, {this.size = 16, super.key});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final n = i + 1;
        final IconData icon;
        if (value >= n) {
          icon = Icons.star_rounded;
        } else if (value >= n - 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(
          icon,
          size: size,
          color: value >= n - 0.5 ? AppColors.amber : AppColors.starEmpty,
        );
      }),
    );
  }
}

/// Chip de filtro / critério (selecionado = marrom com texto âmbar).
class ToggleChip extends StatelessWidget {
  const ToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showCheck = false,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.amberBg : AppColors.surfaceAlt,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppColors.amberBorder : Colors.transparent,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected && showCheck) ...[
                const Icon(Icons.check_rounded,
                    size: 14, color: AppColors.amber),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.amber : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card com escudo + título + mensagem (avisos do selo de rigor).
class InfoCard extends StatelessWidget {
  const InfoCard({
    required this.title,
    required this.message,
    this.tone = Tone.amber,
    this.titleColor = AppColors.primary,
    super.key,
  });

  final String title;
  final String message;
  final Tone tone;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tone.bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tone.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_outlined, color: tone.fg, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: titleColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Item de lista de filme (pôster pequeno, título, ano · gênero, nota).
class MovieListTile extends StatelessWidget {
  const MovieListTile({
    required this.movie,
    required this.stats,
    required this.onTap,
    super.key,
  });

  final Movie movie;
  final ReviewStats stats;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle =
        movie.genre == null ? '${movie.year}' : '${movie.year} · ${movie.genre}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                MoviePoster(movie: movie, width: 46, height: 62, radius: 8),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                RatingLabel(stats),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
