import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../data/session.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/v2.dart';
import '../widgets/payment_sheet.dart';
import 'auth_screen.dart';

const _auctionGradient = [Color(0xFF003247), Color(0xFF004965), Color(0xFF0A6C8F)];

String _lang(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

/// Сколько осталось до конца торгов.
String timeLeft(AppLocalizations l, AuctionLot lot, DateTime now) {
  if (lot.isEnded(now)) return l.auctionEnded;
  final d = lot.endsAt.difference(now);
  return d.inDays > 0
      ? l.timeLeftDays(d.inDays, d.inHours % 24)
      : l.timeLeftHours(d.inHours, d.inMinutes % 60);
}

/// «Фото» лота: золотой градиент с орнаментом и молотком.
class LotPhoto extends StatelessWidget {
  const LotPhoto({super.key, this.height = 150, this.radius = 18});
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Container(
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _auctionGradient,
        ),
      ),
      child: CustomPaint(
        painter: const OrnamentPattern(opacity: 0.3, tile: 44),
        child: Center(
          child: Container(
            width: height * 0.5,
            height: height * 0.5,
            decoration: const BoxDecoration(
              color: Color(0x40FFFFFF),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.gavel, size: height * 0.28, color: Colors.white),
          ),
        ),
      ),
    ),
  );
}

/// Карточка на главной: вход в аукцион.
class AuctionPromoCard extends StatelessWidget {
  const AuctionPromoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ValueListenableBuilder(
      valueListenable: Store.auctions,
      builder: (context, lots, _) {
        final now = DateTime.now();
        final active = lots.where((a) => !a.isEnded(now)).length;
        return SoftCard(
          key: const Key('auctionPromo'),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _auctionGradient,
          ),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const AuctionScreen())),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0x33FFFFFF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.gavel, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.auction,
                      style: headingStyle(context, 17, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.auctionHint,
                      style: const TextStyle(
                        color: Color(0xE6FFFFFF),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${l.auctionActive}: $active',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        );
      },
    );
  }
}

/// Список лотов: идут торги / завершённые.
class AuctionScreen extends StatefulWidget {
  const AuctionScreen({super.key});

  @override
  State<AuctionScreen> createState() => _AuctionScreenState();
}

class _AuctionScreenState extends State<AuctionScreen> {
  bool _finished = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = _lang(context);
    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: Store.auctions,
        builder: (context, all, _) {
          final now = DateTime.now();
          final lots = all.where((a) => a.isEnded(now) == _finished).toList();
          final raised = all
              .where((a) => a.paid)
              .fold<int>(0, (s, a) => s + a.current);
          return V2Body(
            bottomSpace: 32,
            header: PageHeader(
              leading: GlassButton(
                icon: Icons.arrow_back,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              title: l.auction,
              subtitle: l.auctionHint,
              child: Row(
                children: [
                  const Icon(Icons.savings_outlined, color: Colors.white),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${l.raisedByAuction}: ${l.som(fmt(raised))}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            children: [
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l.auctionActive)),
                  ButtonSegment(value: true, label: Text(l.auctionFinished)),
                ],
                selected: {_finished},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => _finished = s.first),
              ),
              const SizedBox(height: 14),
              for (final lot in lots)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _LotCard(lot: lot, lang: lang, now: now),
                ),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l.auctionRules,
                        style: TextStyle(
                          color: AppColors.inkSoft,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LotCard extends StatelessWidget {
  const _LotCard({required this.lot, required this.lang, required this.now});
  final AuctionLot lot;
  final String lang;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final ended = lot.isEnded(now);
    return SoftCard(
      key: Key('lot_${lot.id}'),
      padding: const EdgeInsets.all(10),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => AuctionLotScreen(lotId: lot.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              const LotPhoto(height: 140),
              Positioned(
                left: 10,
                top: 10,
                child: TagChip(
                  timeLeft(l, lot, now),
                  icon: ended ? Icons.flag : Icons.schedule,
                ),
              ),
              if (lot.leader?.mine ?? false)
                Positioned(
                  right: 10,
                  top: 10,
                  child: TagChip(
                    l.youLead,
                    bg: V2.green,
                    fg: Colors.white,
                    icon: Icons.emoji_events,
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lot.titleFor(lang),
                  style: headingStyle(context, 16, weight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  l.fromOwner(lot.ownerFor(lang)),
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lot.bids.isEmpty ? l.startPriceLabel : l.currentBid,
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            l.som(fmt(lot.current)),
                            style: numberStyle(20, color: AppColors.ink),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      l.bidsCount(lot.bids.length),
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Лот: история, ставки, итог.
class AuctionLotScreen extends StatelessWidget {
  const AuctionLotScreen({super.key, required this.lotId});
  final String lotId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = _lang(context);
    return ValueListenableBuilder(
      valueListenable: Store.auctions,
      builder: (context, all, _) {
        final lot = all.firstWhere((a) => a.id == lotId);
        final now = DateTime.now();
        final ended = lot.isEnded(now);
        final leader = lot.leader;
        final target = lot.fundraiserId == null
            ? l.toFundGeneral
            : Store.fundraisers.value
                  .firstWhere((f) => f.id == lot.fundraiserId)
                  .name;
        final role = Session.adminRole;
        final canFinish = !ended && role != null && role != AdminRole.viewer;
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: GlassButton(
                icon: Icons.arrow_back,
                onPhoto: true,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              const LotPhoto(height: 300, radius: 0),
              Transform.translate(
                offset: const Offset(0, -28),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TagChip(
                        timeLeft(l, lot, now),
                        bg: ended ? AppColors.tint : V2.amber,
                        fg: ended ? AppColors.ink : V2.amberInk,
                        icon: ended ? Icons.flag : Icons.schedule,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        lot.titleFor(lang),
                        style: headingStyle(
                          context,
                          21,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.fromOwner(lot.ownerFor(lang)),
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 14),
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              lot.bids.isEmpty
                                  ? l.startPriceLabel
                                  : l.currentBid,
                              style: TextStyle(color: AppColors.muted),
                            ),
                            Text(
                              l.som(fmt(lot.current)),
                              key: const Key('currentBid'),
                              style: numberStyle(28, color: AppColors.ink),
                            ),
                            const SizedBox(height: 4),
                            if (!ended)
                              Text(
                                l.minBidNote(fmt(lot.minNext), fmt(lot.step)),
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            if (ended)
                              Text(
                                leader == null
                                    ? l.noWinner
                                    : l.winnerIs(
                                        leader.name,
                                        fmt(leader.amount),
                                      ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            if (leader?.mine ?? false) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TagChip(
                                  ended ? l.youWon : l.youLead,
                                  bg: V2.green,
                                  fg: Colors.white,
                                  icon: Icons.emoji_events,
                                ),
                              ),
                            ],
                            if (ended && lot.paid) ...[
                              const SizedBox(height: 8),
                              Text(
                                l.lotPaid,
                                style: TextStyle(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        lot.storyFor(lang),
                        style: TextStyle(
                          color: AppColors.inkSoft,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SoftCard(
                        child: Row(
                          children: [
                            Icon(
                              Icons.volunteer_activism,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.moneyGoesTo,
                                    style: TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    target,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SectionHeader(l.bidHistory),
                      SoftCard(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: lot.bids.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(14),
                                child: Text(l.noBidsYet),
                              )
                            : Column(
                                children: [
                                  for (final b in lot.bids.reversed)
                                    ListTile(
                                      dense: true,
                                      leading: LetterAvatar(
                                        b.name,
                                        size: 34,
                                        border: false,
                                      ),
                                      title: Text(
                                        b.name,
                                        style: TextStyle(
                                          fontWeight: b.mine
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${b.time.day.toString().padLeft(2, '0')}.'
                                        '${b.time.month.toString().padLeft(2, '0')} '
                                        '${b.time.hour.toString().padLeft(2, '0')}:'
                                        '${b.time.minute.toString().padLeft(2, '0')}',
                                      ),
                                      trailing: Text(
                                        l.som(fmt(b.amount)),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                      ),
                      if (canFinish) ...[
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          key: const Key('finishAuction'),
                          onPressed: () => _finish(context, lot),
                          icon: const Icon(Icons.flag_outlined),
                          label: Text(l.finishAuction),
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _bottom(context, l, lot, ended),
        );
      },
    );
  }

  Widget? _bottom(
    BuildContext context,
    AppLocalizations l,
    AuctionLot lot,
    bool ended,
  ) {
    final iWon = ended && (lot.leader?.mine ?? false) && !lot.paid;
    if (ended && !iWon) return null;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: softShadow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: iWon
              ? GradientButton(
                  key: const Key('payLot'),
                  icon: Icons.qr_code_2,
                  label: l.payLot(fmt(lot.current)),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    if (Repo.remote) {
                      // Победитель платит через ELQR; сервер засчитает
                      // сумму в сбор, рейтинг и лепёшки после вебхука банка.
                      final paid = await showPaymentSheet(
                        context,
                        purpose: 'auction',
                        lotId: lot.id,
                      );
                      if (paid == null) return;
                    } else {
                      Repo.payAuctionDemo(lot.id);
                    }
                    messenger.showSnackBar(SnackBar(content: Text(l.lotPaid)));
                  },
                )
              : GradientButton(
                  key: const Key('placeBid'),
                  icon: Icons.gavel,
                  label: l.placeBid,
                  onPressed: () => _bid(context, lot),
                ),
        ),
      ),
    );
  }

  Future<void> _finish(BuildContext context, AuctionLot lot) async {
    final l = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.finishAuction),
        content: Text(l.finishAuctionConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('finishYes'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.finishAuction),
          ),
        ],
      ),
    );
    if (ok == true) await Repo.guard(() => Repo.finishAuction(lot.id));
  }

  Future<void> _bid(BuildContext context, AuctionLot lot) async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (Session.user.value == null) {
      messenger.showSnackBar(SnackBar(content: Text(l.signInToBid)));
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const PhoneScreen()));
      return;
    }
    final amount = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _BidSheet(lot: lot),
    );
    if (amount == null) return;
    final r = await Repo.guard(() => Repo.placeBid(lot.id, amount));
    if (r == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (r) {
          BidResult.ok => l.bidPlaced,
          BidResult.tooLow => l.bidTooLow,
          BidResult.ended => l.auctionEnded,
          BidResult.signIn => l.signInToBid,
          BidResult.blocked => l.youAreBlocked,
        }),
      ),
    );
  }
}

class _BidSheet extends StatefulWidget {
  const _BidSheet({required this.lot});
  final AuctionLot lot;

  @override
  State<_BidSheet> createState() => _BidSheetState();
}

class _BidSheetState extends State<_BidSheet> {
  late final _ctrl = TextEditingController(text: '${widget.lot.minNext}');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  int get _value => int.tryParse(_ctrl.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lot = widget.lot;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.placeBid, style: headingStyle(context, 18)),
          const SizedBox(height: 4),
          Text(
            l.minBidNote(fmt(lot.minNext), fmt(lot.step)),
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('bidAmount'),
            controller: _ctrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l.yourBid,
              errorText: _value < lot.minNext ? l.bidTooLow : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final k in [1, 2, 5, 10])
                ActionChip(
                  label: Text('+${fmt(lot.step * k)}'),
                  onPressed: () => setState(
                    () => _ctrl.text = '${lot.minNext + lot.step * (k - 1)}',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            key: const Key('confirmBid'),
            onPressed: _value < lot.minNext
                ? null
                : () => Navigator.pop(context, _value),
            icon: const Icon(Icons.gavel),
            label: Text(l.placeBid),
          ),
        ],
      ),
    );
  }
}

/// Администратор выставляет лот.
class NewLotScreen extends StatefulWidget {
  const NewLotScreen({super.key});

  @override
  State<NewLotScreen> createState() => _NewLotScreenState();
}

class _NewLotScreenState extends State<NewLotScreen> {
  final _title = TextEditingController();
  final _owner = TextEditingController();
  final _story = TextEditingController();
  final _start = TextEditingController();
  final _step = TextEditingController(text: '500');
  int _days = 7;
  String? _target;

  @override
  void dispose() {
    for (final c in [_title, _owner, _story, _start, _step]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid =>
      _title.text.trim().isNotEmpty &&
      _owner.text.trim().isNotEmpty &&
      (int.tryParse(_start.text) ?? 0) > 0 &&
      (int.tryParse(_step.text) ?? 0) > 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
    final funds = Store.fundraisers.value.where((f) => !f.isClosed).toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.newLot)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const LotPhoto(height: 120),
          const SizedBox(height: 14),
          TextField(
            key: const Key('lotTitle'),
            controller: _title,
            onChanged: (_) => setState(() {}),
            decoration: deco(l.lotTitle),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('lotOwner'),
            controller: _owner,
            onChanged: (_) => setState(() {}),
            decoration: deco(l.lotOwner),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _story,
            minLines: 3,
            maxLines: 6,
            decoration: deco(l.lotStory),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('lotStart'),
                  controller: _start,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: deco(l.lotStart),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _step,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: deco(l.lotStep),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _days,
            decoration: deco(l.lotDays),
            items: [
              for (final d in [1, 3, 7, 14])
                DropdownMenuItem(value: d, child: Text(l.daysN(d))),
            ],
            onChanged: (v) => setState(() => _days = v ?? 7),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            initialValue: _target,
            isExpanded: true,
            decoration: deco(l.moneyGoesTo),
            items: [
              DropdownMenuItem(value: null, child: Text(l.toFundGeneral)),
              for (final f in funds)
                DropdownMenuItem(value: f.id, child: Text(f.name)),
            ],
            onChanged: (v) => setState(() => _target = v),
          ),
          const SizedBox(height: 18),
          FilledButton(
            key: const Key('publishLot'),
            onPressed: !_valid
                ? null
                : () async {
                    final ok = await Repo.guard(() => Repo.addAuction(
                      AuctionLot(
                        id: 'lot${DateTime.now().microsecondsSinceEpoch}',
                        title: _title.text.trim(),
                        owner: _owner.text.trim(),
                        story: _story.text.trim(),
                        startPrice: int.parse(_start.text),
                        step: int.parse(_step.text),
                        endsAt: DateTime.now().add(Duration(days: _days)),
                        fundraiserId: _target,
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
