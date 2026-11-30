import 'package:flutter/material.dart';

import 'app.dart';
import 'controller/profile_controller.dart';
import 'model/repositories/movie_catalog_repository.dart';
import 'model/repositories/review_repository.dart';

// Ponto de partida do app.
// Aqui são criados UMA única vez os 3 objetos principais, que depois são
// entregues para as telas: catálogo de filmes, avaliações e perfil.
void main() {
  runApp(FilmReviewApp(
    movieRepository: MovieCatalogRepository(),
    reviewRepository: ReviewRepository(),
    profile: ProfileController(),
  ));
}
