import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'application_screen.dart';
import 'needy_detail_screen.dart';

class NeedyScreen extends StatefulWidget {
  const NeedyScreen({super.key});

  @override
  State<NeedyScreen> createState() => _NeedyScreenState();
}

class _NeedyScreenState extends State<NeedyScreen> {
  Category? _cat;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final q = _query.trim().toLowerCase();
    final list = MockData.fundraisers
        .where((f) => _cat == null || f.category == _cat)
        .where(
          (f) =>
              q.isEmpty ||
              f.name.toLowerCase().contains(q) ||
              f.city.toLowerCase().contains(q),
        )
        .toList();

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
      appBar: AppBar(
        title: Text(
          l.needyTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l.searchHint,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.line),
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
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.verified, size: 18, color: AppColors.success),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l.verifiedByAdmin,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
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
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => NeedyDetailScreen(f))),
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
