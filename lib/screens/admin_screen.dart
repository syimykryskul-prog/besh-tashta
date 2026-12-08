import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/models.dart';
import '../data/session.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Кабинет администратора: дашборд, отчёты, очередь проверки.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  bool _dash = true;
  ReviewKind _tab = ReviewKind.request;

  /// id → решение администратора.
  final Map<String, _Decision> _decisions = {};

  /// Очередь: новая заявка из прототипа (если отправлена) + примеры.
  List<ReviewItem> get _queueItems {
    final app = Session.application.value;
    return [
      if (app != null)
        ReviewItem(
          'mine',
          ReviewKind.request,
          app.name,
          'Новая заявка',
          'Только что',
          photos: app.photos,
          videos: app.videos,
          docs: app.docs,
        ),
      ...MockData.reviewQueue,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final pending = _queueItems
        .where((r) => !_decisions.containsKey(r.id))
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.admin,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l.dashboard)),
              ButtonSegment(value: false, label: Text(l.review(pending))),
            ],
            selected: {_dash},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _dash = s.first),
          ),
          const SizedBox(height: 14),
          if (_dash) ..._dashboard(l, pending) else ..._queue(l),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.edit),
        label: Text(l.writeNews),
      ),
    );
  }

  List<Widget> _dashboard(AppLocalizations l, int pending) {
    Widget tile(
      String value,
      String label,
      String sub, {
      VoidCallback? onTap,
    }) => Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              if (sub.isNotEmpty)
                Text(
                  sub,
                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    final maxMonth = MockData.monthly.reduce((a, b) => a > b ? a : b);
    const months = ['07', '08', '09', '10', '11', '12'];

    return [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.collectedThisMonth,
              style: const TextStyle(color: Color(0xFFDCE9F5)),
            ),
            Text(
              l.som(fmt(486200)),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(l.vsLastMonth, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 6),
            Text(
              '${l.allTime}: ${l.som(fmt(3140000))}',
              style: const TextStyle(color: Color(0xFFDCE9F5)),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: tile('12', l.activeFundraisers, '')),
          const SizedBox(width: 10),
          Expanded(child: tile('57', l.closedFundraisers, '')),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: tile('74%', l.viaElqr, l.byReceipts)),
          const SizedBox(width: 10),
          Expanded(child: tile('+38', l.newMembers, '')),
        ],
      ),
      const SizedBox(height: 10),
      Card(
        color: AppColors.urgentBg,
        child: ListTile(
          onTap: () => setState(() => _dash = false),
          leading: const Icon(Icons.pending_actions, color: AppColors.urgent),
          title: Text(
            l.awaitingReview,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          trailing: Text(
            '$pending',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.urgent,
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        l.monthlyChart,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 12),
          child: SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < MockData.monthly.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: 110 * MockData.monthly[i] / maxMonth,
                            decoration: BoxDecoration(
                              color: i == MockData.monthly.length - 1
                                  ? AppColors.primary
                                  : AppColors.logoBlue.withValues(alpha: 0.45),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            months[i],
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: Text(
              l.reports,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.download, size: 18),
            label: const Text('Excel'),
          ),
        ],
      ),
      for (final r in MockData.reports)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          r.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      r.open
                          ? Pill(
                              l.open,
                              bg: AppColors.tint,
                              fg: AppColors.primary,
                            )
                          : Pill(
                              l.closed,
                              bg: AppColors.successBg,
                              fg: AppColors.success,
                            ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _kv(l.need, fmt(r.goal)),
                      _kv(l.collected, fmt(r.collected)),
                      _kv(l.paidOut, fmt(r.paidOut)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.donorsCount(r.donors),
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
  }

  Widget _kv(String k, String v) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(k, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        Text(v, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    ),
  );

  List<Widget> _queue(AppLocalizations l) {
    String tabLabel(ReviewKind k) => switch (k) {
      ReviewKind.request => l.tabRequests,
      ReviewKind.details => l.tabDetails,
      ReviewKind.receipt => l.tabReceipts,
      ReviewKind.volunteer => l.tabVolunteers,
    };
    final items = _queueItems.where((r) => r.kind == _tab);
    return [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.tint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(l.adminRule, style: const TextStyle(fontSize: 13)),
      ),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final k in ReviewKind.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    '${tabLabel(k)} · ${_queueItems.where((r) => r.kind == k).length}',
                  ),
                  selected: _tab == k,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _tab == k ? Colors.white : AppColors.inkSoft,
                  ),
                  onSelected: (_) => setState(() => _tab = k),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      for (final it in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    it.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(it.sub),
                  Text(
                    it.note,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                  if (it.hasEvidence) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Pill(
                          l.attachments(it.photos, it.videos, it.docs),
                          bg: AppColors.tint,
                          fg: AppColors.primary,
                        ),
                        TextButton.icon(
                          onPressed: () => _showEvidence(context, it),
                          icon: const Icon(Icons.visibility_outlined, size: 18),
                          label: Text(l.viewEvidence),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  switch (_decisions[it.id]) {
                    null => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton(
                          onPressed: () => setState(
                            () => _decisions[it.id] = _Decision.approved,
                          ),
                          child: Text(
                            it.kind == ReviewKind.receipt ||
                                    it.kind == ReviewKind.volunteer
                                ? l.stateCounted
                                : l.approve,
                          ),
                        ),
                        if (it.kind == ReviewKind.request)
                          OutlinedButton(
                            onPressed: () => _askMore(context, it),
                            child: Text(l.requestMore),
                          ),
                        OutlinedButton(
                          onPressed: () => setState(
                            () => _decisions[it.id] = _Decision.rejected,
                          ),
                          child: Text(l.reject),
                        ),
                      ],
                    ),
                    _Decision.approved => Pill(
                      l.approved,
                      bg: AppColors.successBg,
                      fg: AppColors.success,
                    ),
                    _Decision.rejected => Pill(
                      l.rejected,
                      bg: AppColors.urgentBg,
                      fg: AppColors.urgent,
                    ),
                    _Decision.more => Pill(
                      l.requestedMore,
                      bg: AppColors.tint,
                      fg: AppColors.primary,
                    ),
                  },
                ],
              ),
            ),
          ),
        ),
    ];
  }

  Future<void> _askMore(BuildContext context, ReviewItem it) async {
    final l = AppLocalizations.of(context)!;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          24 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.requestMoreHint,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextField(
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: '…',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.send),
            ),
          ],
        ),
      ),
    );
    if (ok == true) setState(() => _decisions[it.id] = _Decision.more);
  }

  void _showEvidence(BuildContext context, ReviewItem it) {
    final l = AppLocalizations.of(context)!;
    Widget tile(IconData icon) => Container(
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(child: Icon(icon, color: AppColors.logoBlue, size: 32)),
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                it.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                l.attachments(it.photos, it.videos, it.docs),
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (var i = 0; i < it.photos; i++)
                    tile(Icons.image_outlined),
                  for (var i = 0; i < it.videos; i++)
                    tile(Icons.play_circle_outline),
                  for (var i = 0; i < it.docs; i++)
                    tile(Icons.description_outlined),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l.demoFiles,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Decision { approved, rejected, more }
