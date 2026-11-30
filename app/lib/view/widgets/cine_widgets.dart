import 'package:flutter/material.dart';

import '../../model/movie.dart';
import '../../model/review_stats.dart';
import '../theme/app_theme.dart';

// Peças de tela usadas em mais de um lugar do app.

// Transforma 4.6 em "4,6" (uma casa decimal e vírgula, como no Brasil).
String formatRating(double value) {
  return value.toStringAsFixed(1).replaceAll('.', ',');
}

// Transforma uma data em texto: "agora", "há 5 min", "há 2 h", "há 3 dias".
String timeAgo(DateTime date) {
  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 1) return 'agora';
  if (diff.inMinutes < 60) return 'há ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'há ${diff.inHours} h';
  if (diff.inDays == 1) return 'há 1 dia';
  return 'há ${diff.inDays} dias';
}

// Pôster do filme. Se o filme não tem imagem (ou a imagem não é encontrada),
// mostra um fundo colorido com um ícone no lugar.
class MoviePoster extends StatelessWidget {
  const MoviePoster({
    required this.movie,
    this.width,
    this.height,
    this.radius = 12,
    super.key,
  });

  final Movie movie;
  final double? width;
  final double? height;
  final double radius; // arredondamento dos cantos

  // Cores dos fundos usados quando não há imagem.
  static const List<List<Color>> _gradients = [
    [Color(0xFFB45309), Color(0xFF1F2937)],
    [Color(0xFF6D28D9), Color(0xFF111827)],
    [Color(0xFF047857), Color(0xFF0F172A)],
    [Color(0xFFBE123C), Color(0xFF1E1B4B)],
  ];

  @override
  Widget build(BuildContext context) {
    // O tamanho do título escolhe uma das 4 cores (o mesmo filme sempre tem a mesma).
    // O operador % devolve o resto da divisão, então o número fica entre 0 e 3.
    final colors = _gradients[movie.title.length % _gradients.length];

    final placeholder = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: const Center(
        child: Icon(Icons.movie_outlined, color: Colors.white70),
      ),
    );

    Widget image = placeholder;
    final url = movie.posterUrl;
    if (url != null) {
      // errorBuilder roda se o arquivo da imagem não existir: assim o app
      // mostra o fundo colorido em vez de quebrar.
      image = Image.asset(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    }

    // ClipRRect recorta a imagem com os cantos arredondados.
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: width, height: height, child: image),
    );
  }
}

// Estrela + nota média (ex.: ★ 4,6). Sem avaliações mostra "Sem notas".
class RatingLabel extends StatelessWidget {
  const RatingLabel(this.stats, {this.fontSize = 14, super.key});

  final ReviewStats stats;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    if (stats.count == 0) {
      return const Text('Sem notas', style: AppText.muted12);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, color: AppColors.amber, size: fontSize + 4),
        const SizedBox(width: 4),
        Text(
          formatRating(stats.average),
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

// Fileira de 5 estrelas pequenas (aceita meia estrela).
class StarsRow extends StatelessWidget {
  const StarsRow(this.value, {this.size = 16, super.key});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final stars = <Widget>[];
    for (int n = 1; n <= 5; n++) {
      IconData icon = Icons.star_outline_rounded; // vazia
      Color color = AppColors.starEmpty;

      if (value >= n) {
        icon = Icons.star_rounded; // cheia
        color = AppColors.amber;
      } else if (value >= n - 0.5) {
        icon = Icons.star_half_rounded; // meia
        color = AppColors.amber;
      }
      stars.add(Icon(icon, size: size, color: color));
    }
    return Row(mainAxisSize: MainAxisSize.min, children: stars);
  }
}

// Botão em formato de pílula que liga e desliga.
// Usado nos filtros da Home, nas abas das reviews e nos critérios da avaliação.
class ToggleChip extends StatelessWidget {
  const ToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showCheck = false, // mostra um ✓ quando está selecionado
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap; // VoidCallback = função sem parâmetros e sem retorno
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    final content = <Widget>[];
    if (selected && showCheck) {
      content.add(const Icon(Icons.check_rounded, size: 14, color: AppColors.amber));
      content.add(const SizedBox(width: 6));
    }
    content.add(Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.amber : AppColors.textSecondary,
      ),
    ));

    // Material + InkWell dão o efeito de "ondinha" ao tocar.
    // Um Container com GestureDetector funcionaria, mas sem esse efeito visual.
    return Material(
      color: selected ? AppColors.amberBg : AppColors.surfaceAlt,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppColors.amberBorder : Colors.transparent,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(mainAxisSize: MainAxisSize.min, children: content),
        ),
      ),
    );
  }
}

// Card com escudo, título e mensagem (os avisos sobre as notas extremas).
class InfoCard extends StatelessWidget {
  const InfoCard({
    required this.title,
    required this.message,
    this.tone = Tone.amber,
    this.titleColor = AppColors.primary,
    super.key,
  });

  final String title;
  final String message;
  final Tone tone; // cores do card
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tone.bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tone.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_outlined, color: tone.fg, size: 22),
          const SizedBox(width: 12),
          // Expanded faz o texto ocupar o espaço que sobrou e quebrar linha.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: titleColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Linha de filme: pôster pequeno, título, "ano · gênero" e nota.
// Usada na Home e na aba Explorar.
class MovieListTile extends StatelessWidget {
  const MovieListTile({
    required this.movie,
    required this.stats,
    required this.onTap,
    super.key,
  });

  final Movie movie;
  final ReviewStats stats;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    String subtitle = '${movie.year}';
    if (movie.genre != null) subtitle = '${movie.year} · ${movie.genre}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                MoviePoster(movie: movie, width: 46, height: 62, radius: 8),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis, // corta com "..."
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(subtitle, style: AppText.muted12),
                    ],
                  ),
                ),
                RatingLabel(stats),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
