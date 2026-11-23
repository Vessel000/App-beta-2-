import 'package:flutter/material.dart';

import '../../controller/profile_controller.dart';
import '../../model/repositories/review_repository.dart';
import '../../model/movie.dart';
import '../../model/review.dart';
import '../../model/review_stats.dart';
import '../theme/app_theme.dart';
import '../widgets/cine_widgets.dart';
import 'movie_review_page.dart';

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({
    required this.movie,
    required this.reviewRepository,
    required this.profile,
    super.key,
  });

  final Movie movie;
  final ReviewRepository reviewRepository;
  final ProfileController profile;

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  static const _tabs = ['Todas', 'Mais recentes', 'Extremas verificadas'];
  int _tab = 0;

  Future<void> _edit(Review review) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => MovieReviewPage(
        movie: widget.movie,
        reviewRepository: widget.reviewRepository,
        profile: widget.profile,
        editingReview: review,
      ),
    ));
    if (mounted) setState(() {});
  }

  Future<void> _remove(Review review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remover avaliação?'),
        content: const Text('Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await widget.reviewRepository.removeReview(review);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e is StateError ? e.message : e.toString()),
      ));
      return;
    }

    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Avaliação removida.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.reviewRepository.reviewsForMovie(widget.movie.id);
    final stats = ReviewStats(all);

    List<Review> visible;
    switch (_tab) {
      case 1:
        visible = [...all]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case 2:
        visible = all.where((r) => r.isExtreme).toList();
      default:
        visible = all;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            widget.movie.title,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            stats.count == 0
                ? 'Sem avaliações ainda'
                : '${formatRating(stats.average)} de 5 · '
                    '${stats.count} ${stats.count == 1 ? 'avaliação' : 'avaliações'}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++) ...[
                  ToggleChip(
                    label: _tabs[i],
                    selected: _tab == i,
                    onTap: () => setState(() => _tab = i),
                  ),
                  const SizedBox(width: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (visible.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'Nenhuma avaliação por aqui.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
          for (final review in visible)
            _ReviewCard(
              review: review,
              isOwner: widget.profile.isSignedIn &&
                  review.author == widget.profile.name,
              onEdit: () => _edit(review),
              onRemove: () => _remove(review),
            ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified_user_outlined,
                  size: 14, color: AppColors.amber),
              SizedBox(width: 8),
              Text(
                'O selo valida o contexto, não a opinião.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.review,
    required this.isOwner,
    required this.onEdit,
    required this.onRemove,
  });

  final Review review;
  final bool isOwner;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.forRating(review.stars);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.author,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timeAgo(review.createdAt),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.star_rounded, color: tone.fg, size: 18),
              const SizedBox(width: 4),
              Text(
                formatRating(review.stars),
                style: TextStyle(
                  color: tone.fg,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.comment,
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
          if (review.isExtreme) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(Icons.verified_user_outlined,
                    size: 14, color: AppColors.textSecondary),
                SizedBox(width: 8),
                Text(
                  'Nota extrema verificada',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  review.criteria.join(' · '),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ),
              if (isOwner)
                InkWell(
                  onTap: onRemove,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.delete_outline,
                            size: 14, color: AppColors.red),
                        SizedBox(width: 4),
                        Text(
                          'Remover',
                          style: TextStyle(color: AppColors.red, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              if (isOwner)
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_outlined,
                          size: 14, color: AppColors.textSecondary),
                      SizedBox(width: 4),
                      Text(
                        'Editar',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
