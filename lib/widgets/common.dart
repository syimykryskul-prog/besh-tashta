import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'v2.dart';

/// 186000 → «186 000».
String fmt(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
    b.write(s[i]);
  }
  return b.toString();
}

String statusLabel(AppLocalizations l, Status s, [Gender g = Gender.male]) =>
    switch (s) {
      Status.krasavchik =>
        g == Gender.female ? l.statusKrasavitsa : l.statusKrasavchik,
      Status.seitek => l.statusSeitek,
      Status.semetei => l.statusSemetei,
      Status.manas => l.statusManas,
    };

String categoryLabel(AppLocalizations l, Category c) => switch (c) {
  Category.treatment => l.catTreatment,
  Category.housing => l.catHousing,
  Category.food => l.catFood,
  Category.study => l.catStudy,
};

/// Значок статуса (цвета как в макете рейтинга).
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.gender = Gender.male});
  final Status status;
  final Gender gender;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, dot) = V2.medal(status);
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 3, 9, 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: dot,
              ),
              border: Border.all(color: const Color(0x99FFFFFF), width: 2),
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              statusLabel(AppLocalizations.of(context)!, status, gender),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, required this.bg, required this.fg});
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.onAll});
  final String title;
  final VoidCallback? onAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 0, 8),
      child: Row(
        children: [
          Expanded(child: Text(title, style: headingStyle(context, 17))),
          if (onAll != null)
            TextButton(
              onPressed: onAll,
              child: Text(
                AppLocalizations.of(context)!.all,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
    );
  }
}

/// Серая заглушка вместо фото (настоящие фото придут из базы).
class PhotoPlaceholder extends StatelessWidget {
  const PhotoPlaceholder({super.key, this.height = 120, this.radius = 14});
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return FundPhoto(
      Category.treatment,
      height: height,
      radius: radius,
      iconSize: height / 4,
    );
  }
}

/// Полоса прогресса сбора + «собрано из …».
class FundProgress extends StatelessWidget {
  const FundProgress(this.f, {super.key, this.large = false});
  final Fundraiser f;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GradientProgress(f.progress, height: large ? 12 : 10),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: l.som(fmt(f.collected)),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: large ? 22 : 14,
                ),
              ),
              TextSpan(text: ' ${l.collected}'),
            ],
          ),
          style: TextStyle(color: AppColors.ink),
        ),
        Text(
          l.ofGoal(l.som(fmt(f.goal))),
          style: TextStyle(color: AppColors.muted, fontSize: 13),
        ),
      ],
    );
  }
}

/// Карточка сбора для списков (дизайн v2).
class FundCard extends StatelessWidget {
  const FundCard(
    this.f, {
    super.key,
    required this.onTap,
    this.showCity = false,
    this.onHelp,
    this.onShare,
  });
  final Fundraiser f;
  final VoidCallback onTap;
  final bool showCity;

  /// Кнопки «Помочь» и «Поделиться» на карточке.
  final VoidCallback? onHelp;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final pct = (f.progress * 100).round();
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              FundPhoto(f.category),
              Positioned(
                left: 10,
                top: 10,
                right: 10,
                child: Wrap(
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
                    TagChip(categoryLabel(l, f.category)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  f.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: V2.muted),
                    const SizedBox(width: 3),
                    Text(
                      f.city,
                      style: TextStyle(color: V2.muted, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GradientProgress(f.progress),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: l.som(fmt(f.collected)),
                              style: TextStyle(
                                color: V2.ink,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            TextSpan(text: ' / ${fmt(f.goal)}'),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: V2.muted, fontSize: 12),
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                AvatarStack(
                  label: '+${f.donors} ${l.helpedShort}',
                  seed: f.id.length,
                ),
                if (!f.isClosed && onHelp != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: Key('help_${f.id}'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          onPressed: onHelp,
                          icon: const Icon(Icons.favorite, size: 18),
                          label: Text(l.helpBtn),
                        ),
                      ),
                      if (onShare != null) ...[
                        const SizedBox(width: 8),
                        IconButton.outlined(
                          key: Key('share_${f.id}'),
                          tooltip: l.share,
                          style: IconButton.styleFrom(
                            minimumSize: const Size(42, 42),
                            side: BorderSide(color: AppColors.line, width: 1.5),
                          ),
                          color: AppColors.primary,
                          onPressed: onShare,
                          icon: const Icon(Icons.share_outlined, size: 20),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Логотип фонда.
class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 36});
  final double size;

  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/images/logo.png', height: size, width: size * 1.2);
}

/// Значок баллов «Беш Ташта» — круглая лепёшка (нан).
class NanIcon extends StatelessWidget {
  const NanIcon({super.key, this.size = 24});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _NanPainter());
}

class _NanPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    // Румяный край.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFE9A94F), Color(0xFFB8692A)],
          stops: [0.55, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    // Середина светлее.
    canvas.drawCircle(c, r * 0.6, Paint()..color = const Color(0xFFF3CF8E));
    // Узор-штамп (точки по кругу и в центре).
    final dot = Paint()..color = const Color(0xFFB8692A);
    final d = r * 0.075;
    canvas.drawCircle(c, d, dot);
    for (var ring = 1; ring <= 2; ring++) {
      final rr = r * 0.22 * ring;
      final n = ring * 6;
      for (var i = 0; i < n; i++) {
        final a = 2 * math.pi * i / n;
        canvas.drawCircle(
          c + Offset(math.cos(a) * rr, math.sin(a) * rr),
          d,
          dot,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Фото пользователя или инициалы.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.photo,
    this.radius = 28,
  });
  final String name;
  final Uint8List? photo;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.tint,
      foregroundColor: AppColors.primary,
      backgroundImage: photo == null ? null : MemoryImage(photo!),
      child: photo == null
          ? Text(
              initials,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: radius * 0.6,
              ),
            )
          : null,
    );
  }
}

/// Значок «Беш Ташта» с количеством.
class BeshTashtaBadge extends StatelessWidget {
  const BeshTashtaBadge(this.count, {super.key, this.large = false});
  final int count;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        NanIcon(size: large ? 32 : 20),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            l.beshTashtaBalance(count),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: large ? 22 : 14,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Фон разделов: мягкий градиент и кыргызский орнамент «кочкор мүйүз».
class OrnamentBackground extends StatelessWidget {
  const OrnamentBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.dark ? AppColors.tint : const Color(0xFFDDEDF2),
                AppColors.background,
              ],
              stops: const [0, 0.45],
            ),
          ),
        ),
      ),
      Positioned.fill(
        child: IgnorePointer(child: CustomPaint(painter: _OrnamentPainter())),
      ),
      child,
    ],
  );
}

class _OrnamentPainter extends CustomPainter {
  /// Один мотив «рога барана»: две спирали, зеркальные друг другу.
  void _horns(Canvas canvas, Offset c, double s, Paint p) {
    Path spiral(double dir) {
      final path = Path()..moveTo(c.dx, c.dy + s * 0.9);
      path.quadraticBezierTo(c.dx, c.dy, c.dx + dir * s * 0.55, c.dy - s * 0.5);
      path.quadraticBezierTo(
        c.dx + dir * s * 1.05,
        c.dy - s * 0.85,
        c.dx + dir * s * 1.2,
        c.dy - s * 0.25,
      );
      path.quadraticBezierTo(
        c.dx + dir * s * 1.3,
        c.dy + s * 0.25,
        c.dx + dir * s * 0.9,
        c.dy + s * 0.2,
      );
      path.quadraticBezierTo(
        c.dx + dir * s * 0.65,
        c.dy + s * 0.1,
        c.dx + dir * s * 0.8,
        c.dy - s * 0.15,
      );
      return path;
    }

    canvas.drawPath(spiral(1), p);
    canvas.drawPath(spiral(-1), p);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    // Полоса мотивов сверху.
    const s = 22.0;
    const step = s * 3.2;
    for (var x = step / 2; x < size.width + step; x += step) {
      _horns(canvas, Offset(x, 34), s, p);
    }
    // Тонкая линия-кайма под полосой.
    canvas.drawLine(
      const Offset(0, 70),
      Offset(size.width, 70),
      p..strokeWidth = 1.5,
    );
    // Крупный мотив внизу справа.
    _horns(
      canvas,
      Offset(size.width * 0.82, size.height * 0.82),
      70,
      p
        ..strokeWidth = 6
        ..color = AppColors.primary.withValues(alpha: 0.04),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
