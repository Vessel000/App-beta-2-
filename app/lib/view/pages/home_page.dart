import 'package:flutter/material.dart';

import '../../controller/profile_controller.dart';
import '../../model/movie.dart';
import '../../model/repositories/movie_catalog_repository.dart';
import '../../model/repositories/review_repository.dart';
import '../../model/review_stats.dart';
import '../theme/app_theme.dart';
import '../widgets/cine_widgets.dart';
import 'movie_details_page.dart';
import 'movie_selection_page.dart';
import 'profile_page.dart';

// Tela principal: tem a barra de baixo e as 3 abas (Início, Explorar, Perfil).
// Também carrega a lista de filmes uma única vez e entrega para as abas.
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
  List<Movie> _movies = []; // filmes carregados do JSON
  bool _loading = true; // true enquanto lê o arquivo
  bool _loadFailed = false; // true se deu erro ao ler
  int _tab = 0; // aba atual: 0 Início, 1 Explorar, 2 Perfil

  // initState roda uma única vez, quando a tela é criada.
  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  // Lê os filmes do JSON e atualiza a tela quando terminar.
  Future<void> _loadMovies() async {
    try {
      final movies = await widget.movieRepository.getMovies();

      // "mounted" diz se a tela ainda existe. Depois de um await ela pode
      // ter sido fechada, e usar setState nesse caso daria erro.
      if (!mounted) return;
      setState(() {
        _movies = movies;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _loading = false;
      });
    }
  }

  // Abre a tela de detalhes e, quando o usuário voltar, redesenha esta tela
  // para as médias e notas aparecerem atualizadas.
  Future<void> _openMovie(Movie movie) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => MovieDetailsPage(
        movie: movie,
        reviewRepository: widget.reviewRepository,
        profile: widget.profile,
      ),
    ));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Enquanto os filmes carregam (ou se der erro) as abas de filmes mostram
    // uma mensagem no lugar do conteúdo. A aba Perfil funciona sempre.
    Widget? statusMessage;
    if (_loading) {
      statusMessage = const Center(child: CircularProgressIndicator());
    } else if (_loadFailed) {
      statusMessage = const Center(
        child: Text('Não foi possível carregar os filmes.'),
      );
    }

    return Scaffold(
      body: SafeArea(
        // IndexedStack mostra só a aba escolhida, mas mantém todas "vivas".
        // Assim, o texto digitado na busca não se perde ao trocar de aba.
        // (Uma troca simples recriaria a aba do zero a cada vez.)
        child: IndexedStack(
          index: _tab,
          children: [
            // "a ?? b" usa a se não for nulo; senão usa b.
            statusMessage ??
                _HomeTab(
                  movies: _movies,
                  reviewRepository: widget.reviewRepository,
                  onOpenMovie: _openMovie,
                  onSeeAll: () => setState(() => _tab = 1),
                ),
            statusMessage ??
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

// Aba "Início": busca, filtros, filme em destaque e lista da comunidade.
class _HomeTab extends StatefulWidget {
  const _HomeTab({
    required this.movies,
    required this.reviewRepository,
    required this.onOpenMovie,
    required this.onSeeAll,
  });

  final List<Movie> movies;
  final ReviewRepository reviewRepository;
  final void Function(Movie) onOpenMovie; // chamada ao tocar em um filme
  final VoidCallback onSeeAll; // chamada em "Ver todos" e na busca

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  final List<String> _filters = ['Em alta', 'Melhores notas', 'Rigor ativo'];
  int _filter = 0; // filtro escolhido

  // Média e contagem de notas de um filme.
  ReviewStats _statsOf(Movie movie) {
    return ReviewStats(widget.reviewRepository.reviewsForMovie(movie.id));
  }

  // Aplica o filtro escolhido e devolve os filmes que devem aparecer.
  List<Movie> _visibleMovies() {
    // List.of faz uma cópia, para não bagunçar a lista original ao ordenar.
    final list = List.of(widget.movies);

    if (_filter == 1) {
      // Melhores notas: ordena pela média, da maior para a menor.
      // sort recebe uma função que compara dois filmes (a e b);
      // compareTo diz qual deles vem antes.
      list.sort((a, b) => _statsOf(b).average.compareTo(_statsOf(a).average));
    }
    if (_filter == 2) {
      // Rigor ativo: só filmes que já têm avaliações.
      // where mantém apenas os itens que passam no teste.
      return list.where((movie) => _statsOf(movie).count > 0).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final movies = _visibleMovies();

    // A lista da tela é montada com add(): fica fácil de ler passo a passo.
    final children = <Widget>[
      _buildHeader(),
      const SizedBox(height: 16),
      _buildSearchBox(),
      const SizedBox(height: 14),
      _buildFilterChips(),
      const SizedBox(height: 18),
    ];

    if (movies.isEmpty) {
      children.add(const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            'Nenhum filme com avaliações ainda.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ));
    } else {
      // O primeiro filme da lista vira o destaque.
      children.add(_FeaturedCard(
        movie: movies[0],
        stats: _statsOf(movies[0]),
        onTap: () => widget.onOpenMovie(movies[0]),
      ));

      // Os demais vão na lista "Na comunidade".
      if (movies.length > 1) {
        children.add(const SizedBox(height: 24));
        children.add(_buildCommunityHeader());
        children.add(const SizedBox(height: 8));
        for (int i = 1; i < movies.length; i++) {
          final movie = movies[i];
          children.add(MovieListTile(
            movie: movie,
            stats: _statsOf(movie),
            onTap: () => widget.onOpenMovie(movie),
          ));
        }
      }
    }

    children.add(const SizedBox(height: 12));
    children.add(const InfoCard(
      title: 'Menos impulso. Mais cinema.',
      message: 'Notas de 1 e 5 estrelas precisam de critérios e justificativa.',
      tone: Tone.neutral,
    ));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: children,
    );
  }

  Widget _buildHeader() {
    return const Row(
      children: [
        Text('CineCrivo', style: AppText.pageTitle),
        Spacer(), // empurra o sino para a direita
        Icon(Icons.notifications_none, color: AppColors.textSecondary),
      ],
    );
  }

  // Parece um campo de busca, mas é um botão: leva para a aba Explorar,
  // onde a busca de verdade existe.
  Widget _buildSearchBox() {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: widget.onSeeAll,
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

  Widget _buildFilterChips() {
    final chips = <Widget>[];
    for (int i = 0; i < _filters.length; i++) {
      chips.add(ToggleChip(
        label: _filters[i],
        selected: _filter == i,
        onTap: () => setState(() => _filter = i),
      ));
      chips.add(const SizedBox(width: 10));
    }
    // Rolagem horizontal, caso os filtros não caibam na largura da tela.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: chips),
    );
  }

  Widget _buildCommunityHeader() {
    return Row(
      children: [
        const Text('Na comunidade', style: AppText.sectionTitle),
        const Spacer(),
        TextButton(
          onPressed: widget.onSeeAll,
          child: const Text('Ver todos'),
        ),
      ],
    );
  }
}

// Card grande do filme em destaque.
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
    // GestureDetector deixa o card inteiro clicável.
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 230,
          // Stack empilha widgets um sobre o outro (camadas):
          // pôster no fundo, degradê escuro, etiqueta e textos por cima.
          child: Stack(
            fit: StackFit.expand,
            children: [
              MoviePoster(
                movie: movie,
                width: double.infinity,
                height: double.infinity,
                radius: 0,
              ),
              // Degradê de transparente para preto: deixa o texto legível.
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
              // Positioned coloca o widget em um ponto exato do Stack.
              Positioned(
                left: 16,
                top: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                    _buildRatingRow(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Linha com a nota à esquerda e o selo "Média da comunidade" à direita.
  Widget _buildRatingRow() {
    final children = <Widget>[RatingLabel(stats, fontSize: 18)];
    if (stats.count > 0) {
      children.add(const Text(
        '  / 5',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
      ));
    }
    children.add(const Spacer());
    children.add(const Icon(
      Icons.verified_user_outlined,
      size: 14,
      color: AppColors.primary,
    ));
    children.add(const SizedBox(width: 4));
    children.add(const Text(
      'Média da comunidade',
      style: TextStyle(
        color: AppColors.primary,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ));
    return Row(children: children);
  }
}
