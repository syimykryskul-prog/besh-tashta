import 'package:flutter/material.dart';

/// Цвета из макетов «Беш Ташта». Для тёмной темы («ночь») — свои оттенки:
/// [dark] переключается вместе с темой, и всё приложение перестраивается.
class AppColors {
  static bool dark = false;

  static Color get primary =>
      dark ? const Color(0xFF3D8FD6) : const Color(0xFF1F6FB2);
  static const logoBlue = Color(0xFF4A9EDB);
  static Color get ink =>
      dark ? const Color(0xFFE8EFF8) : const Color(0xFF0F1E33);
  static Color get inkSoft =>
      dark ? const Color(0xFFC3D0DF) : const Color(0xFF33445A);
  static Color get muted =>
      dark ? const Color(0xFF8FA1B7) : const Color(0xFF55667C);
  static Color get line =>
      dark ? const Color(0xFF24364F) : const Color(0xFFE2EAF3);
  static Color get surface =>
      dark ? const Color(0xFF15233A) : const Color(0xFFFFFFFF);
  static Color get background =>
      dark ? const Color(0xFF0B1422) : const Color(0xFFEEF3F9);
  static Color get tint =>
      dark ? const Color(0xFF1A3352) : const Color(0xFFE6F1FA);
  static Color get urgentBg =>
      dark ? const Color(0xFF3A2A14) : const Color(0xFFFDEBD8);
  static Color get urgent =>
      dark ? const Color(0xFFF4B35E) : const Color(0xFF8A4300);
  static Color get success =>
      dark ? const Color(0xFF5CC98A) : const Color(0xFF1E6B3A);
  static Color get successBg =>
      dark ? const Color(0xFF16352A) : const Color(0xFFE3F4E8);
}

ThemeData buildTheme({bool dark = false}) {
  AppColors.dark = dark;
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Manrope',
    fontFamilyFallback: const ['KyrgyzExtra'],
    brightness: dark ? Brightness.dark : Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      brightness: dark ? Brightness.dark : Brightness.light,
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
    appBarTheme: AppBarTheme(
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontFamilyFallback: ['KyrgyzExtra'],
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(48, 52),
        side: BorderSide(color: AppColors.line, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontFamilyFallback: ['KyrgyzExtra'],
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 6,
      shadowColor: const Color(0x400E3A6E),
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      side: BorderSide(color: AppColors.line),
      backgroundColor: AppColors.surface,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: AppColors.surface,
        selectedBackgroundColor: AppColors.primary,
        selectedForegroundColor: Colors.white,
        side: BorderSide(color: AppColors.line),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.tint,
    ),
  );
}
