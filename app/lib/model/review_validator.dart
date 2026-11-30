import 'review.dart';
import 'text_utils.dart';

// Regras de uma avaliação, todas em um único lugar.
// Para mudar um limite basta mudar AQUI: a tela de avaliação usa estes mesmos valores.
class ReviewRules {
  // Notas extremas (de 1 a 1,5 e de 4,5 a 5): comentário de no MÍNIMO este tamanho.
  static const int extremeMinChars = 1000;

  // Demais notas: comentário de no MÁXIMO este tamanho.
  static const int regularMaxChars = 5000;

  // Notas extremas também exigem pelo menos esta quantidade de critérios.
  static const int minCriteria = 2;

  // Critérios que a pessoa pode marcar.
  static const List<String> criteria = [
    'Roteiro',
    'Atuação',
    'Direção',
    'Fotografia',
    'Ritmo',
  ];
}

// Confere se uma avaliação pode ser enviada.
class ReviewValidator {
  // Devolve a mensagem de erro, ou null se estiver tudo certo.
  //
  // "static" permite chamar direto: ReviewValidator.validate(...),
  // sem precisar criar um objeto antes.
  static String? validate({
    required String comment,
    required double stars,
    required List<String> criteria,
    required List<Review> existingReviews,
    Review? editingReview, // preenchido só quando está editando
  }) {
    final text = comment.trim();
    final isExtreme = stars <= 1.5 || stars >= 4.5;

    // 1) A nota precisa estar entre 1 e 5, de meio em meio ponto.
    // O operador % devolve o resto da divisão: (stars * 2) % 1 só é diferente
    // de 0 quando a nota NÃO é múltipla de 0,5 (por exemplo, 3,3).
    if (stars < 1 || stars > 5 || (stars * 2) % 1 != 0) {
      return 'Selecione uma nota entre 1 e 5, em intervalos de 0,5.';
    }

    // 2) Tamanho do comentário.
    if (isExtreme && text.length < ReviewRules.extremeMinChars) {
      return 'Esta nota exige pelo menos ${ReviewRules.extremeMinChars} caracteres.';
    }
    if (!isExtreme && text.length > ReviewRules.regularMaxChars) {
      return 'Esta nota permite no máximo ${ReviewRules.regularMaxChars} caracteres.';
    }

    // 3) O comentário precisa ter pelo menos uma letra.
    final letters = soLetras(text);
    if (letters.isEmpty) {
      return 'A avaliação precisa conter texto.';
    }

    // 4) Mesma letra 6 vezes seguidas (ex.: "aaaaaa").
    if (_hasRepeatedLetter(letters)) {
      return 'A avaliação contém letras repetidas em excesso.';
    }

    // 5) Textos que parecem teclado aleatório. A ideia é contar as vogais:
    // texto de verdade tem bastante vogal; "asjdhuashifj" quase não tem.
    // É uma heurística (um palpite): não pega todo texto sem sentido.
    final vowelRatio = _countVowels(letters) / letters.length;

    // Uma palavra só, longa e com poucas vogais.
    if (contarPalavras(text) == 1 && letters.length >= 14 && vowelRatio < 0.30) {
      return 'A avaliação parece ser uma sequência aleatória de letras.';
    }

    // Texto longo com poucas vogais e uma sequência de 6 consoantes seguidas.
    if (letters.length >= 50 && vowelRatio < 0.20 && _hasLongConsonantRun(letters)) {
      return 'A avaliação parece conter texto sem sentido.';
    }

    // 6) Não pode existir outra avaliação igual neste filme.
    // soLetrasENumeros ignora maiúsculas, acentos e pontuação ao comparar.
    final normalized = soLetrasENumeros(text);
    for (final review in existingReviews) {
      // Ao editar, a própria avaliação não conta como duplicada.
      // (== compara se é o mesmo objeto, pois Review não redefine o ==.)
      if (review == editingReview) continue;

      if (soLetrasENumeros(review.comment) == normalized) {
        return 'Você já enviou uma avaliação igual para este filme.';
      }
    }

    // 7) Notas extremas precisam de critérios marcados.
    if (isExtreme && criteria.length < ReviewRules.minCriteria) {
      return 'Escolha pelo menos ${ReviewRules.minCriteria} critérios para justificar esta nota.';
    }

    return null; // null = nenhum erro
  }

  // true se alguma letra aparece 6 vezes seguidas.
  static bool _hasRepeatedLetter(String letters) {
    int run = 1; // quantas vezes seguidas a letra atual apareceu
    for (int i = 1; i < letters.length; i++) {
      if (letters[i] == letters[i - 1]) {
        run++;
        if (run >= 6) return true;
      } else {
        run = 1;
      }
    }
    return false;
  }

  // Quantas vogais o texto tem.
  static int _countVowels(String letters) {
    int total = 0;
    for (int i = 0; i < letters.length; i++) {
      if ('aeiou'.contains(letters[i])) total++;
    }
    return total;
  }

  // true se existem 6 consoantes seguidas (como em "hjklmn").
  // Como o texto só tem letras, "consoante" = qualquer letra que não é vogal.
  static bool _hasLongConsonantRun(String letters) {
    int run = 0;
    for (int i = 0; i < letters.length; i++) {
      if ('aeiou'.contains(letters[i])) {
        run = 0;
      } else {
        run++;
        if (run >= 6) return true;
      }
    }
    return false;
  }
}
