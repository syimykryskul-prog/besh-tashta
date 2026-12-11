import 'package:flutter/material.dart';

import '../data/store.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/v2.dart';
import 'application_screen.dart';
import 'help_screens.dart';
import 'needy_detail_screen.dart';

class NeedyScreen extends StatefulWidget {
  const NeedyScreen({super.key});

  @override
  State<NeedyScreen> createState() => _NeedyScreenState();
}

enum _Sort { urgent, newest, almost }

class _NeedyScreenState extends State<NeedyScreen> {
  Category? _cat;
  String _query = '';
  bool _closed = false;
  _Sort _sort = _Sort.urgent;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: Store.fundraisers,
    builder: (context, all, _) => _build(context, all),
  );

  Widget _build(BuildContext context, List<Fundraiser> all) {
    final l = AppLocalizations.of(context)!;
    final q = _query.trim().toLowerCase();
    final list = all
        .where((f) => f.isClosed == _closed)
        .where((f) => _cat == null || f.category == _cat)
        .where(
          (f) =>
              q.isEmpty ||
              f.name.toLowerCase().contains(q) ||
              f.city.toLowerCase().contains(q),
        )
        .toList();
    switch (_sort) {
      case _Sort.urgent:
        list.sort((a, b) {
          if (a.urgent != b.urgent) return a.urgent ? -1 : 1;
          return a.postedDaysAgo.compareTo(b.postedDaysAgo);
        });
      case _Sort.newest:
        list.sort((a, b) => a.postedDaysAgo.compareTo(b.postedDaysAgo));
      case _Sort.almost:
        list.sort((a, b) => b.progress.compareTo(a.progress));
    }

    Widget chip(String label, Category? c) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _cat == c,
        onSelected: (_) => setState(() => _cat = c),
        showCheckmark: false,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: _cat == c ? Colors.white : AppColors.inkSoft,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: V2Body(
        header: PageHeader(title: l.needyTitle),
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l.activeTab)),
              ButtonSegment(value: true, label: Text(l.closedTab)),
            ],
            selected: {_closed},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _closed = s.first),
          ),
          if (_closed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l.closedNote,
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l.searchHint,
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.line),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                chip(l.catAll, null),
                chip(l.catTreatment, Category.treatment),
                chip(l.catHousing, Category.housing),
                chip(l.catFood, Category.food),
                chip(l.catStudy, Category.study),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.sort, size: 20, color: AppColors.muted),
              const SizedBox(width: 6),
              Expanded(
                child: SegmentedButton<_Sort>(
                  key: const Key('sort'),
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  segments: [
                    ButtonSegment(
                      value: _Sort.urgent,
                      label: FittedBox(child: Text(l.sortUrgent)),
                    ),
                    ButtonSegment(
                      value: _Sort.newest,
                      label: FittedBox(child: Text(l.sortNew)),
                    ),
                    ButtonSegment(
                      value: _Sort.almost,
                      label: FittedBox(child: Text(l.sortAlmost)),
                    ),
                  ],
                  selected: {_sort},
                  onSelectionChanged: (v) => setState(() => _sort = v.first),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.verified, size: 18, color: AppColors.success),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l.verifiedByAdmin,
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(child: Text(l.nothingFound)),
            ),
          for (final f in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FundCard(
                f,
                showCity: true,
                onHelp: () => NeedyDetailScreen.openAndHelp(context, f),
                onShare: () => showShareSheet(context, f),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => NeedyDetailScreen(f.id)),
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => openApplication(context),
            icon: const Icon(Icons.add),
            label: Text(l.applyForHelp),
          ),
        ],
      ),
    );
  }
}
