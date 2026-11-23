import '../review.dart';

abstract class ReviewRepository {
  List<Review> reviewsForMovie(String movieId);
  Future<void> addReview(Review review);
  Future<void> updateReview(Review original, Review updated);
  Future<void> removeReview(Review review);
}

class InMemoryReviewRepository implements ReviewRepository {



  final Map<String, List<Review>> _reviewsByMovie = {};

  @override
  List<Review> reviewsForMovie(String movieId) {
    return List.unmodifiable(_reviewsByMovie[movieId] ?? const <Review>[]);
  }

  bool hasDuplicateReview(
  Review review, {
  Review? ignoreReview,
}) {
  final normalizedText = _normalizeReviewText(review.comment);
  final existing = _reviewsByMovie[review.movieId] ?? const <Review>[];

  return existing.any((savedReview) {
    if (identical(savedReview, ignoreReview)) return false;
    return _normalizeReviewText(savedReview.comment) == normalizedText;
  });
}

// Impedir reviews duplicadas

@override
Future<void> addReview(Review review) async {
  if (hasDuplicateReview(review)) {
    throw StateError('Esta avaliação já foi enviada para este filme.');
  }

  (_reviewsByMovie[review.movieId] ??= []).insert(0, review);
}

@override
Future<void> updateReview(Review original, Review updated) async {
  final movieReviews = _reviewsByMovie[original.movieId];

  if (movieReviews == null) {
    throw StateError('Avaliação não encontrada.');
  }

  final index = movieReviews.indexWhere(
    (savedReview) => identical(savedReview, original),
  );

  if (index == -1) {
    throw StateError('Avaliação não encontrada.');
  }

  if (hasDuplicateReview(updated, ignoreReview: original)) {
    throw StateError('Já existe uma avaliação igual para este filme.');
  }

  movieReviews[index] = updated;
}

@override
Future<void> removeReview(Review review) async {
  final movieReviews = _reviewsByMovie[review.movieId];
  final index = movieReviews?.indexWhere(
        (savedReview) => identical(savedReview, review),
      ) ??
      -1;

  if (movieReviews == null || index == -1) {
    throw StateError('Avaliação não encontrada.');
  }

  movieReviews.removeAt(index);
}
  
  
}

String _normalizeReviewText(String text) {
  var result = text.toLowerCase().trim();

  const accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a',
    'é': 'e', 'ê': 'e',
    'í': 'i',
    'ó': 'o', 'ô': 'o', 'õ': 'o',
    'ú': 'u',
    'ç': 'c',
  };

  accents.forEach((accent, replacement) {
    result = result.replaceAll(accent, replacement);
  });

  // Ignora espaços e pontuação: "Ótimo filme!" e "otimo filme"
  // contam como o mesmo texto.
  return result.replaceAll(RegExp(r'[^a-z0-9]'), '');
}

// Detector de reviews falsas:

class ReviewValidator {
  static String? validate({
    required String comment,
    required double stars,
    required List<Review> existingReviews,
    Review? editingReview,
  }) {
    final text = comment.trim();
    final length = text.length;

    if (stars < 1 || stars > 5 || (stars * 2) % 1 != 0) {
      return 'Selecione uma nota entre 1 e 5, em intervalos de 0,5.';
    }

    if (stars <= 1.5 || stars >= 4.5) {
      if (length < 1000) {
        return 'Esta nota exige pelo menos 1000 caracteres.';
      }
    } else if (length > 100) {
      return 'Esta nota permite no máximo 100 caracteres.';
    }

    final letters = _foldReviewText(text)
        .replaceAll(RegExp(r'[^a-z]'), '');

    if (letters.isEmpty) {
      return 'A avaliação precisa conter texto.';
    }

    // Rejeita sequências como AAAAAAAA.
    if (RegExp(r'(.)\1{5,}').hasMatch(letters)) {
      return 'A avaliação contém letras repetidas em excesso.';
    }

    final words = _foldReviewText(text)
        .split(RegExp(r'[^a-z]+'))
        .where((word) => word.isNotEmpty)
        .toList();

    final vowels = RegExp(r'[aeiou]').allMatches(letters).length;
    final vowelRatio = vowels / letters.length;

    // Heurística para uma sequência longa sem espaços, como
    // "ASJDHUASHIFJAFFM". Não identifica todos os textos sem sentido.
    if (words.length == 1 &&
        letters.length >= 14 &&
        vowelRatio < 0.30) {
      return 'A avaliação parece ser uma sequência aleatória de letras.';
    }

    // Verificação adicional para textos longos com poucas vogais
    // e sequências incomuns de consoantes.
    final hasLongConsonantSequence =
        RegExp(r'[bcdfghjklmnpqrstvwxyz]{6,}').hasMatch(letters);

    if (letters.length >= 50 &&
        vowelRatio < 0.20 &&
        hasLongConsonantSequence) {
      return 'A avaliação parece conter texto sem sentido.';
    }

    final normalizedText = _normalizeReviewText(text);
    final isDuplicate = existingReviews.any((review) {
      if (identical(review, editingReview)) return false;
      return _normalizeReviewText(review.comment) == normalizedText;
    });

    if (isDuplicate) {
      return 'Você já enviou uma avaliação igual para este filme.';
    }

    return null;
  }
}

String _foldReviewText(String text) {
  var result = text.toLowerCase();

  const accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a',
    'é': 'e', 'ê': 'e',
    'í': 'i',
    'ó': 'o', 'ô': 'o', 'õ': 'o',
    'ú': 'u',
    'ç': 'c',
  };

  accents.forEach((accent, replacement) {
    result = result.replaceAll(accent, replacement);
  });

  return result;
}