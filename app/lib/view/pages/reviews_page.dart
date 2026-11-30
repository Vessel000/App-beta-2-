import 'package:flutter/material.dart';

import '../../controller/profile_controller.dart';
import '../../model/movie.dart';
import '../../model/repositories/review_repository.dart';
import '../../model/review.dart';
import '../../model/review_stats.dart';
import '../theme/app_theme.dart';
import '../widgets/cine_widgets.dart';
import 'movie_review_page.dart';

// Tela "Reviews": lista as avaliações do filme.
// Quem pode EDITAR e REMOVER cada uma é decidido pelo ProfileController.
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
  final List<String> _tabs = ['Todas', 'Mais recentes', 'Extremas verificadas'];
  int _tab = 0; // aba escolhida

  // Abre o formulário no modo edição e, ao voltar, redesenha a lista.
  Future<void> _edit(Review review) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => MovieReviewPage(
        movie: widget.movie,
        reviewRepository: widget.reviewRepository,
        profile: widget.profile,
        editingReview: review,
      ),
    ));
    if (mounted) setState(() {});
  }

  // Pergunta se a pessoa tem certeza e, se confirmar, apaga a avaliação.
  Future<void> _remove(Review review) async {
    // showDialog abre a janelinha de confirmação. O <bool> diz que ela devolve
    // true (Remover) ou false (Cancelar). Se tocar fora da janela, devolve null.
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

    // Para se não confirmou (false ou null) ou se a tela já foi fechada
    // enquanto o diálogo estava aberto (mounted).
    if (confirmed != true || !mounted) return;

    widget.reviewRepository.removeReview(review);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Avaliação removida.')),
    );
  }

  // Escolhe quais avaliações aparecem, de acordo com a aba.
  List<Review> _visibleReviews(List<Review> all) {
    if (_tab == 1) {
      // Mais recentes: ordena pela data, da mais nova para a mais antiga.
      final sorted = List.of(all); // cópia, para não alterar a lista original
      sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return sorted;
    }
    if (_tab == 2) {
      // Extremas verificadas: só as de nota extrema.
      return all.where((review) => review.isExtreme).toList();
    }
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.reviewRepository.reviewsForMovie(widget.movie.id);
    final stats = ReviewStats(all);
    final reviews = _visibleReviews(all);

    String summary = 'Sem avaliações ainda';
    if (stats.count > 0) {
      final word = stats.count == 1 ? 'avaliação' : 'avaliações';
      summary = '${formatRating(stats.average)} de 5 · ${stats.count} $word';
    }

    final children = <Widget>[
      Text(
        widget.movie.title,
        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      Text(summary, style: AppText.muted13),
      const SizedBox(height: 16),
      _buildTabs(),
      const SizedBox(height: 16),
    ];

    if (reviews.isEmpty) {
      children.add(const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            'Nenhuma avaliação por aqui.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ));
    }

    for (final review in reviews) {
      children.add(_ReviewCard(
        review: review,
        // As regras de permissão ficam no ProfileController.
        canEdit: widget.profile.canEdit(review),
        canDelete: widget.profile.canDelete(review),
        onEdit: () => _edit(review),
        onDelete: () => _remove(review),
      ));
    }

    children.add(const SizedBox(height: 12));
    children.add(const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.verified_user_outlined, size: 14, color: AppColors.amber),
        SizedBox(width: 8),
        Text('O selo valida o contexto, não a opinião.', style: AppText.muted11),
      ],
    ));

    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: children,
      ),
    );
  }

  Widget _buildTabs() {
    final chips = <Widget>[];
    for (int i = 0; i < _tabs.length; i++) {
      chips.add(ToggleChip(
        label: _tabs[i],
        selected: _tab == i,
        onTap: () => setState(() => _tab = i),
      ));
      chips.add(const SizedBox(width: 10));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: chips),
    );
  }
}

// Card de uma avaliação.
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.review,
    required this.canEdit,
    required this.canDelete,
    required this.onEdit,
    required this.onDelete,
  });

  final Review review;
  final bool canEdit; // mostra o botão Editar?
  final bool canDelete; // mostra o botão Remover?
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.forRating(review.stars); // cor da nota

    final children = <Widget>[
      // Autor e data à esquerda, nota à direita.
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  review.author,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(timeAgo(review.createdAt), style: AppText.muted11),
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
      Text(review.comment, style: const TextStyle(fontSize: 14, height: 1.4)),
    ];

    if (review.isExtreme) {
      children.add(const SizedBox(height: 12));
      children.add(const Row(
        children: [
          Icon(Icons.verified_user_outlined, size: 14, color: AppColors.textSecondary),
          SizedBox(width: 8),
          Text('Nota extrema verificada', style: AppText.muted11),
        ],
      ));
    }

    // Última linha: critérios à esquerda e botões à direita.
    final bottom = <Widget>[
      Expanded(
        child: Text(
          // join une os itens da lista em um texto só: "Roteiro · Direção"
          review.criteria.join(' · '),
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
        ),
      ),
    ];
    if (canDelete) {
      bottom.add(_ActionButton(
        icon: Icons.delete_outline,
        label: 'Remover',
        color: AppColors.red,
        onTap: onDelete,
      ));
    }
    if (canEdit) {
      bottom.add(_ActionButton(
        icon: Icons.edit_outlined,
        label: 'Editar',
        color: AppColors.textSecondary,
        onTap: onEdit,
      ));
    }
    children.add(const SizedBox(height: 8));
    children.add(Row(children: bottom));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

// Botãozinho com ícone e texto (usado para Editar e Remover).
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: color, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
