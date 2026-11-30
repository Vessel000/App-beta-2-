// Funções de texto usadas na busca e na validação das avaliações.

const _comAcento = 'áàâãéêíóôõúç';
const _semAcento = 'aaaaeeiooouc';

// "Ótimo Filme" vira "otimo filme": minúsculas, sem acento e sem hífen.
// (O hífen vira espaço para "homem aranha" achar "Homem-Aranha".)
String simplificarTexto(String text) {
  String result = text.toLowerCase();
  for (int i = 0; i < _comAcento.length; i++) {
    result = result.replaceAll(_comAcento[i], _semAcento[i]);
  }
  return result.replaceAll('-', ' ');
}

// Só as letras: "Ótimo filme!" vira "otimofilme".
// RegExp (expressão regular) é uma "receita" para procurar padrões no texto.
// '[^a-z]' quer dizer: qualquer caractere que NÃO seja uma letra de a a z.
// Mantida porque o jeito sem RegExp seria um loop letra por letra, bem maior.
String soLetras(String text) {
  return simplificarTexto(text).replaceAll(RegExp(r'[^a-z]'), '');
}

// Só letras e números: usada para comparar textos ignorando pontuação.
// '[^a-z0-9]' = qualquer caractere que NÃO seja letra ou número.
String soLetrasENumeros(String text) {
  return simplificarTexto(text).replaceAll(RegExp(r'[^a-z0-9]'), '');
}

// Conta quantas palavras o texto tem.
// '[^a-z]+' = "um ou mais caracteres seguidos que não são letras".
// Usado como separador para cortar o texto em palavras.
int contarPalavras(String text) {
  int total = 0;
  for (final word in simplificarTexto(text).split(RegExp(r'[^a-z]+'))) {
    if (word.isNotEmpty) total++;
  }
  return total;
}
