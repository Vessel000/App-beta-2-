import 'package:flutter/material.dart';

/// Paleta extraída do mockup do CineCrivo.
class AppColors {
  AppColors._();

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

/// Conjunto de cores (texto/ícone, fundo, borda) usado em cards e estrelas.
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

  /// Cor da nota: verde (4,5+), vermelho (até 1,5) ou âmbar.
  static Tone forRating(double stars) {
    if (stars >= 4.5) return green;
    if (stars <= 1.5) return red;
    return amber;
  }
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    secondary: AppColors.amber,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    error: AppColors.red,
  );

  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: AppColors.border),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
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
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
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
