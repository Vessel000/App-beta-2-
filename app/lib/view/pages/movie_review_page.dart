import 'package:flutter/material.dart';

import '../../controller/profile_controller.dart';
import '../../model/repositories/review_repository.dart';
import '../../model/movie.dart';
import '../../model/review.dart';
import '../theme/app_theme.dart';
import '../widgets/cine_widgets.dart';

class MovieReviewPage extends StatefulWidget {
  const MovieReviewPage({
    required this.movie,
    required this.reviewRepository,
    required this.profile,
    this.editingReview,
    super.key,
  });

  final Movie movie;
  final ReviewRepository reviewRepository;
  final ProfileController profile;

  /// Quando preenchido, a tela entra em modo de edição.
  final Review? editingReview;

  @override
  State<MovieReviewPage> createState() => _MovieReviewPageState();
}

class _MovieReviewPageState extends State<MovieReviewPage> {
  // Mantenha estes valores iguais aos do ReviewValidator.
  static const _extremeMinChars = 1000;
  static const _regularMaxChars = 5000;
  static const _minCriteria = 2;
  static const _allCriteria = [
    'Roteiro',
    'Atuação',
    'Direção',
    'Fotografia',
    'Ritmo',
  ];

  late final TextEditingController _controller;
  late double _stars;
  final Set<String> _criteria = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    final editing = widget.editingReview;
    _stars = editing?.stars ?? 3;
    _controller = TextEditingController(text: editing?.comment ?? '');
    _criteria.addAll(editing?.criteria ?? const []);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _extreme => _stars <= 1.5 || _stars >= 4.5;
  int get _length => _controller.text.trim().length;
  bool get _lengthOk => _extreme
      ? _length >= _extremeMinChars
      : (_length > 0 && _length <= _regularMaxChars);

  String get _label {
    switch ((_stars * 2).round()) {
      case 2:
        return 'Péssimo · não recomendo';
      case 3:
        return 'Muito ruim';
      case 4:
        return 'Ruim';
      case 5:
        return 'Abaixo do esperado';
      case 6:
        return 'Regular';
      case 7:
        return 'Bom';
      case 8:
        return 'Muito bom';
      case 9:
        return 'Quase perfeito';
      default:
        return 'Excelente · uma experiência excepcional';
    }
  }

  void _setStars(double value) {
    setState(() {
      _stars = value < 1 ? 1 : value;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final comment = _controller.text.trim();
    final original = widget.editingReview;

    final error = ReviewValidator.validate(
      comment: comment,
      stars: _stars,
      existingReviews:
          widget.reviewRepository.reviewsForMovie(widget.movie.id),
      editingReview: original,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    if (_extreme && _criteria.length < _minCriteria) {
      setState(() => _error =
          'Escolha pelo menos $_minCriteria critérios para justificar esta nota.');
      return;
    }

    final review = Review(
      movieId: widget.movie.id,
      // Na edição mantém o autor original.
      author: original?.author ?? widget.profile.name ?? 'Anônimo',
      stars: _stars,
      comment: comment,
      // Mantém a data original quando edita.
      createdAt: original?.createdAt ?? DateTime.now(),
      criteria: _allCriteria.where(_criteria.contains).toList(),
    );

    try {
      if (original == null) {
        await widget.reviewRepository.addReview(review);
      } else {
        await widget.reviewRepository.updateReview(original, review);
      }
    } catch (e) {
      setState(() => _error = e is StateError ? e.message : e.toString());
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
        original == null ? 'Avaliação enviada.' : 'Avaliação atualizada.',
      ),
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final tone = Tone.forRating(_stars);
    final subtitle = movie.director == null
        ? '${movie.year}'
        : '${movie.year} · ${movie.director}';

    return Scaffold(
      appBar: AppBar(title: const Text('Sua avaliação')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              MoviePoster(movie: movie, width: 44, height: 62, radius: 8),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Text(
                'O que você achou?',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${formatRating(_stars)} / 5',
                style: TextStyle(
                  color: tone.fg,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(
              5,
              (i) => _StarBox(
                index: i + 1,
                value: _stars,
                tone: tone,
                onChanged: _setStars,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              _label,
              style: TextStyle(color: tone.fg, fontSize: 13),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Toque na metade esquerda da estrela para meia nota.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ),
          const SizedBox(height: 16),
          if (_extreme)
            InfoCard(
              title: 'Uma nota extrema pede contexto.',
              message:
                  'Para enviar, escolha $_minCriteria ou mais critérios e '
                  'justifique em pelo menos $_extremeMinChars caracteres.',
              tone: tone,
              titleColor: AppColors.textPrimary,
            )
          else
            const InfoCard(
              title: 'Comentário curto.',
              message:
                  'Para esta nota, escreva até $_regularMaxChars caracteres.',
              tone: Tone.neutral,
              titleColor: AppColors.textPrimary,
            ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Text(
                'O que sustenta sua nota?',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${_criteria.length} de ${_allCriteria.length}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final criterion in _allCriteria)
                ToggleChip(
                  label: criterion,
                  selected: _criteria.contains(criterion),
                  showCheck: true,
                  onTap: () => setState(() {
                    if (!_criteria.remove(criterion)) _criteria.add(criterion);
                    _error = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Conte o porquê da sua nota',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 6,
            onChanged: (_) => setState(() => _error = null),
            decoration: const InputDecoration(
              hintText: 'Escreva sua opinião…',
              contentPadding: EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (_lengthOk) ...[
                const Icon(Icons.check_rounded,
                    color: AppColors.green, size: 16),
                const SizedBox(width: 6),
                Text(
                  _extreme ? 'Mínimo atingido' : 'Tamanho adequado',
                  style: const TextStyle(color: AppColors.green, fontSize: 12),
                ),
              ] else if (!_extreme && _length > _regularMaxChars)
                const Text(
                  'Limite excedido',
                  style: TextStyle(color: AppColors.red, fontSize: 12),
                )
              else
                Text(
                  _extreme
                      ? 'Faltam ${_extremeMinChars - _length} caracteres'
                      : 'Escreva um comentário',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              const Spacer(),
              Text(
                _extreme
                    ? '$_length / $_extremeMinChars mín.'
                    : '$_length / $_regularMaxChars máx.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.redBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.redBorder),
              ),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.red, fontSize: 13),
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Text(
            'Seus critérios e sua justificativa ficam públicos.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: ElevatedButton(
            onPressed: _submit,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.editingReview == null
                    ? 'Enviar avaliação'
                    : 'Salvar alterações'),
                const SizedBox(width: 8),
                const Icon(Icons.check_rounded, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Caixa de estrela. Toque na metade esquerda = meia nota, direita = nota cheia.
class _StarBox extends StatelessWidget {
  const _StarBox({
    required this.index,
    required this.value,
    required this.tone,
    required this.onChanged,
  });

  final int index;
  final double value;
  final Tone tone;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = index == value.ceil();
    final IconData icon;
    if (value >= index) {
      icon = Icons.star_rounded;
    } else if (value >= index - 0.5) {
      icon = Icons.star_half_rounded;
    } else {
      icon = Icons.star_rounded;
    }
    final filled = value >= index - 0.5;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: LayoutBuilder(
          builder: (context, constraints) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => onChanged(
              details.localPosition.dx < constraints.maxWidth / 2
                  ? index - 0.5
                  : index.toDouble(),
            ),
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: selected ? tone.bg : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? tone.fg : AppColors.border,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: filled ? tone.fg : AppColors.starEmpty,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
