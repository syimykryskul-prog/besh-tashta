import 'package:flutter/material.dart';

import '../data/ai_thanks.dart';
import '../data/models.dart';
import '../data/session.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'help_screens.dart';

/// Карточка сбора: история, реквизиты, оплата через ELQR или чек.
class NeedyDetailScreen extends StatelessWidget {
  const NeedyDetailScreen(this.id, {super.key});
  final String id;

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
            const Icon(Icons.block, size: 48, color: AppColors.urgent),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(l.fundraiser),
        actions: [
          IconButton(
            key: const Key('share'),
            tooltip: l.share,
            onPressed: () => showShareSheet(context, f),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const PhotoPlaceholder(height: 200, radius: 20),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (f.isClosed)
                Pill(
                  l.fundClosed,
                  bg: AppColors.successBg,
                  fg: AppColors.success,
                )
              else if (f.urgent)
                Pill(l.urgent, bg: AppColors.urgentBg, fg: AppColors.urgent),
              Pill(
                categoryLabel(l, f.category),
                bg: AppColors.tint,
                fg: AppColors.primary,
              ),
              Pill(f.city, bg: AppColors.line, fg: AppColors.inkSoft),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            f.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.verified, size: 18, color: AppColors.success),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l.verifiedDetails,
                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FundProgress(f, large: true),
                  const SizedBox(height: 6),
                  Text(
                    l.helpedPeople(f.donors),
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l.story,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(f.story, style: const TextStyle(fontSize: 15, height: 1.45)),
          if (f.needs.isNotEmpty && !f.isClosed) ...[
            const SizedBox(height: 14),
            Text(
              l.itemsNeeded,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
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
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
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
                  const Icon(Icons.check_circle, color: AppColors.success),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      f.collected >= f.goal ? l.fullyCollected : l.fundClosed,
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            FilledButton.icon(
              onPressed: () => _showPay(context, f),
              icon: const Icon(Icons.qr_code_2),
              label: Text(l.donateElqr),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _showReceipt(context),
              icon: const Icon(Icons.receipt_long),
              label: Text(l.iTransferred),
            ),
            const SizedBox(height: 10),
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
                onPressed: () => Store.closeFundraiser(f.id),
                icon: const Icon(Icons.lock_outline),
                label: Text(l.closeFundraiser),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _showPay(BuildContext context, Fundraiser f) async {
    final r = await showModalBottomSheet<PayResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _PaySheet(),
    );
    if (r == null || !context.mounted) return;
    final amount = r.amount;
    if (r.monthly) Store.subscription.value = amount;
    final bt = beshTashtaFor(amount);
    final (ru, ky) = AiThanks.generateBoth(
      name: Session.user.value?.name,
      amount: amount,
      target: f.name,
      beshTashta: bt,
      honoree: r.honoree,
    );
    Store.donate(f.id, amount, ru, ky);
    final lang = Localizations.localeOf(context).languageCode;
    _showThanks(context, aiText: lang == 'ky' ? ky : ru, earned: bt);
  }

  Future<void> _showReceipt(BuildContext context) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _ReceiptSheet(),
    );
    if (ok == true && context.mounted) _showThanks(context);
  }

  void _showThanks(BuildContext context, {String? aiText, int earned = 0}) {
    final l = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite, color: AppColors.primary, size: 48),
            const SizedBox(height: 10),
            Text(
              l.thanks,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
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
                        const Icon(
                          Icons.auto_awesome,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l.aiThanks,
                            style: const TextStyle(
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
                      style: const TextStyle(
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
    );
  }
}

/// Что выбрал благотворитель в окне оплаты.
class PayResult {
  const PayResult(this.amount, {this.monthly = false, this.honoree});
  final int amount;
  final bool monthly;

  /// В честь кого пожертвование (имя и повод) или null.
  final String? honoree;
}

class _PaySheet extends StatefulWidget {
  const _PaySheet();

  @override
  State<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends State<_PaySheet> {
  static const _amounts = [500, 1000, 3000, 5000];
  int _amount = 1000;
  bool _monthly = false;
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
    return PayResult(_amount, monthly: _monthly, honoree: h);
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
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.line, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.qr_code_2,
                size: 120,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.elqrHint,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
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
  const _ReceiptSheet();

  @override
  State<_ReceiptSheet> createState() => _ReceiptSheetState();
}

class _ReceiptSheetState extends State<_ReceiptSheet> {
  bool _attached = false;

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
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 14),
          TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l.amountSom,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => setState(() => _attached = true),
            icon: Icon(_attached ? Icons.check_circle : Icons.attach_file),
            label: Text(_attached ? l.receiptAttached : l.attachReceipt),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.sendForReview),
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
