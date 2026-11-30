// Uma avaliação feita por um perfil. Depois de criada ela não muda:
// para editar, o app cria uma nova Review e troca a antiga por ela.
class Review {
  const Review({
    required this.movieId,
    required this.author,
    required this.stars,
    required this.comment,
    required this.createdAt,
    this.criteria = const [],
  });

  final String movieId; // A qual filme pertence
  final String author; // Nome de quem escreveu
  final double stars; // Nota de 1 a 5 (de 0,5 em 0,5)
  final String comment; // Conteúdo
  final DateTime createdAt; // Data de criação
  final List<String> criteria; // Critérios (Roteiro, Atuação...)

  // "get" cria uma propriedade calculada: review.isExtreme funciona
  // como um campo, mas o valor é calculado na hora.
  // Nota extrema = muito baixa (até 1,5) ou muito alta (4,5 ou mais).
  bool get isExtreme => stars <= 1.5 || stars >= 4.5;
}
