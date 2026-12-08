import 'package:flutter/material.dart';

/// Цвета из макетов «Беш Ташта».
class AppColors {
  static const primary = Color(0xFF1F6FB2);
  static const logoBlue = Color(0xFF4A9EDB);
  static const ink = Color(0xFF14233A);
  static const inkSoft = Color(0xFF33445A);
  static const muted = Color(0xFF56677D);
  static const line = Color(0xFFE1E9F2);
  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF4F7FB);
  static const tint = Color(0xFFE6F1FA);
  static const urgentBg = Color(0xFFFDEBD8);
  static const urgent = Color(0xFF8A4300);
  static const success = Color(0xFF1E6B3A);
  static const successBg = Color(0xFFE3F4E8);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Manrope',
    fontFamilyFallback: const ['KyrgyzExtra'],
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.surface,
    ),
    scaffoldBackgroundColor: AppColors.background,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontFamilyFallback: ['KyrgyzExtra'],
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(48, 52),
        side: const BorderSide(color: AppColors.line, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontFamilyFallback: ['KyrgyzExtra'],
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.tint,
    ),
  );
}
