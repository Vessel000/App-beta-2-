import 'review.dart';

// Calcula a média e a distribuição das notas de um filme.
// É criada na hora, sempre que a tela precisa dos números.
class ReviewStats {
  int count = 0; // Quantidade de avaliações
  double average = 0; // Média das notas (0 se não houver avaliações)

  // Quantas avaliações cada nota inteira (1 a 5) recebeu.
  Map<int, int> buckets = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

  ReviewStats(List<Review> reviews) {
    count = reviews.length;

    double sum = 0;
    for (final review in reviews) {
      sum += review.stars;

      // round() arredonda: 4,5 conta como 5 e 1,5 conta como 2.
      final star = review.stars.round();
      buckets[star] = (buckets[star] ?? 0) + 1;
    }

    if (count > 0) average = sum / count;
  }

  // Fração (de 0 a 1) das avaliações que receberam essa nota.
  // Usada para desenhar as barras de porcentagem.
  double share(int star) {
    if (count == 0) return 0;
    return (buckets[star] ?? 0) / count;
  }
}
