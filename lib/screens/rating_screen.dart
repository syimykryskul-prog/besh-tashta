import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  bool _donors = true;
  bool _month = true;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final rows = _donors
        ? (_month ? MockData.donorsMonth : MockData.donorsAll)
        : (_month ? MockData.volunteersMonth : MockData.volunteersAll);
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
      appBar: AppBar(
        title: Text(
          l.navRating,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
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
          const SizedBox(height: 8),
          Text(
            _month ? l.monthNote : l.allTimeNote,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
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
                      child: StatusChip(rows[i].status),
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
                const CircleAvatar(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  child: Text(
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
                            width: 96,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: StatusChip(s),
                            ),
                          ),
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
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
