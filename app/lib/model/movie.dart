// Um filme do catálogo (os dados vêm do arquivo assets/data/movies.json).
class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.synopsis,
    this.posterUrl,
    this.director,
    this.genre,
    this.duration,
  });

  final String id;
  final String title;
  final int year;
  final String synopsis;

  // Opcionais: o "?" significa que podem ficar vazios (null) sem quebrar o app.
  final String? posterUrl;
  final String? director;
  final String? genre;
  final String? duration;

  // Transforma um item do JSON em um objeto Movie.
  // "factory" é um construtor que monta o objeto a partir de outros dados.
  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as String,
      title: json['title'] as String,
      year: json['year'] as int,
      synopsis: json['synopsis'] as String,
      posterUrl: json['posterUrl'] as String?,
      director: json['director'] as String?,
      genre: json['genre'] as String?,
      duration: json['duration'] as String?,
    );
  }
}
