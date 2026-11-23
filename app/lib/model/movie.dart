class Movie {
  const Movie({
    // Instância de um filme:
    required this.id,
    required this.title,
    required this.year,
    required this.synopsis,
    // Opcionais (podem não conter valor nenhum sem prejudicar o painel):
    this.posterUrl,
    this.director,
    this.genre,
    this.duration,
  });

  final String id;
  final String title;
  final int year;
  final String synopsis;
  final String? posterUrl;
  final String? director;
  final String? genre;
  final String? duration;

  // Conecta os dados do Json com o app:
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
