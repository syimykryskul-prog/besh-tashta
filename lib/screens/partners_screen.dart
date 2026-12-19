
import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Партнёры фонда: лепёшки (нан) меняются на скидки.
class PartnersScreen extends StatelessWidget {
  const PartnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.partners,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          Store.donated,
          Store.spent,
          Store.partners,
        ]),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BeshTashtaBadge(Store.beshTashta, large: true),
                  const SizedBox(height: 6),
                  Text(
                    l.beshTashtaRule,
                    style: TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 4),
                  Text(l.partnersIntro),
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (final p in Store.partners.value)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.tint,
                          foregroundColor: AppColors.primary,
                          child: Text(
                            p.name
                                .replaceAll(
                                  RegExp(r'[^А-Яа-яЁёA-Za-zҮүӨөҢң]'),
                                  '',
                                )
                                .characters
                                .first,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                p.kind,
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(p.offer),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          children: [
                            Text(
                              l.costBt(p.cost),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            FilledButton(
                              key: Key('redeem_${p.id}'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(44, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              onPressed: Store.beshTashta >= p.cost
                                  ? () => _redeem(context, p)
                                  : null,
                              child: Text(l.exchange),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (!Repo.remote)
            Text(
              l.prototypeNote,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _redeem(BuildContext context, Partner p) async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    // Сервер списывает лепёшки и выдаёт код для кассира.
    final res = await Repo.guard(() async => (await Repo.redeem(p),));
    if (res == null || !context.mounted) return;
    final code = res.$1;
    if (code == null) {
      messenger.showSnackBar(SnackBar(content: Text(l.notEnough)));
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              p.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(p.offer),
            const SizedBox(height: 16),
            Text(l.yourCode, style: TextStyle(color: AppColors.muted)),
            Text(
              code,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(l.showCashier, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              l.youHave(Store.beshTashta),
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
