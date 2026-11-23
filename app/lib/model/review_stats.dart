import 'review.dart';

// Calculo de média e distribuição das notas de um filme
class ReviewStats {
  ReviewStats(List<Review> reviews)
      : count = reviews.length, //Quantidade
        average = reviews.isEmpty //Soma das notas dividido por quantidade
            ? 0
            : reviews.fold<double>(0, (sum, r) => sum + r.stars) /
                reviews.length,
        buckets = _buildBuckets(reviews);

  final int count;
  final double average;

  // Quantidade de reviews por estrela inteira (1 a 5). Notas com meia
  // estrela são arredondadas (4,5 conta como 5)
  final Map<int, int> buckets;

  // Fração (0 a 1) de reviews em determinada estrela.
  double share(int star) => count == 0 ? 0 : (buckets[star] ?? 0) / count;

  static Map<int, int> _buildBuckets(List<Review> reviews) {
    final map = {for (var i = 1; i <= 5; i++) i: 0};
    for (final review in reviews) {
      final key = review.stars.round().clamp(1, 5).toInt();
      map[key] = (map[key] ?? 0) + 1;
    }
    return map;
  }
}
