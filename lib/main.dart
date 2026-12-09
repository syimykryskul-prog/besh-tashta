import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/material.dart';

import 'data/session.dart';
import 'l10n/app_localizations.dart';
import 'widgets/v2.dart';
import 'screens/auth_screen.dart';
import 'screens/cabinet_screen.dart';
import 'screens/home_screen.dart';
import 'screens/needy_screen.dart';
import 'screens/news_screen.dart';
import 'screens/rating_screen.dart';
import 'data/store.dart';
import 'theme.dart';

/// Основной цвет приложения «Беш Ташта».
Color get kPrimaryColor => AppColors.primary;

/// Текущий язык приложения. null — язык телефона.
final ValueNotifier<Locale?> appLocale = ValueNotifier(const Locale('ru'));

/// Тёмная тема («ночь»). При переключении всё приложение перерисовывается.
final ValueNotifier<bool> appDark = ValueNotifier(false);

void main() {
  // При запуске: если сегодня день ежемесячной помощи — напомнить.
  Store.remindIfDue(DateTime.now());
  runApp(const BeshTashtaApp());
}

class BeshTashtaApp extends StatelessWidget {
  const BeshTashtaApp({super.key, this.skipWelcome = false});

  /// Для тестов: сразу открыть приложение без экрана входа.
  final bool skipWelcome;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appDark,
      builder: (context, dark, _) => ValueListenableBuilder<Locale?>(
        valueListenable: appLocale,
        builder: (context, locale, _) => MaterialApp(
          key: ValueKey(dark),
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: buildTheme(dark: dark),
          home: ValueListenableBuilder<bool>(
            valueListenable: Session.started,
            builder: (context, started, _) => started || skipWelcome
                ? const AppShell()
                : const WelcomeScreen(),
          ),
        ),
      ),
    );
  }
}

/// Нижнее меню с пятью разделами.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  /// Переключить вкладку из любого экрана.
  static void goTo(BuildContext context, int index) =>
      context.findAncestorStateOfType<_AppShellState>()?.select(index);

  /// Последняя открытая вкладка (остаётся после смены темы).
  static int lastTab = 0;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  /// Запоминаем вкладку, чтобы после смены темы остаться на ней.
  int _index = AppShell.lastTab;

  void select(int i) => setState(() => _index = AppShell.lastTab = i);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const pages = [
      HomeScreen(),
      NeedyScreen(),
      RatingScreen(),
      NewsScreen(),
      CabinetScreen(),
    ];
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: _index, children: pages),
          Positioned(
            left: 14,
            right: 14,
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
            child: FloatingNav(
              index: _index,
              onSelect: select,
              items: [
                (Icons.home_outlined, Icons.home, l.navHome),
                (
                  Icons.volunteer_activism_outlined,
                  Icons.volunteer_activism,
                  l.navNeedy,
                ),
                (Icons.emoji_events_outlined, Icons.emoji_events, l.navRating),
                (Icons.newspaper_outlined, Icons.newspaper, l.navNews),
                (Icons.person_outline, Icons.person, l.navCabinet),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
