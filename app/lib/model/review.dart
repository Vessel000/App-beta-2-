class Review {
  const Review({
    required this.movieId, // A qual filme pertence
    required this.author, // O autor que escreveu a review
    required this.stars, // A nota dada
    required this.comment, // Contéudo
    required this.createdAt, // Data de criação
    this.criteria = const [],
  });

  final String movieId;

  final String author;
  final double stars;
  final String comment;
  final DateTime createdAt;

  // Critérios que sustentam a nota (Roteiro, Atuação, Direção...)
  final List<String> criteria;

  bool get isExtreme => stars <= 1.5 || stars >= 4.5; // Verifica se uma nota é extrema ou não (Muito alta ou baixa)
}
