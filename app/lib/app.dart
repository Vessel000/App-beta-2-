import 'package:flutter/material.dart';

import 'model/repositories/movie_catalog_repository.dart';
import 'controller/profile_controller.dart';
import 'model/repositories/review_repository.dart';
import 'view/pages/home_page.dart';
import 'view/theme/app_theme.dart';

class FilmReviewApp extends StatefulWidget {
  const FilmReviewApp({super.key});

  @override
  State<FilmReviewApp> createState() => _FilmReviewAppState();
}

class _FilmReviewAppState extends State<FilmReviewApp> {
  // A classe vai instânciar 3 dos objetos mais importantes para o app
  // Sendo eles: O catalogo de filmes, as reviews, e os perfis
  final _movieRepository = MovieCatalogRepository();
  final _reviewRepository = InMemoryReviewRepository();
  final _profile = ProfileController();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineCrivo',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: HomePage(
        movieRepository: _movieRepository,
        reviewRepository: _reviewRepository,
        profile: _profile,
      ),
    );
  }
}
