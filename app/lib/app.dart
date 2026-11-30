import 'package:flutter/material.dart';

import 'controller/profile_controller.dart';
import 'model/repositories/movie_catalog_repository.dart';
import 'model/repositories/review_repository.dart';
import 'view/pages/home_page.dart';
import 'view/theme/app_theme.dart';

// Widget raiz: configura o tema e define a primeira tela do app.
class FilmReviewApp extends StatelessWidget {
  const FilmReviewApp({
    required this.movieRepository,
    required this.reviewRepository,
    required this.profile,
    super.key,
  });

  final MovieCatalogRepository movieRepository; // catálogo de filmes
  final ReviewRepository reviewRepository; // avaliações
  final ProfileController profile; // quem está usando o app

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineCrivo',
      debugShowCheckedModeBanner: false, // esconde a faixa "DEBUG"
      theme: buildAppTheme(),
      home: HomePage(
        movieRepository: movieRepository,
        reviewRepository: reviewRepository,
        profile: profile,
      ),
    );
  }
}
