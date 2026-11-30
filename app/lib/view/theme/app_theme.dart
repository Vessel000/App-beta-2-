import 'package:flutter/material.dart';

// Todas as cores do app em um só lugar (vindas do mockup do CineCrivo).
// Para mudar uma cor no app inteiro, basta mudar aqui.
class AppColors {
  static const background = Color(0xFF0E0E13);
  static const surface = Color(0xFF17171E);
  static const surfaceAlt = Color(0xFF22222B);
  static const border = Color(0xFF2A2A35);

  static const primary = Color(0xFFA78BFA);
  static const onPrimary = Color(0xFF1B1035);

  static const textPrimary = Color(0xFFF4F4F8);
  static const textSecondary = Color(0xFF9A9AA8);
  static const starEmpty = Color(0xFF4A4A57);

  static const amber = Color(0xFFF5B63B);
  static const amberBg = Color(0xFF2A2314);
  static const amberBorder = Color(0xFF4A3B17);

  static const green = Color(0xFF34D399);
  static const greenBg = Color(0xFF12342B);
  static const greenBorder = Color(0xFF1F6B52);

  static const red = Color(0xFFF87171);
  static const redBg = Color(0xFF3A1A1D);
  static const redBorder = Color(0xFF6B2A2F);
}

// Estilos de texto que se repetem em várias telas.
class AppText {
  static const pageTitle = TextStyle(
    color: AppColors.primary,
    fontSize: 28,
    fontWeight: FontWeight.w800,
  );
  static const sectionTitle = TextStyle(
    color: AppColors.primary,
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );
  static const fieldTitle = TextStyle(
    color: AppColors.primary,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  static const muted13 = TextStyle(color: AppColors.textSecondary, fontSize: 13);
  static const muted12 = TextStyle(color: AppColors.textSecondary, fontSize: 12);
  static const muted11 = TextStyle(color: AppColors.textSecondary, fontSize: 11);
}

// Um "kit" de 3 cores (texto/ícone, fundo e borda) usado em cards e estrelas.
class Tone {
  const Tone({required this.fg, required this.bg, required this.border});

  final Color fg;
  final Color bg;
  final Color border;

  static const amber = Tone(
    fg: AppColors.amber,
    bg: AppColors.amberBg,
    border: AppColors.amberBorder,
  );
  static const green = Tone(
    fg: AppColors.green,
    bg: AppColors.greenBg,
    border: AppColors.greenBorder,
  );
  static const red = Tone(
    fg: AppColors.red,
    bg: AppColors.redBg,
    border: AppColors.redBorder,
  );
  static const neutral = Tone(
    fg: AppColors.amber,
    bg: Colors.transparent,
    border: AppColors.border,
  );

  // Escolhe o kit de cores pela nota: verde (4,5 ou mais), vermelho (1,5 ou menos)
  // ou âmbar no meio.
  static Tone forRating(double stars) {
    if (stars >= 4.5) return green;
    if (stars <= 1.5) return red;
    return amber;
  }
}

// Borda arredondada dos campos de texto (muda só a cor).
OutlineInputBorder _inputBorder(Color color) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color),
  );
}

// Monta o tema do app inteiro (escuro). As telas herdam estes estilos,
// por isso não precisam repetir cor/forma em cada botão ou campo.
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.amber,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.red,
    ),
    scaffoldBackgroundColor: AppColors.background,
    dividerColor: AppColors.border,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: AppColors.primary),
      actionsIconTheme: IconThemeData(color: AppColors.textSecondary),
      titleTextStyle: TextStyle(
        color: AppColors.primary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: const TextStyle(color: AppColors.textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: _inputBorder(AppColors.border),
      enabledBorder: _inputBorder(AppColors.border),
      focusedBorder: _inputBorder(AppColors.primary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        minimumSize: const Size.fromHeight(54), // largura total, altura 54
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      height: 68,
      // WidgetStateProperty.resolveWith é o único jeito de ter cor DIFERENTE
      // para o item selecionado e para os demais na barra de navegação.
      // A função recebe os "estados" do item e devolve o estilo certo.
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11,
          color: selected ? AppColors.primary : AppColors.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AppColors.primary : AppColors.textSecondary,
        );
      }),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.surfaceAlt,
      contentTextStyle: TextStyle(color: AppColors.textPrimary),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
