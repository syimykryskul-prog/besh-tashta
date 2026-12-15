import 'package:flutter/material.dart';

/// Цвета «Беш Ташта» (палитра 13.12: Deep Teal #004965, Mist Blue #B5D3DC,
/// Acid Lime #E0F678 — как на сайте). Для тёмной темы («ночь») — свои оттенки:
/// [dark] переключается вместе с темой, и всё приложение перестраивается.
class AppColors {
  static bool dark = false;

  static Color get primary =>
      dark ? const Color(0xFF8CC9DA) : const Color(0xFF004965);
  static const logoBlue = Color(0xFF4A9EDB);
  static const teal = Color(0xFF004965);
  static const mist = Color(0xFFB5D3DC);
  static const lime = Color(0xFFE0F678);
  static const onLime = Color(0xFF00283A);
  static Color get ink =>
      dark ? const Color(0xFFEEF6F8) : const Color(0xFF0B2A36);
  static Color get inkSoft =>
      dark ? const Color(0xFFB5D3DC) : const Color(0xFF2E4D5A);
  static Color get muted =>
      dark ? const Color(0xFF7FA2AE) : const Color(0xFF557280);
  static Color get line =>
      dark ? const Color(0xFF144556) : const Color(0xFFD5E5EA);
  static Color get surface =>
      dark ? const Color(0xFF052A3A) : const Color(0xFFFFFFFF);
  static Color get background =>
      dark ? const Color(0xFF021A24) : const Color(0xFFEDF4F6);
  static Color get tint =>
      dark ? const Color(0xFF0A3A4C) : const Color(0xFFDDECF1);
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
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.onLime,
        disabledBackgroundColor: AppColors.line,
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
      shadowColor: const Color(0x40003A4E),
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
        selectedBackgroundColor: AppColors.dark ? AppColors.lime : AppColors.teal,
        selectedForegroundColor: AppColors.dark ? AppColors.onLime : Colors.white,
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
