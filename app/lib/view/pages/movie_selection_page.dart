import 'package:flutter/material.dart';

import '../../model/repositories/review_repository.dart';
import '../../model/movie.dart';
import '../../model/review_stats.dart';
import '../theme/app_theme.dart';
import '../widgets/cine_widgets.dart';

/// Aba "Explorar": busca por título ou diretor.
class MovieSelectionPage extends StatefulWidget {
  const MovieSelectionPage({
    required this.movies,
    required this.reviewRepository,
    required this.onMovieSelected,
    super.key,
  });

  final Future<List<Movie>> movies;
  final ReviewRepository reviewRepository;
  final ValueChanged<Movie> onMovieSelected;

  @override
  State<MovieSelectionPage> createState() => _MovieSelectionPageState();
}

class _MovieSelectionPageState extends State<MovieSelectionPage> {
  String _query = '';

  String _normalize(String value) {
    var result = value.toLowerCase();
    const replacements = {
      'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a',
      'é': 'e', 'ê': 'e',
      'í': 'i',
      'ó': 'o', 'ô': 'o', 'õ': 'o',
      'ú': 'u',
      'ç': 'c',
    };
    replacements.forEach((accent, replacement) {
      result = result.replaceAll(accent, replacement);
    });
    return result.trim();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Movie>>(
      future: widget.movies,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Erro ao carregar o catálogo: ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final query = _normalize(_query);
        final filtered = snapshot.data!.where((movie) {
          return _normalize(movie.title).contains(query) ||
              _normalize(movie.director ?? '').contains(query);
        }).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Text(
                'Explorar',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Buscar filmes, diretores…',
                  prefixIcon:
                      Icon(Icons.search, color: AppColors.textSecondary),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: Text(
                        'Nenhum filme encontrado.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final movie = filtered[index];
                        return MovieListTile(
                          movie: movie,
                          stats: ReviewStats(
                            widget.reviewRepository
                                .reviewsForMovie(movie.id),
                          ),
                          onTap: () => widget.onMovieSelected(movie),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
