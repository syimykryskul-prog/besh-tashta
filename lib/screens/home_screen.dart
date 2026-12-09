import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'help_screens.dart';
import 'needy_detail_screen.dart';
import 'notifications_screen.dart';
import 'partners_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, String id) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => NeedyDetailScreen(id)));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([Store.fundraisers, Store.news, Store.unread]),
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final active = Store.fundraisers.value.where((f) => !f.isClosed).toList();
    final urgent = [
      ...active.where((f) => f.urgent),
      ...active.where((f) => !f.urgent),
    ].take(4).toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
            child: Row(
              children: [
                const Logo(),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.appTitle,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l.notifications,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  ),
                  icon: Badge(
                    isLabelVisible: Store.unread.value > 0,
                    label: Text('${Store.unread.value}'),
                    child: const Icon(Icons.notifications_none),
                  ),
                ),
              ],
            ),
          ),
          // Приветствие и две главные кнопки.
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.heroTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.heroSubtitle,
                  style: const TextStyle(
                    color: Color(0xFFDCE9F5),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: () => _open(context, urgent.first.id),
                        child: Text(l.helpFund, textAlign: TextAlign.center),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          side: const BorderSide(
                            color: Color(0x99FFFFFF),
                            width: 1.5,
                          ),
                        ),
                        onPressed: () => AppShell.goTo(context, 1),
                        child: Text(l.whomToHelp, textAlign: TextAlign.center),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Публичные счётчики.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                _Counter(
                  fmt(MockData.donorsCount),
                  l.statDonors,
                  () => AppShell.goTo(context, 2),
                ),
                const SizedBox(width: 8),
                _Counter(
                  fmt(MockData.volunteersCount),
                  l.statVolunteers,
                  () => AppShell.goTo(context, 2),
                ),
                const SizedBox(width: 8),
                _Counter(
                  fmt(MockData.needyCount),
                  l.statNeedy,
                  () => AppShell.goTo(context, 1),
                ),
              ],
            ),
          ),
          SectionHeader(
            l.urgentFundraisers,
            onAll: () => AppShell.goTo(context, 1),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final f in urgent)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: SizedBox(
                      width: 230,
                      child: FundCard(f, onTap: () => _open(context, f.id)),
                    ),
                  ),
              ],
            ),
          ),
          SectionHeader(
            l.topDonorsMonth,
            onAll: () => AppShell.goTo(context, 2),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              child: Column(
                children: [
                  for (var i = 0; i < 3; i++)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: i == 0
                            ? AppColors.primary
                            : AppColors.tint,
                        foregroundColor: i == 0
                            ? Colors.white
                            : AppColors.primary,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      title: Text(
                        MockData.donorsMonth[i].name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Align(
                        alignment: Alignment.centerLeft,
                        child: StatusChip(
                          MockData.donorStatusOf(MockData.donorsMonth[i]),
                          gender: MockData.donorsMonth[i].gender,
                        ),
                      ),
                      trailing: Text(
                        l.som(fmt(MockData.donorsMonth[i].value)),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Другие способы помочь: вещи, делом, подписка, карта.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(l.otherWays),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: OtherWaysCard(),
          ),
          // Партнёры: обмен лепёшек (нан) на скидки.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Card(
              color: AppColors.tint,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PartnersScreen()),
                ),
                leading: const NanIcon(size: 34),
                title: Text(
                  l.partners,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(l.beshTashtaRule),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
          SectionHeader(l.fundNews, onAll: () => AppShell.goTo(context, 3)),
          for (final n in Store.news.value.take(2))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Card(
                child: ListTile(
                  onTap: () => AppShell.goTo(context, 3),
                  leading: const Icon(
                    Icons.campaign_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    n.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    MaterialLocalizations.of(context).formatMediumDate(n.date),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter(this.value, this.label, this.onTap);
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: Column(
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
