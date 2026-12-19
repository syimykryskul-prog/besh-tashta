import 'package:flutter/material.dart';

import '../data/repo.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../theme.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import '../widgets/v2.dart';
import 'auction_screen.dart';
import 'help_screens.dart';
import 'needy_detail_screen.dart';
import 'notifications_screen.dart';
import 'partners_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Сумма за всё время (статус считается по ней).
  static int _totalOf(RatingEntry e) => Store.donorsAll.value
      .firstWhere((a) => a.name == e.name, orElse: () => e)
      .value;

  void _open(BuildContext context, String id) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => NeedyDetailScreen(id)));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      Store.fundraisers,
      Store.news,
      Store.unread,
      Store.stats,
      Store.donorsMonth,
      Store.auctions,
    ]),
    builder: (context, _) =>
        RefreshIndicator(onRefresh: Repo.refresh, child: _build(context)),
  );

  Widget _build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final active = Store.fundraisers.value.where((f) => !f.isClosed).toList();
    final urgent = [
      ...active.where((f) => f.urgent),
      ...active.where((f) => !f.urgent),
    ].take(4).toList();
    final top = [...Store.donorsMonth.value]
      ..sort((a, b) => b.value.compareTo(a.value));

    Widget counter(IconData icon, int value, String label, int tab) => Expanded(
      child: GlassTile(
        onTap: () => AppShell.goTo(context, tab),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(
                fmt(value),
                style: numberStyle(18, color: Colors.white),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                maxLines: 1,
                style: const TextStyle(fontSize: 11, color: Color(0xD9FFFFFF)),
              ),
            ),
          ],
        ),
      ),
    );

    Widget category(IconData icon, String label, VoidCallback onTap) =>
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: softShadow,
                  ),
                  child: Icon(icon, color: AppColors.primary),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );

    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 110),
        children: [
          PageHeader(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/logo_white.png',
                      width: 42,
                      height: 35,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.appTitle.toUpperCase(),
                            style: const TextStyle(
                              fontFamily: 'Unbounded',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            l.welcomeTitle,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xD9FFFFFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                    GlassButton(
                      icon: Icons.notifications_none,
                      tooltip: l.notifications,
                      badge: Store.unread.value,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  l.togetherCollected,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xE6FFFFFF),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    l.som(fmt(3140000)),
                    style: numberStyle(32, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    counter(
                      Icons.volunteer_activism_outlined,
                      Store.stats.value.donors,
                      l.statDonors,
                      2,
                    ),
                    const SizedBox(width: 8),
                    counter(
                      Icons.groups_outlined,
                      Store.stats.value.volunteers,
                      l.statVolunteers,
                      2,
                    ),
                    const SizedBox(width: 8),
                    counter(
                      Icons.favorite_border,
                      Store.stats.value.needy,
                      l.statNeedy,
                      1,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: V2.deep,
                    elevation: 6,
                    shadowColor: const Color(0x40000000),
                  ),
                  onPressed: () => _open(context, urgent.first.id),
                  icon: const Icon(Icons.qr_code_2),
                  label: Text(l.helpFundElqr),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                category(
                  Icons.medical_services_outlined,
                  l.catTreatment,
                  () => AppShell.goTo(context, 1),
                ),
                category(
                  Icons.home_outlined,
                  l.catHousing,
                  () => AppShell.goTo(context, 1),
                ),
                category(
                  Icons.shopping_basket_outlined,
                  l.catFood,
                  () => AppShell.goTo(context, 1),
                ),
                category(
                  Icons.menu_book_outlined,
                  l.catStudy,
                  () => AppShell.goTo(context, 1),
                ),
                category(
                  Icons.checkroom,
                  l.itemsTab,
                  () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ItemDonationScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(
              l.urgentFundraisers,
              onAll: () => AppShell.goTo(context, 1),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final f in urgent)
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: SizedBox(
                      width: 262,
                      child: FundCard(
                        f,
                        onTap: () => _open(context, f.id),
                        onHelp: () => NeedyDetailScreen.openAndHelp(context, f),
                        onShare: () => showShareSheet(context, f),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(
              l.topDonorsMonth,
              onAll: () => AppShell.goTo(context, 2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SoftCard(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
              child: Podium(
                entries: top.take(3).toList(),
                value: (e) => l.som(fmt(e.value)),
                status: (e) =>
                    StatusChip(
                      e.status ?? donorStatus(_totalOf(e)),
                      gender: e.gender,
                    ),
              ),
            ),
          ),
          // Благотворительный аукцион.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: const AuctionPromoCard(),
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(
              l.fundNews,
              onAll: () => AppShell.goTo(context, 3),
            ),
          ),
          for (final (i, n) in Store.news.value.take(2).indexed)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SoftCard(
                padding: const EdgeInsets.all(10),
                onTap: () => AppShell.goTo(context, 3),
                child: Row(
                  children: [
                    SizedBox(
                      width: 84,
                      child: FundPhoto(
                        i.isEven ? Category.food : Category.housing,
                        height: 84,
                        radius: 16,
                        iconSize: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            MaterialLocalizations.of(context)
                                .formatMediumDate(n.date)
                                .toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            n.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
