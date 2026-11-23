import 'package:flutter/material.dart';

import '../../model/repositories/movie_catalog_repository.dart';
import '../../controller/profile_controller.dart';
import '../../model/repositories/review_repository.dart';
import '../../model/movie.dart';
import '../../model/review_stats.dart';
import '../theme/app_theme.dart';
import '../widgets/cine_widgets.dart';
import 'movie_details_page.dart';
import 'movie_selection_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    required this.movieRepository,
    required this.reviewRepository,
    required this.profile,
    super.key,
  });

  final MovieCatalogRepository movieRepository;
  final ReviewRepository reviewRepository;
  final ProfileController profile;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Future<List<Movie>> _movies = widget.movieRepository.getMovies();
  int _tab = 0;

  Future<void> _openMovie(Movie movie) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => MovieDetailsPage(
        movie: movie,
        reviewRepository: widget.reviewRepository,
        profile: widget.profile,
      ),
    ));
    // Atualiza notas/médias ao voltar.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            _HomeTab(
              movies: _movies,
              reviewRepository: widget.reviewRepository,
              onOpenMovie: _openMovie,
              onSeeAll: () => setState(() => _tab = 1),
            ),
            MovieSelectionPage(
              movies: _movies,
              reviewRepository: widget.reviewRepository,
              onMovieSelected: _openMovie,
            ),
            ProfilePage(profile: widget.profile),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Início',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Explorar',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab({
    required this.movies,
    required this.reviewRepository,
    required this.onOpenMovie,
    required this.onSeeAll,
  });

  final Future<List<Movie>> movies;
  final ReviewRepository reviewRepository;
  final ValueChanged<Movie> onOpenMovie;
  final VoidCallback onSeeAll;

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  static const _filters = ['Em alta', 'Melhores notas', 'Rigor ativo'];
  int _filter = 0;

  ReviewStats _stats(Movie movie) =>
      ReviewStats(widget.reviewRepository.reviewsForMovie(movie.id));

  List<Movie> _apply(List<Movie> all) {
    final list = [...all];
    if (_filter == 1) {
      // Melhores notas: maior média primeiro.
      list.sort((a, b) => _stats(b).average.compareTo(_stats(a).average));
    } else if (_filter == 2) {
      // Rigor ativo: só filmes que já têm avaliações.
      return list.where((m) => _stats(m).count > 0).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Movie>>(
      future: widget.movies,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Não foi possível carregar os filmes.'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final movies = _apply(snapshot.data!);

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Row(
              children: [
                Text(
                  'CineCrivo',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Spacer(),
                Icon(Icons.notifications_none, color: AppColors.textSecondary),
              ],
            ),
            const SizedBox(height: 16),
            _SearchBox(onTap: widget.onSeeAll),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < _filters.length; i++) ...[
                    ToggleChip(
                      label: _filters[i],
                      selected: _filter == i,
                      onTap: () => setState(() => _filter = i),
                    ),
                    const SizedBox(width: 10),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (movies.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'Nenhum filme com avaliações ainda.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              )
            else ...[
              _FeaturedCard(
                movie: movies.first,
                stats: _stats(movies.first),
                onTap: () => widget.onOpenMovie(movies.first),
              ),
              if (movies.length > 1) ...[
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Text(
                      'Na comunidade',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: widget.onSeeAll,
                      child: const Text('Ver todos'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final movie in movies.skip(1))
                  MovieListTile(
                    movie: movie,
                    stats: _stats(movie),
                    onTap: () => widget.onOpenMovie(movie),
                  ),
              ],
            ],
            const SizedBox(height: 12),
            const InfoCard(
              title: 'Menos impulso. Mais cinema.',
              message:
                  'Notas de 1 e 5 estrelas precisam de critérios e justificativa.',
              tone: Tone.neutral,
            ),
          ],
        );
      },
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.search, color: AppColors.textSecondary),
              SizedBox(width: 12),
              Text(
                'Buscar filmes, diretores…',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    required this.movie,
    required this.stats,
    required this.onTap,
  });

  final Movie movie;
  final ReviewStats stats;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 230,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MoviePoster(
                movie: movie,
                width: double.infinity,
                height: double.infinity,
                radius: 0,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xE6000000)],
                    stops: [0.35, 1],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                top: 16,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xCC17171E),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'EM DESTAQUE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        RatingLabel(stats, fontSize: 18),
                        if (stats.count > 0)
                          const Text(
                            '  / 5',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        const Spacer(),
                        const Icon(Icons.verified_user_outlined,
                            size: 14, color: AppColors.primary),
                        const SizedBox(width: 4),
                        const Text(
                          'Média da comunidade',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
