import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';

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
    final (bg, fg) = switch (status) {
      Status.krasavchik => (AppColors.tint, AppColors.primary),
      Status.seitek => (AppColors.successBg, AppColors.success),
      Status.semetei => (const Color(0xFFEFEDFF), const Color(0xFF4B3BA8)),
      Status.manas => (AppColors.urgentBg, AppColors.urgent),
    };
    return Pill(
      statusLabel(AppLocalizations.of(context)!, status, gender),
      bg: bg,
      fg: fg,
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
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
      padding: const EdgeInsets.fromLTRB(20, 24, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          if (onAll != null)
            TextButton(
              onPressed: onAll,
              child: Text(
                AppLocalizations.of(context)!.all,
                style: const TextStyle(fontWeight: FontWeight.w700),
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
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.image_outlined, color: AppColors.logoBlue),
          Text(
            AppLocalizations.of(context)!.photoPlaceholder,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ),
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
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: f.progress,
            minHeight: large ? 10 : 6,
            backgroundColor: AppColors.line,
            color: AppColors.primary,
          ),
        ),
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
          style: const TextStyle(color: AppColors.ink),
        ),
        Text(
          l.ofGoal(l.som(fmt(f.goal))),
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
      ],
    );
  }
}

/// Карточка сбора для списков.
class FundCard extends StatelessWidget {
  const FundCard(
    this.f, {
    super.key,
    required this.onTap,
    this.showCity = false,
  });
  final Fundraiser f;
  final VoidCallback onTap;
  final bool showCity;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PhotoPlaceholder(height: 96),
              const SizedBox(height: 10),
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
                    Pill(
                      l.urgent,
                      bg: AppColors.urgentBg,
                      fg: AppColors.urgent,
                    ),
                  Pill(
                    categoryLabel(l, f.category),
                    bg: AppColors.tint,
                    fg: AppColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                f.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              if (showCity)
                Text(
                  f.city,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              const SizedBox(height: 8),
              FundProgress(f),
            ],
          ),
        ),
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
        Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Logo(size: large ? 28 : 18),
        ),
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
