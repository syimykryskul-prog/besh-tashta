import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../data/session.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../screens/auth_screen.dart';
import '../theme.dart';
import 'common.dart';
import 'v2.dart';

/// «Сейчас помогают: N человек» с зелёной точкой «онлайн».
class HelpingNowBadge extends StatelessWidget {
  const HelpingNowBadge(this.f, {super.key});
  final Fundraiser f;

  @override
  Widget build(BuildContext context) {
    final n = helpingNow(f, DateTime.now());
    if (n == 0) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    return Row(
      key: const Key('helpingNow'),
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: AppColors.success,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.success.withValues(alpha: 0.5),
                blurRadius: 6,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            l.helpingNow(n),
            style: TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

/// Смета сбора: на что пойдут деньги.
class BudgetCard extends StatelessWidget {
  const BudgetCard(this.f, {super.key});
  final Fundraiser f;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final total = f.budget.fold<int>(0, (s, b) => s + b.amount);
    return SoftCard(
      key: const Key('budget'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long_outlined, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.budgetTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final b in f.budget)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 8),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(child: Text(b.title)),
                  const SizedBox(width: 8),
                  Text(
                    l.som(fmt(b.amount)),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          Divider(color: AppColors.line),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.budgetTotal,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                l.som(fmt(total)),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Комментарии к сбору: читать могут все, писать — вошедшие пользователи.
class FundComments extends StatefulWidget {
  const FundComments(this.f, {super.key});
  final Fundraiser f;

  @override
  State<FundComments> createState() => _FundCommentsState();
}

class _FundCommentsState extends State<FundComments> {
  final _ctrl = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Repo.loadComments(widget.f.id);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send(AppLocalizations l) async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final me = Session.user.value;
    final messenger = ScaffoldMessenger.of(context);
    if (me == null) {
      messenger.showSnackBar(SnackBar(content: Text(l.signInToComment)));
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const PhoneScreen()));
      return;
    }
    if (Store.isBlocked(me.phone)) {
      messenger.showSnackBar(SnackBar(content: Text(l.youAreBlocked)));
      return;
    }
    setState(() => _busy = true);
    final ok = await Repo.guard(
      () => Repo.addComment(widget.f.id, me.name, text).then((_) => true),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    _ctrl.clear();
    FocusScope.of(context).unfocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final role = Session.adminRole;
    final canModerate = role != null && role != AdminRole.viewer;
    return ValueListenableBuilder(
      valueListenable: Store.comments,
      builder: (context, all, _) {
        final list = all[widget.f.id] ?? const <FundComment>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l.commentsTitle} · ${list.length}',
              style: headingStyle(context, 17),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('commentField'),
              controller: _ctrl,
              minLines: 1,
              maxLines: 4,
              maxLength: 500,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l.commentHint,
                counterText: '',
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.line),
                ),
                suffixIcon: IconButton(
                  key: const Key('sendComment'),
                  tooltip: l.sendComment,
                  color: AppColors.primary,
                  onPressed: _ctrl.text.trim().isEmpty || _busy
                      ? null
                      : () => _send(l),
                  icon: const Icon(Icons.send),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l.noComments,
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            for (final c in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SoftCard(
                  padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LetterAvatar(c.author, size: 34, border: false),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.author,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(c.text),
                            const SizedBox(height: 4),
                            Text(
                              '${c.time.day.toString().padLeft(2, '0')}.'
                              '${c.time.month.toString().padLeft(2, '0')} '
                              '${c.time.hour.toString().padLeft(2, '0')}:'
                              '${c.time.minute.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (canModerate || c.mine)
                        IconButton(
                          tooltip: l.deleteComment,
                          color: AppColors.muted,
                          onPressed: () => Repo.guard(
                            () => Repo.deleteComment(widget.f.id, c),
                          ),
                          icon: const Icon(Icons.delete_outline, size: 20),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Конфетти после оплаты.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..forward();
  final _pieces = List.generate(70, (i) {
    final r = math.Random(i * 7 + 3);
    return (
      r.nextDouble(), // x
      r.nextDouble() * 0.5, // задержка
      0.6 + r.nextDouble() * 0.8, // скорость
      r.nextDouble() * math.pi * 2, // поворот
      i % 5,
    );
  });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) => CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(_c.value, _pieces),
      ),
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.pieces);
  final double t;
  final List<(double, double, double, double, int)> pieces;
  static const _colors = [
    Color(0xFF004965),
    Color(0xFFB7D23F),
    Color(0xFF1E8A4C),
    Color(0xFFE85D75),
    Color(0xFF5B45D6),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, delay, speed, rot, c) in pieces) {
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0 || p >= 1) continue;
      final dx = x * size.width + math.sin(p * 9 + rot) * 14;
      final dy = -20 + p * speed * (size.height + 40);
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(rot + p * 8);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-4, -2.5, 8, 5),
          const Radius.circular(1.5),
        ),
        Paint()..color = _colors[c].withValues(alpha: 1 - p * 0.6),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
