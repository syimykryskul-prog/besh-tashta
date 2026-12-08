import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';

/// Основной цвет приложения «Беш Ташта».
const Color kPrimaryColor = Color(0xFF1F6FB2);

void main() {
  runApp(const BeshTashtaApp());
}

class BeshTashtaApp extends StatefulWidget {
  const BeshTashtaApp({super.key});

  @override
  State<BeshTashtaApp> createState() => _BeshTashtaAppState();
}

class _BeshTashtaAppState extends State<BeshTashtaApp> {
  /// null — язык берётся из настроек телефона.
  Locale? _locale;

  void _setLocale(Locale locale) => setState(() => _locale = locale);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimaryColor),
        useMaterial3: true,
      ),
      home: HomePage(onLocaleChanged: _setLocale),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onLocaleChanged});

  final ValueChanged<Locale> onLocaleChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        title: Text(l10n.appTitle),
        actions: [
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language),
            tooltip: l10n.language,
            onSelected: onLocaleChanged,
            itemBuilder: (context) => const [
              PopupMenuItem(value: Locale('ky'), child: Text('Кыргызча')),
              PopupMenuItem(value: Locale('ru'), child: Text('Русский')),
            ],
          ),
        ],
      ),
      body: Center(
        child: Text(
          l10n.welcome,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
