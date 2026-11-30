import 'package:flutter/material.dart';

import '../../controller/profile_controller.dart';
import '../../model/movie.dart';
import '../../model/repositories/review_repository.dart';
import '../../model/review.dart';
import '../../model/review_validator.dart';
import '../theme/app_theme.dart';
import '../widgets/cine_widgets.dart';

// Tela "Sua avaliação": nota em estrelas, critérios e comentário.
// Também serve para EDITAR: basta receber a avaliação em editingReview.
class MovieReviewPage extends StatefulWidget {
  const MovieReviewPage({
    required this.movie,
    required this.reviewRepository,
    required this.profile,
    this.editingReview, // só vem preenchido quando está editando
    super.key,
  });

  final Movie movie;
  final ReviewRepository reviewRepository;
  final ProfileController profile;
  final Review? editingReview;

  @override
  State<MovieReviewPage> createState() => _MovieReviewPageState();
}

class _MovieReviewPageState extends State<MovieReviewPage> {
  // Texto que aparece embaixo das estrelas para cada nota.
  // É "final" e não "const": um mapa constante não aceita números com vírgula
  // (double) como chave, mas um mapa normal aceita.
  static final Map<double, String> _labels = {
    1.0: 'Péssimo · não recomendo',
    1.5: 'Muito ruim',
    2.0: 'Ruim',
    2.5: 'Abaixo do esperado',
    3.0: 'Regular',
    3.5: 'Bom',
    4.0: 'Muito bom',
    4.5: 'Quase perfeito',
    5.0: 'Excelente · uma experiência excepcional',
  };

  final _controller = TextEditingController(); // lê e controla o campo de texto
  final List<String> _criteria = []; // critérios marcados
  double _stars = 3; // nota atual
  String? _error; // mensagem de erro (null = sem erro)

  // Se for edição, preenche o formulário com os dados da avaliação.
  @override
  void initState() {
    super.initState();
    final editing = widget.editingReview;
    if (editing != null) {
      _stars = editing.stars;
      _controller.text = editing.comment;
      _criteria.addAll(editing.criteria);
    }
  }

  // Libera o controller quando a tela fecha (evita gastar memória à toa).
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isExtreme => _stars <= 1.5 || _stars >= 4.5;

  // Quantidade de caracteres, sem contar espaços nas pontas.
  int get _length => _controller.text.trim().length;

  // O tamanho do comentário atende à regra da nota escolhida?
  bool get _lengthOk {
    if (_isExtreme) return _length >= ReviewRules.extremeMinChars;
    return _length > 0 && _length <= ReviewRules.regularMaxChars;
  }

  void _setStars(double value) {
    setState(() {
      _stars = value;
      _error = null;
    });
  }

  void _toggleCriterion(String criterion) {
    setState(() {
      if (_criteria.contains(criterion)) {
        _criteria.remove(criterion);
      } else {
        _criteria.add(criterion);
      }
      _error = null;
    });
  }

  // Botão de enviar: valida, salva (ou atualiza) e volta para a tela anterior.
  void _submit() {
    final original = widget.editingReview;

    // 1) Confere todas as regras. Se algo estiver errado, mostra o erro e para.
    final error = ReviewValidator.validate(
      comment: _controller.text,
      stars: _stars,
      criteria: _criteria,
      existingReviews: widget.reviewRepository.reviewsForMovie(widget.movie.id),
      editingReview: original,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    // 2) Guarda os critérios sempre na mesma ordem da lista oficial.
    final orderedCriteria = <String>[];
    for (final criterion in ReviewRules.criteria) {
      if (_criteria.contains(criterion)) orderedCriteria.add(criterion);
    }

    // 3) Na edição, o autor e a data originais são mantidos.
    String author = widget.profile.name ?? 'Anônimo';
    DateTime createdAt = DateTime.now();
    if (original != null) {
      author = original.author;
      createdAt = original.createdAt;
    }

    final review = Review(
      movieId: widget.movie.id,
      author: author,
      stars: _stars,
      comment: _controller.text.trim(),
      createdAt: createdAt,
      criteria: orderedCriteria,
    );

    // 4) Salva e volta.
    if (original == null) {
      widget.reviewRepository.addReview(review);
    } else {
      widget.reviewRepository.updateReview(original, review);
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(original == null ? 'Avaliação enviada.' : 'Avaliação atualizada.'),
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sua avaliação')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _buildMovieHeader(),
          const SizedBox(height: 24),
          _buildStarsSection(),
          const SizedBox(height: 16),
          _buildContextCard(),
          const SizedBox(height: 22),
          _buildCriteriaSection(),
          const SizedBox(height: 22),
          const Text('Conte o porquê da sua nota', style: AppText.fieldTitle),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 6,
            // A cada letra digitada, redesenha para o contador atualizar.
            onChanged: (text) => setState(() => _error = null),
            decoration: const InputDecoration(
              hintText: 'Escreva sua opinião…',
              contentPadding: EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 8),
          _buildLengthStatus(),
          _buildErrorBox(),
          const SizedBox(height: 14),
          const Text(
            'Seus critérios e sua justificativa ficam públicos.',
            style: AppText.muted12,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: ElevatedButton(
            onPressed: _submit,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.editingReview == null
                    ? 'Enviar avaliação'
                    : 'Salvar alterações'),
                const SizedBox(width: 8),
                const Icon(Icons.check_rounded, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Miniatura do filme no topo.
  Widget _buildMovieHeader() {
    final movie = widget.movie;
    String subtitle = '${movie.year}';
    if (movie.director != null) subtitle = '${movie.year} · ${movie.director}';

    return Row(
      children: [
        MoviePoster(movie: movie, width: 44, height: 62, radius: 8),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                movie.title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(subtitle, style: AppText.muted13),
            ],
          ),
        ),
      ],
    );
  }

  // "O que você achou?", nota atual, as 5 caixas de estrela e o texto da nota.
  Widget _buildStarsSection() {
    final tone = Tone.forRating(_stars); // cor muda conforme a nota

    final boxes = <Widget>[];
    for (int i = 1; i <= 5; i++) {
      boxes.add(_StarBox(index: i, value: _stars, onChanged: _setStars));
    }

    return Column(
      children: [
        Row(
          children: [
            const Text('O que você achou?', style: AppText.sectionTitle),
            const Spacer(),
            Text(
              '${formatRating(_stars)} / 5',
              style: TextStyle(
                color: tone.fg,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(children: boxes),
        const SizedBox(height: 10),
        // "?? ''" usa um texto vazio se a nota não estiver na lista.
        Text(
          _labels[_stars] ?? '',
          style: TextStyle(color: tone.fg, fontSize: 13),
        ),
        const SizedBox(height: 4),
        const Text(
          'Toque na metade esquerda da estrela para meia nota.',
          style: AppText.muted11,
        ),
      ],
    );
  }

  // Aviso que muda conforme a nota seja extrema ou não.
  Widget _buildContextCard() {
    if (_isExtreme) {
      return InfoCard(
        title: 'Uma nota extrema pede contexto.',
        message: 'Para enviar, escolha ${ReviewRules.minCriteria} ou mais '
            'critérios e justifique em pelo menos '
            '${ReviewRules.extremeMinChars} caracteres.',
        tone: Tone.forRating(_stars),
        titleColor: AppColors.textPrimary,
      );
    }
    return InfoCard(
      title: 'Comentário curto.',
      message: 'Para esta nota, escreva até ${ReviewRules.regularMaxChars} caracteres.',
      tone: Tone.neutral,
      titleColor: AppColors.textPrimary,
    );
  }

  // "O que sustenta sua nota?" e os botões dos critérios.
  Widget _buildCriteriaSection() {
    final chips = <Widget>[];
    for (final criterion in ReviewRules.criteria) {
      chips.add(ToggleChip(
        label: criterion,
        selected: _criteria.contains(criterion),
        showCheck: true,
        onTap: () => _toggleCriterion(criterion),
      ));
    }

    return Column(
      children: [
        Row(
          children: [
            const Text('O que sustenta sua nota?', style: AppText.fieldTitle),
            const Spacer(),
            Text(
              '${_criteria.length} de ${ReviewRules.criteria.length}',
              style: AppText.muted12,
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Wrap coloca os botões lado a lado e pula de linha quando acaba o espaço.
        // Align é necessário porque a Column centraliza os filhos por padrão.
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(spacing: 8, runSpacing: 8, children: chips),
        ),
      ],
    );
  }

  // Linha abaixo do campo: situação do tamanho (esquerda) e contador (direita).
  Widget _buildLengthStatus() {
    Widget status;
    if (_lengthOk) {
      status = Row(
        children: [
          const Icon(Icons.check_rounded, color: AppColors.green, size: 16),
          const SizedBox(width: 6),
          Text(
            _isExtreme ? 'Mínimo atingido' : 'Tamanho adequado',
            style: const TextStyle(color: AppColors.green, fontSize: 12),
          ),
        ],
      );
    } else if (!_isExtreme && _length > ReviewRules.regularMaxChars) {
      status = const Text(
        'Limite excedido',
        style: TextStyle(color: AppColors.red, fontSize: 12),
      );
    } else if (_isExtreme) {
      status = Text(
        'Faltam ${ReviewRules.extremeMinChars - _length} caracteres',
        style: AppText.muted12,
      );
    } else {
      status = const Text('Escreva um comentário', style: AppText.muted12);
    }

    final counter = _isExtreme
        ? '$_length / ${ReviewRules.extremeMinChars} mín.'
        : '$_length / ${ReviewRules.regularMaxChars} máx.';

    return Row(
      children: [
        status,
        const Spacer(),
        Text(counter, style: AppText.muted12),
      ],
    );
  }

  // Caixa vermelha com a mensagem de erro (não aparece se não houver erro).
  Widget _buildErrorBox() {
    final message = _error;
    if (message == null) return const SizedBox.shrink(); // widget "vazio"

    return Container(
      margin: const EdgeInsets.only(top: 14),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.redBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.redBorder),
      ),
      child: Text(
        message,
        style: const TextStyle(color: AppColors.red, fontSize: 13),
      ),
    );
  }
}

// Uma caixa de estrela. A caixa tem duas áreas de toque invisíveis:
// tocar na METADE ESQUERDA dá meia nota e na METADE DIREITA dá a nota inteira.
class _StarBox extends StatelessWidget {
  const _StarBox({
    required this.index,
    required this.value,
    required this.onChanged,
  });

  final int index; // posição da caixa (1 a 5)
  final double value; // nota atual
  // ValueChanged<double> é só um nome para "função que recebe um número".
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final tone = Tone.forRating(value);

    // Caixa selecionada = a que contém a nota atual (ceil arredonda para cima: 4,5 -> 5).
    final selected = index == value.ceil();
    // Estrela acesa: inteira ou meia.
    final lit = value >= index - 0.5;

    IconData icon = Icons.star_rounded;
    if (value == index - 0.5) icon = Icons.star_half_rounded; // meia estrela

    // Como a nota mínima é 1, tocar na metade esquerda da 1ª caixa vale 1.
    double leftValue = index - 0.5;
    if (leftValue < 1) leftValue = 1;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        // AspectRatio 1 deixa a caixa quadrada.
        child: AspectRatio(
          aspectRatio: 1,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Camada de baixo: o desenho da caixa.
              Container(
                decoration: BoxDecoration(
                  color: selected ? tone.bg : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? tone.fg : AppColors.border,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: lit ? tone.fg : AppColors.starEmpty,
                ),
              ),
              // Camada de cima: duas áreas de toque invisíveis lado a lado.
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(leftValue),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(index.toDouble()),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
