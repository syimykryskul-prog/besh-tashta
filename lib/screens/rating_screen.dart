import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/v2.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  bool _donors = true;
  bool _month = true;

  /// null — общий рейтинг, иначе только мужчины / женщины / компании.
  Gender? _group;

  /// Статус считается по сумме (проектам) за всё время.
  Status _statusOf(RatingEntry e) {
    // С сервера статус приходит готовым.
    if (e.status != null) return e.status!;
    final all = _donors ? Store.donorsAll.value : Store.volunteersAll.value;
    final total = all
        .firstWhere((a) => a.name == e.name, orElse: () => e)
        .value;
    return _donors ? donorStatus(total) : volunteerStatus(total);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      Store.donorsMonth,
      Store.donorsAll,
      Store.volunteersMonth,
      Store.volunteersAll,
    ]),
    builder: (context, _) => RefreshIndicator(
      onRefresh: Repo.refresh,
      child: _build(context),
    ),
  );

  Widget _build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (!_donors && _group == Gender.company) _group = null;
    final source = _donors
        ? (_month ? Store.donorsMonth.value : Store.donorsAll.value)
        : (_month ? Store.volunteersMonth.value : Store.volunteersAll.value);
    final rows =
        source.where((e) => _group == null || e.gender == _group).toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    Widget groupChip(String label, Gender? g) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _group == g,
        showCheckmark: false,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: _group == g ? Colors.white : AppColors.inkSoft,
        ),
        onSelected: (_) => setState(() => _group = g),
      ),
    );
    String value(RatingEntry e) =>
        _donors ? l.som(fmt(e.value)) : l.projects(e.value);
    final legend = _donors
        ? [
            (Status.krasavchik, l.afterRegistration),
            (Status.seitek, l.moreThanSom(fmt(50000))),
            (Status.semetei, l.moreThanSom(fmt(200000))),
            (Status.manas, l.moreThanSom(fmt(1000000))),
          ]
        : [
            (Status.krasavchik, l.afterRegistration),
            (Status.seitek, l.moreThanProjects(10)),
            (Status.semetei, l.moreThanProjects(50)),
            (Status.manas, l.moreThanProjects(200)),
          ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: V2Body(
        header: PageHeader(
          title: l.navRating,
          child: Podium(
            onDark: true,
            entries: rows.take(3).toList(),
            value: value,
            status: (e) => StatusChip(_statusOf(e), gender: e.gender),
          ),
        ),
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l.donors)),
              ButtonSegment(value: false, label: Text(l.volunteers)),
            ],
            selected: {_donors},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _donors = s.first),
          ),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l.thisMonth)),
              ButtonSegment(value: false, label: Text(l.allTime)),
            ],
            selected: {_month},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _month = s.first),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                groupChip(l.ratingAll, null),
                groupChip(l.ratingMen, Gender.male),
                groupChip(l.ratingWomen, Gender.female),
                if (_donors) groupChip(l.ratingCompanies, Gender.company),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _month ? l.monthNote : l.allTimeNote,
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++)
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
                      rows[i].name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Align(
                      alignment: Alignment.centerLeft,
                      child: StatusChip(
                        _statusOf(rows[i]),
                        gender: rows[i].gender,
                      ),
                    ),
                    trailing: Text(
                      value(rows[i]),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Моё место (пример).
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  child: const Text(
                    '27',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.youInRating,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  l.som(fmt(2000)),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l.statuses,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  for (final (s, rule) in legend)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 104,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: s == Status.krasavchik
                                  ? const Wrap(
                                      spacing: 4,
                                      runSpacing: 4,
                                      children: [
                                        StatusChip(Status.krasavchik),
                                        StatusChip(
                                          Status.krasavchik,
                                          gender: Gender.female,
                                        ),
                                      ],
                                    )
                                  : StatusChip(s),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(rule)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.statusesVisible,
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
