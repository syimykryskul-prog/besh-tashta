import 'package:flutter/material.dart';

import '../data/ai_thanks.dart';
import '../data/models.dart';
import '../data/repo.dart';
import '../data/session.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/v2.dart';
import '../widgets/fund_extras.dart';
import '../widgets/payment_sheet.dart';
import 'auth_screen.dart';
import 'help_screens.dart';

/// Карточка сбора: история, реквизиты, оплата через ELQR или чек.
class NeedyDetailScreen extends StatelessWidget {
  const NeedyDetailScreen(this.id, {super.key});
  final String id;

  /// Кнопка «Помочь» на карточке сбора: открыть сбор и сразу оплату.
  static void openAndHelp(BuildContext context, Fundraiser f) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => NeedyDetailScreen(f.id)));
    NeedyDetailScreen(f.id)._showPay(context, f);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: Store.fundraisers,
    builder: (context, all, _) {
      final f = all.where((f) => f.id == id).firstOrNull;
      return f == null ? _removed(context) : _build(context, f);
    },
  );

  /// Сбор удалён по жалобам: деньги переданы в фонд.
  Widget _removed(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.fundraiser)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.block, size: 48, color: AppColors.urgent),
            const SizedBox(height: 12),
            Text(l.fundraiserRemoved, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _build(BuildContext context, Fundraiser f) {
    final l = AppLocalizations.of(context)!;
    final role = Session.adminRole;
    final canEdit = role == AdminRole.owner || role == AdminRole.editor;
    Widget number(String value, String label) => Expanded(
      child: Column(
        children: [
          FittedBox(child: Text(value, style: numberStyle(17))),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: V2.muted),
          ),
        ],
      ),
    );
    final left = (f.goal - f.collected).clamp(0, f.goal);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: GlassButton(
              onPhoto: true,
              icon: Icons.arrow_back,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        leadingWidth: 60,
        actions: [
          GlassButton(
            key: const Key('share'),
            onPhoto: true,
            icon: Icons.ios_share,
            tooltip: l.share,
            onTap: () => showShareSheet(context, f),
          ),
          const SizedBox(width: 12),
        ],
      ),
      bottomNavigationBar: f.isClosed
          ? null
          : Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: softShadow,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          key: const Key('shareBottom'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 54),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: () => showShareSheet(context, f),
                          icon: const Icon(Icons.share_outlined),
                          label: FittedBox(child: Text(l.share)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 3,
                        child: GradientButton(
                          key: const Key('helpBtn'),
                          icon: Icons.favorite,
                          label: l.helpBtn,
                          onPressed: () => _showPay(context, f),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              FundPhoto(
                f.category,
                height: 320,
                radius: 0,
                iconSize: 72,
                url: f.coverUrl,
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 120,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.18),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Transform.translate(
            offset: const Offset(0, -28),
            child: Container(
              decoration: BoxDecoration(
                color: V2.bg,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _content(context, l, f, canEdit, number, left),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    AppLocalizations l,
    Fundraiser f,
    bool canEdit,
    Widget Function(String, String) number,
    int left,
  ) => [
    Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        if (f.isClosed)
          TagChip(
            l.fundClosed,
            bg: const Color(0xFFDFF3E6),
            fg: const Color(0xFF17663A),
            icon: Icons.check_circle,
          )
        else if (f.urgent)
          TagChip(l.urgent, bg: V2.amber, fg: V2.amberInk),
        TagChip(
          categoryLabel(l, f.category),
          bg: AppColors.tint,
          fg: AppColors.ink,
        ),
        TagChip(
          f.city,
          bg: AppColors.tint,
          fg: AppColors.ink,
          icon: Icons.location_on_outlined,
        ),
      ],
    ),
    const SizedBox(height: 10),
    Text(f.name, style: headingStyle(context, 22, weight: FontWeight.w700)),
    const SizedBox(height: 12),
    Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified, color: V2.green),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.verifiedByFund,
                  style: TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  l.verifiedDetails,
                  style: TextStyle(color: AppColors.success, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: 14),
    SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FundProgress(f, large: true),
          if (!f.isClosed) ...[const SizedBox(height: 12), HelpingNowBadge(f)],
          const Divider(height: 28),
          Row(
            children: [
              number('${f.donors}', l.helpedShort),
              number(fmt(left), l.remainingLabel),
              number(f.isClosed ? '0' : '${12 + f.id.length}', l.daysLabel),
            ],
          ),
        ],
      ),
    ),
    const SizedBox(height: 18),
    Text(l.story, style: headingStyle(context, 17)),
    const SizedBox(height: 6),
    Text(f.story, style: const TextStyle(fontSize: 15, height: 1.45)),
    if (f.needs.isNotEmpty && !f.isClosed) ...[
      const SizedBox(height: 14),
      Text(l.itemsNeeded, style: const TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final k in f.needs)
            Chip(
              avatar: Icon(itemKindIcon(k), size: 16),
              label: Text(itemKindLabel(l, k)),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    ],
    if (f.budget.isNotEmpty) ...[const SizedBox(height: 14), BudgetCard(f)],
    const SizedBox(height: 18),
    if (f.isClosed || f.report.isNotEmpty) ...[
      FundReportCard(f),
      const SizedBox(height: 18),
    ],
    Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.transferDetails,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              l.fundAccount(f.name),
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              l.accountPlaceholder,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 18),
    if (f.isClosed)
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.successBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                f.collected >= f.goal ? l.fullyCollected : l.fundClosed,
                style: TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      )
    else ...[
      OutlinedButton.icon(
        key: const Key('receipt'),
        onPressed: () => _showReceipt(context, f),
        icon: const Icon(Icons.receipt_long),
        label: Text(l.iTransferred),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        key: const Key('giveItem'),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ItemDonationScreen(fundraiserId: f.id),
          ),
        ),
        icon: const Icon(Icons.checkroom),
        label: Text(l.giveItems),
      ),
      const SizedBox(height: 6),
      TextButton.icon(
        key: const Key('complain'),
        style: TextButton.styleFrom(foregroundColor: AppColors.muted),
        onPressed: () => showComplaintSheet(context, f),
        icon: const Icon(Icons.flag_outlined),
        label: Text(l.reportProblem),
      ),
      if (canEdit) ...[
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: () => Repo.guard(() => Repo.closeFundraiser(f.id)),
          icon: const Icon(Icons.lock_outline),
          label: Text(l.closeFundraiser),
        ),
      ],
    ],
    const SizedBox(height: 22),
    FundComments(f),
    const SizedBox(height: 24),
  ];

  Future<void> _showPay(BuildContext context, Fundraiser f) async {
    if (Repo.remote && Session.user.value == null) {
      _askSignIn(context);
      return;
    }
    if (Store.isBlocked(Session.user.value?.phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.youAreBlocked)),
      );
      return;
    }
    final r = await showModalBottomSheet<PayResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _PaySheet(),
    );
    if (r == null || !context.mounted) return;
    final amount = r.amount;
    final lang = Localizations.localeOf(context).languageCode;
    if (Repo.remote) {
      if (r.monthly) {
        await Repo.guard(
          () => Repo.subscribe(amount, DateTime.now().day.clamp(1, 28)),
        );
        if (!context.mounted) return;
      }
      // Сумма засчитается, когда банк подтвердит оплату.
      final paid = await showPaymentSheet(
        context,
        purpose: 'donation',
        amount: amount,
        fundraiserId: f.id,
        anonymous: r.anonymous,
      );
      if (paid == null || !context.mounted) return;
      final bt = beshTashtaFor(amount);
      final ai = await Repo.thanks(amount, f.id, lang);
      if (!context.mounted) return;
      final (ru, ky) = AiThanks.generateBoth(
        name: Session.user.value?.name,
        amount: amount,
        target: f.name,
        beshTashta: bt,
        honoree: r.honoree,
      );
      var text = ai ?? (lang == 'ky' ? ky : ru);
      if (ai != null && r.honoree != null) {
        text += lang == 'ky'
            ? '\n${r.honoree} урматына жасалган жардам.'
            : '\nПожертвование сделано в честь: ${r.honoree}.';
      }
      _showThanks(context, aiText: text, earned: bt);
      return;
    }
    if (r.monthly) Store.subscribe(amount, DateTime.now().day.clamp(1, 28));
    final bt = beshTashtaFor(amount);
    final (ru, ky) = AiThanks.generateBoth(
      name: Session.user.value?.name,
      amount: amount,
      target: f.name,
      beshTashta: bt,
      honoree: r.honoree,
    );
    Store.donate(f.id, amount, ru, ky, r.anonymous);
    _showThanks(context, aiText: lang == 'ky' ? ky : ru, earned: bt);
  }

  void _askSignIn(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.signInToHelp)),
    );
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const PhoneScreen()));
  }

  Future<void> _showReceipt(BuildContext context, Fundraiser f) async {
    if (Repo.remote && Session.user.value == null) {
      _askSignIn(context);
      return;
    }
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ReceiptSheet(fundraiserId: f.id),
    );
    if (ok == true && context.mounted) _showThanks(context);
  }

  void _showThanks(BuildContext context, {String? aiText, int earned = 0}) {
    final l = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.favorite, color: AppColors.primary, size: 48),
                const SizedBox(height: 10),
                Text(
                  l.thanks,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(l.thanksHint, textAlign: TextAlign.center),
                if (aiText != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.tint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                l.aiThanks,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(aiText, style: const TextStyle(height: 1.4)),
                      ],
                    ),
                  ),
                ],
                if (earned > 0) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const NanIcon(size: 24),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l.beshTashtaEarned(earned),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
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
          const Positioned.fill(child: ConfettiBurst()),
        ],
      ),
    );
  }
}

/// Что выбрал благотворитель в окне оплаты.
class PayResult {
  const PayResult(
    this.amount, {
    this.monthly = false,
    this.honoree,
    this.anonymous = false,
  });
  final int amount;
  final bool monthly;

  /// Скрыть имя и сумму в списках и рейтинге.
  final bool anonymous;

  /// В честь кого пожертвование (имя и повод) или null.
  final String? honoree;
}

class _PaySheet extends StatefulWidget {
  const _PaySheet();

  @override
  State<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends State<_PaySheet> {
  static const _base = [500, 1000, 3000, 5000];
  final int _last = Store.lastAmount.value;
  late int _amount = _last;
  late final _amounts = _base.contains(_last) ? _base : [..._base, _last];
  bool _monthly = false;
  bool _anonymous = false;
  bool _honor = false;
  int _occasion = 0;
  final _honoree = TextEditingController();

  @override
  void dispose() {
    _honoree.dispose();
    super.dispose();
  }

  PayResult _result(AppLocalizations l) {
    String? h;
    if (_honor && _honoree.text.trim().isNotEmpty) {
      final occ = [l.occBirthday, l.occMemory, l.occThanks][_occasion];
      h = '${_honoree.text.trim()} ($occ)';
    }
    return PayResult(
      _amount,
      monthly: _monthly,
      honoree: h,
      anonymous: _anonymous,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        28 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.donationAmount,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in _amounts)
                ChoiceChip(
                  label: Text(l.som(fmt(a))),
                  selected: a == _amount,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: a == _amount ? Colors.white : AppColors.inkSoft,
                  ),
                  onSelected: (_) => setState(() => _amount = a),
                ),
            ],
          ),
          if (_amount == _last && _last != 1000)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l.lastAmountNote,
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ),
          SwitchListTile(
            key: const Key('anonSwitch'),
            contentPadding: EdgeInsets.zero,
            value: _anonymous,
            onChanged: (v) => setState(() => _anonymous = v),
            secondary: const Icon(Icons.visibility_off_outlined),
            title: Text(l.anonymousHelp),
            subtitle: Text(l.anonymousHint),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _monthly,
            onChanged: (v) => setState(() => _monthly = v),
            title: Text(l.monthly),
            subtitle: _monthly ? Text(l.monthlyNote) : null,
          ),
          SwitchListTile(
            key: const Key('honorSwitch'),
            contentPadding: EdgeInsets.zero,
            value: _honor,
            onChanged: (v) => setState(() => _honor = v),
            title: Text(l.inHonor),
          ),
          if (_honor) ...[
            TextField(
              key: const Key('honoree'),
              controller: _honoree,
              decoration: InputDecoration(
                labelText: l.honoreeName,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final (i, t) in [
                  l.occBirthday,
                  l.occMemory,
                  l.occThanks,
                ].indexed)
                  ChoiceChip(
                    label: Text(t),
                    selected: _occasion == i,
                    onSelected: (_) => setState(() => _occasion = i),
                  ),
              ],
            ),
          ],
          // С сервером настоящий QR появится на следующем шаге.
          if (!Repo.remote) ...[
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.line, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.qr_code_2, size: 120, color: AppColors.ink),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.elqrHint,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context, _result(l)),
            child: Text(l.pay(l.som(fmt(_amount)))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.close),
          ),
        ],
      ),
    );
  }
}

class _ReceiptSheet extends StatefulWidget {
  const _ReceiptSheet({required this.fundraiserId});
  final String fundraiserId;

  @override
  State<_ReceiptSheet> createState() => _ReceiptSheetState();
}

class _ReceiptSheetState extends State<_ReceiptSheet> {
  bool _attached = false;
  final _amount = TextEditingController();
  final List<PickedFile> _files = [];
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _attach() async {
    if (!Repo.remote) return setState(() => _attached = true);
    final f = await FilePick.photo();
    if (f != null) setState(() => _files..clear()..add(f));
  }

  bool get _ok =>
      !Repo.remote || ((int.tryParse(_amount.text) ?? 0) > 0 && _files.isNotEmpty);

  Future<void> _send() async {
    setState(() => _busy = true);
    final ok = await Repo.guard(
      () => Repo.sendReceipt(
        widget.fundraiserId,
        int.parse(_amount.text),
        _files,
      ).then((_) => true),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        28 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.sendReceipt,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            l.receiptHint,
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l.amountSom,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _attach,
            icon: Icon(
              _attached || _files.isNotEmpty
                  ? Icons.check_circle
                  : Icons.attach_file,
            ),
            label: Text(
              _attached || _files.isNotEmpty
                  ? l.receiptAttached
                  : l.attachReceipt,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: !_ok || _busy
                ? null
                : Repo.remote
                ? _send
                : () => Navigator.pop(context, true),
            child: Text(_busy ? l.sending : l.sendForReview),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.close),
          ),
        ],
      ),
    );
  }
}
