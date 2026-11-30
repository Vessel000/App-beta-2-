import 'package:film_review_flutter/model/review.dart';
import 'package:film_review_flutter/model/review_stats.dart';
import 'package:film_review_flutter/model/review_validator.dart';
import 'package:flutter_test/flutter_test.dart';

// Testes simples das regras do app (não precisam abrir telas).
// Para rodar: flutter test
void main() {
  test('aceita uma avaliação de nota média válida', () {
    final error = ReviewValidator.validate(
      comment: 'Filme bom, gostei da história.',
      stars: 3,
      criteria: [],
      existingReviews: [],
    );
    expect(error, isNull); // null = nenhum erro
  });

  test('recusa nota que não é múltipla de 0,5', () {
    final error = ReviewValidator.validate(
      comment: 'Filme bom, gostei da história.',
      stars: 3.3,
      criteria: [],
      existingReviews: [],
    );
    expect(error, 'Selecione uma nota entre 1 e 5, em intervalos de 0,5.');
  });

  test('nota extrema exige comentário longo', () {
    final error = ReviewValidator.validate(
      comment: 'Muito bom!',
      stars: 5,
      criteria: ['Roteiro', 'Direção'],
      existingReviews: [],
    );
    expect(error, 'Esta nota exige pelo menos 1000 caracteres.');
  });

  test('recusa letras repetidas em excesso', () {
    final error = ReviewValidator.validate(
      comment: 'aaaaaaa bom',
      stars: 3,
      criteria: [],
      existingReviews: [],
    );
    expect(error, 'A avaliação contém letras repetidas em excesso.');
  });

  test('recusa avaliação duplicada (ignora acento e pontuação)', () {
    final existing = Review(
      movieId: 'filme-a',
      author: 'Ana',
      stars: 3,
      comment: 'Filme bom, gostei da história.',
      createdAt: DateTime(2026, 1, 1),
    );
    final error = ReviewValidator.validate(
      comment: 'filme bom gostei da historia',
      stars: 3,
      criteria: [],
      existingReviews: [existing],
    );
    expect(error, 'Você já enviou uma avaliação igual para este filme.');
  });

  test('ReviewStats calcula contagem e média', () {
    final reviews = [
      Review(movieId: 'a', author: 'Ana', stars: 4, comment: 'x', createdAt: DateTime(2026)),
      Review(movieId: 'a', author: 'Bia', stars: 5, comment: 'y', createdAt: DateTime(2026)),
    ];
    final stats = ReviewStats(reviews);
    expect(stats.count, 2);
    expect(stats.average, 4.5);
  });
}
