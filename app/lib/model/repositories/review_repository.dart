import '../review.dart';

// Guarda as avaliações na memória: elas somem quando o app é fechado.
// (As regras de validação ficam em review_validator.dart.)
class ReviewRepository {
  // Mapa: id do filme -> lista de avaliações daquele filme.
  final Map<String, List<Review>> _reviewsByMovie = {};

  // Avaliações de um filme, da mais nova para a mais antiga.
  List<Review> reviewsForMovie(String movieId) {
    final list = _reviewsByMovie[movieId];
    if (list == null) return [];

    // List.of cria uma cópia: quem chama não consegue bagunçar a lista guardada.
    return List.of(list);
  }

  // Guarda uma avaliação nova.
  void addReview(Review review) {
    final list = _reviewsByMovie[review.movieId] ?? [];

    // insert(0, ...) coloca no começo da lista: a mais recente aparece primeiro.
    list.insert(0, review);
    _reviewsByMovie[review.movieId] = list;
  }

  // Troca uma avaliação pela versão editada, na mesma posição.
  void updateReview(Review original, Review updated) {
    final list = _reviewsByMovie[original.movieId];
    if (list == null) return;

    // indexOf acha a posição do objeto na lista (-1 se não achar).
    final index = list.indexOf(original);
    if (index != -1) list[index] = updated;
  }

  // Apaga uma avaliação.
  void removeReview(Review review) {
    final list = _reviewsByMovie[review.movieId];
    if (list != null) list.remove(review);
  }
}
