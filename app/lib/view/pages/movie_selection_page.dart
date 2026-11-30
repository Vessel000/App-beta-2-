import 'package:flutter/material.dart';

import '../../model/movie.dart';
import '../../model/repositories/review_repository.dart';
import '../../model/review_stats.dart';
import '../../model/text_utils.dart';
import '../theme/app_theme.dart';
import '../widgets/cine_widgets.dart';

// Aba "Explorar": lista todos os filmes e permite buscar por título ou diretor.
class MovieSelectionPage extends StatefulWidget {
  const MovieSelectionPage({
    required this.movies,
    required this.reviewRepository,
    required this.onMovieSelected,
    super.key,
  });

  final List<Movie> movies;
  final ReviewRepository reviewRepository;
  // ValueChanged<Movie> é só um nome para "função que recebe um Movie".
  final ValueChanged<Movie> onMovieSelected;

  @override
  State<MovieSelectionPage> createState() => _MovieSelectionPageState();
}

class _MovieSelectionPageState extends State<MovieSelectionPage> {
  String _query = ''; // texto digitado na busca

  // Devolve só os filmes cujo título ou diretor contém o texto da busca.
  // simplificarTexto ignora maiúsculas, acentos e hífen: "chloe zhao"
  // encontra "Chloé Zhao". Com a busca vazia, todos os filmes passam.
  List<Movie> _searchResults() {
    final query = simplificarTexto(_query).trim();
    final found = <Movie>[];

    for (final movie in widget.movies) {
      final inTitle = simplificarTexto(movie.title).contains(query);
      // "?? ''" usa um texto vazio quando o filme não tem diretor.
      final inDirector = simplificarTexto(movie.director ?? '').contains(query);

      if (inTitle || inDirector) found.add(movie);
    }
    return found;
  }

  @override
  Widget build(BuildContext context) {
    final movies = _searchResults();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text('Explorar', style: AppText.pageTitle),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Buscar filmes, diretores…',
              prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Expanded faz a lista ocupar todo o espaço que sobrou na tela.
        Expanded(
          child: movies.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhum filme encontrado.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              // ListView.builder cria só os itens que aparecem na tela,
              // o que é mais rápido quando a lista é grande (são 38 filmes).
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: movies.length,
                  itemBuilder: (context, index) {
                    final movie = movies[index];
                    return MovieListTile(
                      movie: movie,
                      stats: ReviewStats(
                        widget.reviewRepository.reviewsForMovie(movie.id),
                      ),
                      onTap: () => widget.onMovieSelected(movie),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
