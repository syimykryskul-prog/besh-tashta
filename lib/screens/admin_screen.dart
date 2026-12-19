import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../data/session.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/v2.dart';
import 'auction_screen.dart';
import 'help_screens.dart';
import 'reports_screen.dart';
import 'users_admin_screen.dart';

/// Кабинет администратора: дашборд, отчёты, очередь проверки.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

enum _View { dash, queue, access }

class _AdminScreenState extends State<AdminScreen> {
  _View _view = _View.dash;

  /// Владелец и «Изменение» могут менять, «Только просмотр» — нет.
  bool get _canEdit => Session.adminRole != AdminRole.viewer;
  bool get _isOwner => Session.adminRole == AdminRole.owner;
  ReviewKind _tab = ReviewKind.request;

  /// id → решение администратора.
  final Map<String, _Decision> _decisions = {};

  /// Очередь: с сервером — заявки, реквизиты, чеки, участие из базы.
  /// В демо — новая заявка из прототипа (если отправлена) + примеры.
  List<ReviewItem> get _queueItems {
    final app = Repo.remote ? null : Session.application.value;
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
      ...Store.reviewQueue.value,
    ];
  }

  /// Решение по записи из очереди (с сервером — сразу в базу).
  Future<void> _decide(ReviewItem it, _Decision d, {String note = ''}) async {
    setState(() => _decisions[it.id] = d);
    if (!Repo.remote) return;
    final ok = await Repo.guard(
      () => Repo.review(it, switch (d) {
        _Decision.approved => 'approved',
        _Decision.rejected => 'rejected',
        _Decision.more => 'need_info',
      }, note: note).then((_) => true),
    );
    if (ok != true && mounted) setState(() => _decisions.remove(it.id));
  }

  @override
  void initState() {
    super.initState();
    // Свежие цифры при каждом открытии кабинета.
    if (Repo.remote) Repo.refresh();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      Store.reviewQueue,
      Store.dash,
      Store.fundReports,
      Store.admins,
    ]),
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final pending = _queueItems
        .where((r) => !_decisions.containsKey(r.id))
        .length;
    return Scaffold(
      body: V2Body(
        bottomSpace: 96,
        header: PageHeader(
          dark: true,
          title: l.admin,
          leading: GlassButton(
            icon: Icons.arrow_back,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onTap: () => Navigator.of(context).maybePop(),
          ),
          child: pending > 0
              ? Material(
                  color: V2.amber,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _view = _View.queue),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.pending_actions, color: V2.amberInk),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l.pendingReviewN(pending),
                              style: const TextStyle(
                                color: V2.amberInk,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: V2.amberInk),
                        ],
                      ),
                    ),
                  ),
                )
              : null,
        ),
        children: [
          if (!_canEdit)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.urgentBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.visibility_outlined, color: AppColors.urgent),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l.viewOnlyBanner)),
                ],
              ),
            ),
          SegmentedButton<_View>(
            segments: [
              ButtonSegment(value: _View.dash, label: Text(l.dashboard)),
              ButtonSegment(value: _View.queue, label: Text(l.review(pending))),
              if (_isOwner)
                ButtonSegment(value: _View.access, label: Text(l.access)),
            ],
            selected: {_view},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _view = s.first),
          ),
          const SizedBox(height: 14),
          ...switch (_view) {
            _View.dash => _dashboard(l, pending),
            _View.queue => _queue(l),
            _View.access => _access(l),
          },
        ],
      ),
      floatingActionButton: _canEdit
          ? FloatingActionButton.extended(
              onPressed: () => _createMenu(context),
              icon: const Icon(Icons.add),
              label: Text(l.openFundraiser),
            )
          : null,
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
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              if (sub.isNotEmpty)
                Text(
                  sub,
                  style: TextStyle(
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

    final dash = Store.dash.value;
    final monthly = dash.monthly.isEmpty ? const [0] : dash.monthly;
    final months = dash.monthLabels;
    final maxMonth = monthly.reduce((a, b) => a > b ? a : b).clamp(1, 1 << 62);
    final pct = dash.changePct;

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
              l.som(fmt(dash.collectedMonth)),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (!Repo.remote)
              Text(l.vsLastMonth, style: const TextStyle(color: Colors.white))
            else if (pct != null)
              Text(
                l.vsLastMonthPct('${pct >= 0 ? '+' : ''}$pct%'),
                style: const TextStyle(color: Colors.white),
              ),
            const SizedBox(height: 6),
            Text(
              '${l.allTime}: ${l.som(fmt(dash.collectedTotal))}',
              style: const TextStyle(color: Color(0xFFDCE9F5)),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: tile('${dash.activeFundraisers}', l.activeFundraisers, '')),
          const SizedBox(width: 10),
          Expanded(child: tile('${dash.closedFundraisers}', l.closedFundraisers, '')),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: tile('${dash.onlineShare}%', l.viaElqr, l.byReceipts)),
          const SizedBox(width: 10),
          Expanded(child: tile('+${dash.newMembers}', l.newMembers, '')),
        ],
      ),
      const SizedBox(height: 10),
      Card(
        color: AppColors.urgentBg,
        child: ListTile(
          onTap: () => setState(() => _view = _View.queue),
          leading: Icon(Icons.pending_actions, color: AppColors.urgent),
          title: Text(
            l.awaitingReview,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          trailing: Text(
            '$pending',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.urgent,
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Card(
        child: ListTile(
          key: const Key('complaintsTile'),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const ComplaintsScreen())),
          leading: Icon(Icons.flag_outlined, color: AppColors.urgent),
          title: Text(
            l.complaints,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          trailing: ValueListenableBuilder(
            valueListenable: Store.fundraisers,
            builder: (context, all, _) => Text(
              '${all.where((f) => f.complaints > complaintsReviewThreshold).length}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.urgent,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Card(
        child: ListTile(
          key: const Key('goodsTile'),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const AdminGoodsScreen())),
          leading: Icon(Icons.checkroom, color: AppColors.primary),
          title: Text(
            l.goodsAndServices,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          trailing: ValueListenableBuilder(
            valueListenable: Store.itemOffers,
            builder: (context, items, _) => Text(
              '${items.where((o) => o.state == OfferState.pending).length}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Card(
        child: ListTile(
          key: const Key('reportsTile'),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const ReportsScreen())),
          leading: Icon(Icons.calendar_month, color: AppColors.primary),
          title: Text(
            l.reportsByDay,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(l.reportsByDayHint),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
      const SizedBox(height: 10),
      Card(
        child: ListTile(
          key: const Key('usersTile'),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const UsersAdminScreen())),
          leading: Icon(
            Icons.manage_accounts_outlined,
            color: AppColors.urgent,
          ),
          title: Text(
            l.users,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(l.usersHint),
          trailing: ValueListenableBuilder(
            valueListenable: Store.moderation,
            builder: (context, m, _) => Text(
              '${m.values.where((x) => x.blocked).length}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.urgent,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Card(
        child: ListTile(
          key: const Key('auctionTile'),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const AuctionScreen())),
          leading: Icon(Icons.gavel, color: V2.limeInk),
          title: Text(
            l.auction,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(l.auctionActive),
          trailing: ValueListenableBuilder(
            valueListenable: Store.auctions,
            builder: (context, lots, _) => Text(
              '${lots.where((a) => !a.isEnded(DateTime.now())).length}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: V2.limeInk,
              ),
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
                for (var i = 0; i < monthly.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: 110 * monthly[i] / maxMonth,
                            decoration: BoxDecoration(
                              color: i == monthly.length - 1
                                  ? AppColors.primary
                                  : AppColors.logoBlue.withValues(alpha: 0.45),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            i < months.length ? months[i] : '',
                            style: TextStyle(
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
            key: const Key('openReportsExcel'),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ReportsScreen())),
            icon: const Icon(Icons.grid_on, size: 18),
            label: const Text('Excel'),
          ),
        ],
      ),
      for (final r in Store.fundReports.value)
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
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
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
        Text(k, style: TextStyle(color: AppColors.muted, fontSize: 12)),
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
                    style: TextStyle(color: AppColors.muted, fontSize: 13),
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
                          onPressed: !_canEdit
                              ? null
                              : () => _decide(it, _Decision.approved),
                          child: Text(
                            it.kind == ReviewKind.receipt ||
                                    it.kind == ReviewKind.volunteer
                                ? l.stateCounted
                                : l.approve,
                          ),
                        ),
                        if (it.kind == ReviewKind.request)
                          OutlinedButton(
                            onPressed: !_canEdit
                                ? null
                                : () => _askMore(context, it),
                            child: Text(l.requestMore),
                          ),
                        OutlinedButton(
                          onPressed: !_canEdit
                              ? null
                              : () => _decide(it, _Decision.rejected),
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
    final note = TextEditingController();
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
              controller: note,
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
    if (ok == true) await _decide(it, _Decision.more, note: note.text.trim());
    note.dispose();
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
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 12),
              if (Repo.remote)
                _RemoteEvidence(it, tile: tile)
              else ...[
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
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _access(AppLocalizations l) {
    String roleLabel(AdminRole r) => switch (r) {
      AdminRole.owner => l.roleOwner,
      AdminRole.editor => l.roleEditor,
      AdminRole.viewer => l.roleViewer,
    };
    return [
      Text(l.accessIntro, style: TextStyle(color: AppColors.muted)),
      const SizedBox(height: 12),
      for (final a in Store.admins.value)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  UserAvatar(name: a.name, radius: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          a.phone,
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (a.role == AdminRole.owner)
                    Pill(
                      roleLabel(a.role),
                      bg: AppColors.tint,
                      fg: AppColors.primary,
                    )
                  else
                    PopupMenuButton<String>(
                      tooltip: roleLabel(a.role),
                      onSelected: (v) {
                        final r = switch (v) {
                          'editor' => AdminRole.editor,
                          'viewer' => AdminRole.viewer,
                          _ => null,
                        };
                        Repo.guard(
                          () => r == null
                              ? Repo.removeStaff(a)
                              : Repo.setStaff(
                                  AdminAccess(
                                    a.name,
                                    a.phone,
                                    r,
                                    userId: a.userId,
                                  ),
                                ),
                        );
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'editor',
                          child: Text(l.roleEditor),
                        ),
                        PopupMenuItem(
                          value: 'viewer',
                          child: Text(l.roleViewer),
                        ),
                        PopupMenuItem(
                          value: 'remove',
                          child: Text(l.removeAccess),
                        ),
                      ],
                      child: Pill(
                        '${roleLabel(a.role)} ▾',
                        bg: a.role == AdminRole.editor
                            ? AppColors.successBg
                            : AppColors.urgentBg,
                        fg: a.role == AdminRole.editor
                            ? AppColors.success
                            : AppColors.urgent,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      OutlinedButton.icon(
        onPressed: () => _addAdmin(context),
        icon: const Icon(Icons.person_add_alt),
        label: Text(l.addAdmin),
      ),
    ];
  }

  /// Админ выбирает сотрудника из зарегистрированных пользователей
  /// по номеру телефона (или имени) и даёт права.
  Future<void> _addAdmin(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    var query = '';
    (String, String)? picked;
    var role = AdminRole.viewer;
    String digits(String v) => v.replaceAll(RegExp(r'\D'), '');
    bool isStaff((String, String) u) =>
        Store.admins.value.any((a) => digits(a.phone) == digits(u.$2));
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final q = query.trim().toLowerCase();
          // «0700 111 222» и «+996 700 111 222» — один и тот же номер.
          final qd = digits(q).replaceFirst(RegExp(r'^0'), '');
          final found = Store.users.value
              .where(
                (u) =>
                    q.isEmpty ||
                    u.$1.toLowerCase().contains(q) ||
                    (qd.isNotEmpty && digits(u.$2).contains(qd)),
              )
              .toList();
          return SingleChildScrollView(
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
                  l.addAdmin,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.chooseStaff,
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('staffSearch'),
                  keyboardType: TextInputType.text,
                  onChanged: (v) => setSheet(() => query = v),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    labelText: l.searchUserHint,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (found.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      l.noUsersFound,
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                for (final u in found.take(5))
                  RadioGroup<String>(
                    groupValue: picked?.$2,
                    onChanged: (_) {},
                    child: ListTile(
                      key: Key('user_${digits(u.$2)}'),
                      contentPadding: EdgeInsets.zero,
                      enabled: !isStaff(u),
                      leading: LetterAvatar(u.$1, size: 36, border: false),
                      title: Text(
                        u.$1,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        isStaff(u) ? '${u.$2} · ${l.alreadyStaff}' : u.$2,
                      ),
                      trailing: isStaff(u)
                          ? const Icon(Icons.verified_user_outlined)
                          : Radio<String>(value: u.$2),
                      onTap: () => setSheet(() => picked = u),
                    ),
                  ),
                const SizedBox(height: 10),
                SegmentedButton<AdminRole>(
                  segments: [
                    ButtonSegment(
                      value: AdminRole.editor,
                      label: Text(l.roleEditor),
                    ),
                    ButtonSegment(
                      value: AdminRole.viewer,
                      label: Text(l.roleViewer),
                    ),
                  ],
                  selected: {role},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setSheet(() => role = s.first),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  key: const Key('grantAccess'),
                  onPressed: picked == null
                      ? null
                      : () => Navigator.pop(ctx, true),
                  child: Text(l.grantAccess),
                ),
              ],
            ),
          );
        },
      ),
    );
    if (ok == true && picked != null) {
      final u = picked!;
      await Repo.guard(
        () => Repo.setStaff(
          AdminAccess(u.$1, u.$2, role, userId: Repo.userIdFor(u.$2)),
        ),
      );
    }
  }

  void _createMenu(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.volunteer_activism_outlined),
              title: Text(l.openFundraiser),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NewFundraiserScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.fact_check_outlined),
              title: Text(l.addReport),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NewReportScreen()),
                );
              },
            ),
            ListTile(
              key: const Key('menuExpense'),
              leading: const Icon(Icons.remove_circle_outline),
              title: Text(l.addExpense),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                );
              },
            ),
            ListTile(
              key: const Key('menuNewLot'),
              leading: const Icon(Icons.gavel),
              title: Text(l.newLot),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const NewLotScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: Text(l.writeNews),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NewNewsScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Администратор открывает сбор сам; все получают уведомление.
class NewFundraiserScreen extends StatefulWidget {
  const NewFundraiserScreen({super.key});

  @override
  State<NewFundraiserScreen> createState() => _NewFundraiserScreenState();
}

class _NewFundraiserScreenState extends State<NewFundraiserScreen> {
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _goal = TextEditingController();
  final _story = TextEditingController();
  Category _category = Category.treatment;
  bool _urgent = false;

  @override
  void dispose() {
    for (final c in [_name, _city, _goal, _story]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      (int.tryParse(_goal.text) ?? 0) > 0 &&
      _story.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.newFundraiser)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          TextField(
            key: const Key('fName'),
            controller: _name,
            onChanged: (_) => setState(() {}),
            decoration: deco(l.title),
          ),
          const SizedBox(height: 12),
          TextField(controller: _city, decoration: deco(l.city)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in Category.values)
                ChoiceChip(
                  label: Text(categoryLabel(l, c)),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('fGoal'),
            controller: _goal,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: deco(l.goalSom),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('fStory'),
            controller: _story,
            minLines: 3,
            maxLines: 6,
            onChanged: (_) => setState(() {}),
            decoration: deco(l.story),
          ),
          SwitchListTile(
            value: _urgent,
            onChanged: (v) => setState(() => _urgent = v),
            title: Text(l.urgentLabel),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: !_valid
                ? null
                : () async {
                    final ok = await Repo.guard(() => Repo.addFundraiser(
                      Fundraiser(
                        id: 'new_${DateTime.now().microsecondsSinceEpoch}',
                        name: _name.text.trim(),
                        city: _city.text.trim(),
                        category: _category,
                        collected: 0,
                        goal: int.parse(_goal.text),
                        donors: 0,
                        story: _story.text.trim(),
                        urgent: _urgent,
                      ),
                    ).then((_) => true));
                    if (ok == true && context.mounted) Navigator.pop(context);
                  },
            child: Text(l.publishAndNotify),
          ),
        ],
      ),
    );
  }
}

/// Новость фонда; все получают уведомление.
class NewNewsScreen extends StatefulWidget {
  const NewNewsScreen({super.key});

  @override
  State<NewNewsScreen> createState() => _NewNewsScreenState();
}

class _NewNewsScreenState extends State<NewNewsScreen> {
  final _title = TextEditingController();
  final _text = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.writeNews)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          TextField(
            controller: _title,
            onChanged: (_) => setState(() {}),
            decoration: deco(l.newsTitle),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            minLines: 4,
            maxLines: 8,
            onChanged: (_) => setState(() {}),
            decoration: deco(l.newsText),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _title.text.trim().isEmpty
                ? null
                : () async {
                    final ok = await Repo.guard(() => Repo.addNews(
                      NewsItem(
                        DateTime.now(),
                        _title.text.trim(),
                        _text.text.trim(),
                      ),
                    ).then((_) => true));
                    if (ok == true && context.mounted) Navigator.pop(context);
                  },
            child: Text(l.publishAndNotify),
          ),
        ],
      ),
    );
  }
}

enum _Decision { approved, rejected, more }

/// Вложения заявки или чека с сервера: фото — превью, видео и документы —
/// открываются по временной ссылке.
class _RemoteEvidence extends StatelessWidget {
  const _RemoteEvidence(this.it, {required this.tile});
  final ReviewItem it;
  final Widget Function(IconData) tile;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return FutureBuilder(
      future: Repo.attachments(it),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Text(l.loadingEvidence),
              ],
            ),
          );
        }
        final files = snap.data ?? const [];
        if (files.isEmpty) return Text(l.noFiles);
        return GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            for (final (kind, url) in files)
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => launchUrl(
                  Uri.parse(url),
                  mode: LaunchMode.externalApplication,
                ),
                child: kind == 'photo'
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => tile(Icons.image_outlined),
                        ),
                      )
                    : tile(
                        kind == 'video'
                            ? Icons.play_circle_outline
                            : Icons.description_outlined,
                      ),
              ),
          ],
        );
      },
    );
  }
}
