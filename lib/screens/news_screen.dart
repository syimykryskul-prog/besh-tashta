import 'package:flutter/material.dart';

import '../data/store.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/v2.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: Store.news,
    builder: (context, _, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final ml = MaterialLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: V2Body(
        header: PageHeader(title: l.fundNews),
        children: [
          for (final (i, n) in Store.news.value.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: SoftCard(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FundPhoto(
                      Category.values[i % Category.values.length],
                      height: 160,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      ml.formatMediumDate(n.date),
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      n.titleFor(lang),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(n.textFor(lang), style: const TextStyle(height: 1.4)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
