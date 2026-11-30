import 'package:flutter/material.dart';

import '../../controller/profile_controller.dart';
import '../../model/movie.dart';
import '../../model/repositories/review_repository.dart';
import '../../model/review_stats.dart';
import '../theme/app_theme.dart';
import '../widgets/cine_widgets.dart';
import 'movie_review_page.dart';
import 'reviews_page.dart';

// Tela "Detalhes do filme": capa, sinopse, nota da comunidade e botões.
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
  bool _saved = false; // só visual: marca/desmarca o ícone de salvar

  // Abre outra tela e, quando ela for fechada, redesenha esta
  // para a média e as barras aparecerem atualizadas.
  Future<void> _openPage(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => page,
    ));
    if (mounted) setState(() {});
  }

  // Botão "Avaliar este filme": só abre o formulário se houver perfil.
  void _rate() {
    if (!widget.profile.isSignedIn) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Crie seu perfil na aba Perfil para avaliar.'),
      ));
      return;
    }
    _openPage(MovieReviewPage(
      movie: widget.movie,
      reviewRepository: widget.reviewRepository,
      profile: widget.profile,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final stats = ReviewStats(widget.reviewRepository.reviewsForMovie(movie.id));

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
          _buildHeader(movie),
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
            message: 'Selecione ao menos 2 critérios e escreva um comentário '
                'detalhado. O selo valida o contexto, não a opinião.',
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => _openPage(ReviewsPage(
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
      // O botão fica na barra de baixo para ficar sempre visível.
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

  // Pôster à esquerda; título, ano, duração, gênero e diretor à direita.
  Widget _buildHeader(Movie movie) {
    // "2024 · 2h 30min" (a duração só entra se o filme tiver essa informação)
    String meta = '${movie.year}';
    if (movie.duration != null) meta = '$meta · ${movie.duration}';

    final info = <Widget>[
      Text(
        movie.title,
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
      const SizedBox(height: 12),
      Text(meta, style: AppText.muted13),
    ];
    final genre = movie.genre;
    if (genre != null) {
      info.add(const SizedBox(height: 6));
      info.add(Text(genre, style: AppText.muted13));
    }
    final director = movie.director;
    if (director != null) {
      info.add(const SizedBox(height: 6));
      info.add(Text('Direção de $director', style: AppText.muted13));
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MoviePoster(movie: movie, width: 104, height: 152, radius: 14),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: info,
          ),
        ),
      ],
    );
  }
}

// Card "Nota da comunidade": média grande, estrelas e barras por nota.
class _CommunityCard extends StatelessWidget {
  const _CommunityCard({required this.stats});

  final ReviewStats stats;

  // Cor da barra: 5 estrelas verde, 1 estrela vermelha, o resto âmbar.
  Color _barColor(int star) {
    if (star == 5) return AppColors.green;
    if (star == 1) return AppColors.red;
    return AppColors.amber;
  }

  @override
  Widget build(BuildContext context) {
    final hasData = stats.count > 0;

    // Uma barra para cada nota, de 5 até 1.
    final bars = <Widget>[];
    for (int star = 5; star >= 1; star--) {
      bars.add(_BarRow(
        star: star,
        share: stats.share(star),
        color: _barColor(star),
      ));
    }

    String notesText = 'Sem notas ainda';
    if (hasData) {
      notesText = stats.count == 1 ? '1 nota' : '${stats.count} notas';
    }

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
              Icon(Icons.verified_user_outlined, size: 16, color: AppColors.amber),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // Lado esquerdo: média, estrelas e quantidade de notas.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    // baseline alinha o "/5" pela linha de base do número grande.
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
                  Text(notesText, style: AppText.muted11),
                ],
              ),
              const SizedBox(width: 20),
              // Lado direito: as barras.
              Expanded(child: Column(children: bars)),
            ],
          ),
        ],
      ),
    );
  }
}

// Uma linha do gráfico: número da estrela, barra e porcentagem.
class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.star,
    required this.share,
    required this.color,
  });

  final int star;
  final double share; // de 0 a 1
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 10, child: Text('$star', style: AppText.muted11)),
          const SizedBox(width: 8),
          Expanded(
            // A barra se enche conforme o valor (de 0 a 1).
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
              style: AppText.muted11,
            ),
          ),
        ],
      ),
    );
  }
}
