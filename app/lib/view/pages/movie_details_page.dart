import 'package:flutter/material.dart';

import '../../controller/profile_controller.dart';
import '../../model/repositories/review_repository.dart';
import '../../model/movie.dart';
import '../../model/review_stats.dart';
import '../theme/app_theme.dart';
import '../widgets/cine_widgets.dart';
import 'movie_review_page.dart';
import 'reviews_page.dart';

class MovieDetailsPage extends StatefulWidget {
  const MovieDetailsPage({
    required this.movie,
    required this.reviewRepository,
    required this.profile,
    super.key,
  });

  final Movie movie;
  final ReviewRepository reviewRepository;
  final ProfileController profile;

  @override
  State<MovieDetailsPage> createState() => _MovieDetailsPageState();
}

class _MovieDetailsPageState extends State<MovieDetailsPage> {
  bool _saved = false;

  Future<void> _push(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    if (mounted) setState(() {});
  }

  void _rate() {
    if (!widget.profile.isSignedIn) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Crie seu perfil na aba Perfil para avaliar.'),
      ));
      return;
    }
    _push(MovieReviewPage(
      movie: widget.movie,
      reviewRepository: widget.reviewRepository,
      profile: widget.profile,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final stats = ReviewStats(widget.reviewRepository.reviewsForMovie(movie.id));
    final meta = [
      '${movie.year}',
      if (movie.duration != null) movie.duration!,
    ].join(' · ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do filme'),
        actions: [
          IconButton(
            tooltip: 'Salvar',
            icon: Icon(
              _saved ? Icons.bookmark : Icons.bookmark_border,
              color: _saved ? AppColors.primary : AppColors.textSecondary,
            ),
            onPressed: () => setState(() => _saved = !_saved),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MoviePoster(movie: movie, width: 104, height: 152, radius: 14),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(meta, style: _metaStyle),
                    if (movie.genre != null) ...[
                      const SizedBox(height: 6),
                      Text(movie.genre!, style: _metaStyle),
                    ],
                    if (movie.director != null) ...[
                      const SizedBox(height: 6),
                      Text('Direção de ${movie.director}', style: _metaStyle),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            movie.synopsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          _CommunityCard(stats: stats),
          const SizedBox(height: 14),
          const InfoCard(
            title: '1 ou 5 estrelas? Mostre o porquê.',
            message:
                'Selecione ao menos 2 critérios e escreva um comentário '
                'detalhado. O selo valida o contexto, não a opinião.',
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => _push(ReviewsPage(
                movie: movie,
                reviewRepository: widget.reviewRepository,
                profile: widget.profile,
              )),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Ver reviews'),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: ElevatedButton.icon(
            onPressed: _rate,
            icon: const Icon(Icons.star_rounded),
            label: const Text('Avaliar este filme'),
          ),
        ),
      ),
    );
  }

  static const _metaStyle = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 13,
  );
}

class _CommunityCard extends StatelessWidget {
  const _CommunityCard({required this.stats});
  final ReviewStats stats;

  static const _barColors = {
    5: AppColors.green,
    4: AppColors.amber,
    3: AppColors.amber,
    2: AppColors.amber,
    1: AppColors.red,
  };

  @override
  Widget build(BuildContext context) {
    final hasData = stats.count > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text(
                'Nota da comunidade',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Spacer(),
              Icon(Icons.verified_user_outlined,
                  size: 16, color: AppColors.amber),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        hasData ? formatRating(stats.average) : '—',
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                      const Text(
                        ' /5',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  StarsRow(stats.average),
                  const SizedBox(height: 6),
                  Text(
                    hasData
                        ? '${stats.count} ${stats.count == 1 ? 'nota' : 'notas'}'
                        : 'Sem notas ainda',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    for (var star = 5; star >= 1; star--)
                      _BarRow(
                        star: star,
                        share: stats.share(star),
                        color: _barColors[star]!,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.star,
    required this.share,
    required this.color,
  });

  final int star;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 10,
            child: Text(
              '$star',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LinearProgressIndicator(
              value: share,
              minHeight: 5,
              borderRadius: BorderRadius.circular(3),
              backgroundColor: AppColors.surfaceAlt,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 34,
            child: Text(
              '${(share * 100).round()}%',
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
