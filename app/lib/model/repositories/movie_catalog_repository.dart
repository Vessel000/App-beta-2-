import 'dart:convert';

import 'package:flutter/services.dart';

import '../movie.dart';

class MovieCatalogRepository {
  Future<List<Movie>> getMovies() async {
    final jsonText = await rootBundle.loadString('assets/data/movies.json'); // Lê o arquivo como um texto
    final decoded = jsonDecode(jsonText) as List<dynamic>; // transforma este texto em um mapa (Map)

    return decoded
        .map((item) => Movie.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}