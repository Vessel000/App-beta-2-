import 'dart:convert';

import 'package:flutter/services.dart';

import '../movie.dart';

// Lê o catálogo de filmes do arquivo assets/data/movies.json.
class MovieCatalogRepository {
  // "async/await": ler um arquivo leva tempo. O "await" espera a leitura
  // terminar sem travar o app, e o resultado vem dentro de um Future.
  Future<List<Movie>> getMovies() async {
    // 1) Lê o arquivo como texto
    final jsonText = await rootBundle.loadString('assets/data/movies.json');

    // 2) Transforma o texto em uma lista de mapas (um mapa por filme)
    final decoded = jsonDecode(jsonText) as List<dynamic>;

    // 3) Transforma cada mapa em um objeto Movie
    final movies = <Movie>[];
    for (final item in decoded) {
      movies.add(Movie.fromJson(item as Map<String, dynamic>));
    }
    return movies;
  }
}
