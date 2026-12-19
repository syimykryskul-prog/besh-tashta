import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme.dart';

// Дизайн «Версия 2»: градиентные шапки с орнаментом, белые карточки,
// плавающее меню, медали статусов.

const heroGradient = LinearGradient(
  begin: Alignment(-0.6, -1),
  end: Alignment(0.6, 1),
  colors: [Color(0xFF004965), Color(0xFF0A6C8F), Color(0xFF5FA8BF)],
  stops: [0, 0.45, 1],
);

const adminGradient = LinearGradient(
  begin: Alignment(-0.6, -1),
  end: Alignment(0.6, 1),
  colors: [Color(0xFF011820), Color(0xFF03344A)],
);

const softShadow = [
  BoxShadow(color: Color(0x1A003A4E), blurRadius: 30, offset: Offset(0, 10)),
];

/// Заголовки: Unbounded. В нём нет «ң ө ү», поэтому на кыргызском — Manrope.
TextStyle headingStyle(
  BuildContext context,
  double size, {
  Color? color,
  FontWeight weight = FontWeight.w600,
}) {
  final ky = Localizations.localeOf(context).languageCode == 'ky';
  return TextStyle(
    fontFamily: ky ? 'Manrope' : 'Unbounded',
    fontFamilyFallback: const ['Manrope', 'KyrgyzExtra'],
    fontSize: ky ? size + 1 : size,
    fontWeight: ky ? FontWeight.w800 : weight,
    letterSpacing: ky ? -0.2 : -0.3,
    color: color,
  );
}

/// Цифры (суммы, счётчики) всегда Unbounded.
TextStyle numberStyle(double size, {Color? color}) => TextStyle(
  fontFamily: 'Unbounded',
  fontFamilyFallback: const ['Manrope'],
  fontSize: size,
  fontWeight: FontWeight.w700,
  letterSpacing: -0.6,
  color: color,
);

/// Фоновый узор «созвездие»: точки-люди, соединённые линиями,
/// — образ взаимопомощи. (Раньше здесь был орнамент «кочкор мүйүз».)
/// Имя класса оставлено, чтобы не менять все экраны.
class OrnamentPattern extends CustomPainter {
  const OrnamentPattern({
    this.color = Colors.white,
    this.opacity = 0.13,
    this.tile = 60,
  });
  final Color color;
  final double opacity;
  final double tile;

  /// Точка в ячейке (i, j): стабильное «случайное» смещение.
  static Offset _pt(int i, int j, double t) {
    double h(int a, int b, int k) {
      var x = (a * 73856093) ^ (b * 19349663) ^ (k * 83492791);
      x = (x ^ (x >> 13)) * 1274126177;
      return ((x ^ (x >> 16)) & 0xffff) / 0xffff;
    }

    return Offset(
      (i + 0.15 + h(i, j, 1) * 0.7) * t,
      (j + 0.15 + h(i, j, 2) * 0.7) * t,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color.withValues(alpha: opacity * 0.9)
      ..strokeWidth = 1;
    final dot = Paint()
      ..color = color.withValues(alpha: (opacity * 2.4).clamp(0, 1));
    final cols = (size.width / tile).ceil() + 1,
        rows = (size.height / tile).ceil() + 1;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var j = -1; j < rows; j++) {
      for (var i = -1; i < cols; i++) {
        final p = _pt(i, j, tile);
        // соединяем с соседями справа и снизу, если они достаточно близко
        for (final (di, dj) in const [(1, 0), (0, 1), (1, 1)]) {
          final q = _pt(i + di, j + dj, tile);
          if ((q - p).distance < tile * 1.25) canvas.drawLine(p, q, line);
        }
        final big = ((i * 7 + j * 13) % 9) == 0;
        canvas.drawCircle(p, big ? 2.6 : 1.5, dot);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant OrnamentPattern old) =>
      old.color != color || old.opacity != opacity || old.tile != tile;
}

/// Градиентная шапка раздела с орнаментом и скруглённым низом.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    this.title,
    this.subtitle,
    this.child,
    this.trailing,
    this.dark = false,
    this.leading,
  });
  final String? title;
  final String? subtitle;
  final Widget? child;
  final Widget? trailing;
  final Widget? leading;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      decoration: BoxDecoration(
        gradient: dark ? adminGradient : heroGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: const OrnamentPattern(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, top + 22, 20, 26),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white),
            child: IconTheme.merge(
              data: const IconThemeData(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title != null)
                    Row(
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title!,
                                style: headingStyle(
                                  context,
                                  22,
                                  color: Colors.white,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              if (subtitle != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    subtitle!,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xE6FFFFFF),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        ?trailing,
                      ],
                    ),
                  if (child != null) ...[
                    if (title != null) const SizedBox(height: 16),
                    child!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Круглая «стеклянная» кнопка для шапки.
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.badge,
    this.onPhoto = false,
  });

  /// На светлом фото: тёмная подложка, чтобы кнопку было видно.
  final bool onPhoto;
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final int? badge;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip ?? '',
    child: Material(
      color: onPhoto ? const Color(0x59000000) : const Color(0x2EFFFFFF),
      shape: const CircleBorder(side: BorderSide(color: Color(0x4DFFFFFF))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Badge(
            isLabelVisible: (badge ?? 0) > 0,
            label: Text('${badge ?? 0}'),
            backgroundColor: V2.amber,
            textColor: V2.amberInk,
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    ),
  );
}

/// «Стеклянная» плитка в шапке (счётчики).
class GlassTile extends StatelessWidget {
  const GlassTile({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0x24FFFFFF),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0x40FFFFFF)),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: child,
      ),
    ),
  );
}

/// Тело раздела: шапка + контент с отступами + место под плавающее меню.
class V2Body extends StatelessWidget {
  const V2Body({
    super.key,
    required this.header,
    required this.children,
    this.bottomSpace = 110,
  });
  final Widget header;
  final List<Widget> children;
  final double bottomSpace;

  @override
  Widget build(BuildContext context) => ListView(
    // Явный отступ: шапка сама учитывает верхнюю системную полосу.
    padding: EdgeInsets.only(bottom: bottomSpace),
    children: [
      header,
      const SizedBox(height: 16),
      for (final c in children)
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: c),
    ],
  );
}

class V2 {
  static const deep = Color(0xFF004965);
  static const amber = Color(0xFFE0F678);
  static const amberInk = Color(0xFF00283A);

  /// Лайм для иконок и цифр на светлом фоне (чистый лайм там не читается).
  static Color get limeInk =>
      AppColors.dark ? const Color(0xFFE0F678) : const Color(0xFF6B8A10);
  static Color get bg => AppColors.background;
  static Color get ink => AppColors.ink;
  static Color get muted => AppColors.muted;
  static Color get line => AppColors.line;
  static const green = Color(0xFF1E8A4C);
  static const avatarColors = [
    Color(0xFF004965),
    Color(0xFF7A9A1E),
    Color(0xFF1E8A4C),
    Color(0xFF5B45D6),
    Color(0xFFC2410C),
  ];

  /// Градиент и иконка «фото» по категории сбора.
  static (List<Color>, IconData) categoryLook(Category c) => switch (c) {
    Category.treatment => (
      [const Color(0xFFDDEDF2), const Color(0xFF9CC7D4)],
      Icons.favorite_border,
    ),
    Category.housing => (
      [const Color(0xFFFFE3C4), const Color(0xFFF7B567)],
      Icons.home_outlined,
    ),
    Category.food => (
      [const Color(0xFFD7F1E0), const Color(0xFF86CFA0)],
      Icons.shopping_basket_outlined,
    ),
    Category.study => (
      [const Color(0xFFF1FBD0), const Color(0xFFC9E35A)],
      Icons.menu_book_outlined,
    ),
  };

  /// Медаль статуса: цвета фона, текста и градиент точки.
  static (Color, Color, List<Color>) medal(Status s) => switch (s) {
    Status.krasavchik => (
      const Color(0xFFDDEDF2),
      const Color(0xFF004965),
      [const Color(0xFF9CC7D4), const Color(0xFF0A6C8F)],
    ),
    Status.seitek => (
      const Color(0xFFDFF3E6),
      const Color(0xFF17663A),
      [const Color(0xFF7FD6A0), const Color(0xFF1E8A4C)],
    ),
    Status.semetei => (
      const Color(0xFFECE8FF),
      const Color(0xFF4B3BA8),
      [const Color(0xFFB3A6FF), const Color(0xFF5B45D6)],
    ),
    Status.manas => (
      const Color(0xFFFFF1D6),
      const Color(0xFF7A4B00),
      [const Color(0xFFFFD873), const Color(0xFFE8961C)],
    ),
  };
}

/// Белая карточка с мягкой тенью.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.gradient,
    this.radius = 24,
  });
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: gradient == null ? (color ?? AppColors.surface) : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: softShadow,
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

/// «Фото» сбора: цветной градиент по категории, орнамент и иконка.
/// В настоящем приложении здесь будет фотография.
class FundPhoto extends StatelessWidget {
  const FundPhoto(
    this.category, {
    super.key,
    this.height = 150,
    this.radius = 18,
    this.iconSize = 54,
    this.url,
  });
  final Category category;

  /// Обложка с сервера; без неё (или если не загрузилась) — рисунок
  /// по категории.
  final String? url;
  final double height;
  final double radius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final (colors, icon) = V2.categoryLook(category);
    final u = url;
    if (u != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.network(
          u,
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => FundPhoto(
            category,
            height: height,
            radius: radius,
            iconSize: iconSize,
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: CustomPaint(
          painter: const OrnamentPattern(opacity: 0.35, tile: 44),
          child: Center(
            child: Container(
              width: iconSize * 1.55,
              height: iconSize * 1.55,
              decoration: const BoxDecoration(
                color: Color(0x8CFFFFFF),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: iconSize, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// Чип-«таблетка» (Срочно, категория, Проверено).
class TagChip extends StatelessWidget {
  const TagChip(
    this.text, {
    super.key,
    this.bg = const Color(0xEBFFFFFF),
    this.fg = const Color(0xFF0F1E33),
    this.icon,
  });
  final String text;
  final Color bg;
  final Color fg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            text,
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

/// Градиентная полоса прогресса.
class GradientProgress extends StatelessWidget {
  const GradientProgress(this.value, {super.key, this.height = 10});
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: V2.line,
      borderRadius: BorderRadius.circular(height / 2),
    ),
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      widthFactor: value.clamp(0.0, 1.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          gradient: const LinearGradient(
            colors: [Color(0xFF5FA8BF), Color(0xFF004965)],
          ),
        ),
      ),
    ),
  );
}

/// Кружок с буквой (аватар без фото).
class LetterAvatar extends StatelessWidget {
  const LetterAvatar(
    this.name, {
    super.key,
    this.size = 24,
    this.index,
    this.border = true,
  });
  final String name;
  final double size;
  final int? index;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final i = index ?? name.hashCode.abs();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: V2.avatarColors[i % V2.avatarColors.length],
        shape: BoxShape.circle,
        border: border ? Border.all(color: Colors.white, width: 2) : null,
      ),
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Стопка аватаров «+48 помогли».
class AvatarStack extends StatelessWidget {
  const AvatarStack({super.key, required this.label, this.seed = 0});
  final String label;
  final int seed;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 24 + 16 * 2,
        height: 24,
        child: Stack(
          children: [
            for (var i = 0; i < 3; i++)
              Positioned(
                left: i * 16.0,
                child: LetterAvatar('АНГ'[i], index: seed + i),
              ),
          ],
        ),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: V2.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

/// Градиентная кнопка (главное действие).
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: heroGradient,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(
          color: Color(0x401F6FB2),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onPressed,
        child: SizedBox(
          height: 54,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Плавающее нижнее меню: активный пункт — градиентная капсула с подписью.
class FloatingNav extends StatelessWidget {
  const FloatingNav({
    super.key,
    required this.index,
    required this.onSelect,
    required this.items,
  });
  final int index;
  final ValueChanged<int> onSelect;
  final List<(IconData, IconData, String)> items;

  @override
  Widget build(BuildContext context) => Container(
    height: 62,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: AppColors.surface.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(31),
      boxShadow: const [
        BoxShadow(
          color: Color(0x380E3A6E),
          blurRadius: 34,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: Row(
      children: [
        for (var i = 0; i < items.length; i++)
          i == index
              ? Expanded(
                  flex: 3,
                  child: Semantics(
                    selected: true,
                    child: Container(
                      key: Key('nav_$i'),
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        gradient: heroGradient,
                        borderRadius: BorderRadius.circular(23),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(items[i].$2, color: Colors.white, size: 20),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              items[i].$3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : Expanded(
                  child: Tooltip(
                    message: items[i].$3,
                    child: InkResponse(
                      key: Key('nav_$i'),
                      onTap: () => onSelect(i),
                      radius: 24,
                      child: SizedBox(
                        height: 46,
                        child: Icon(items[i].$1, color: V2.muted, size: 23),
                      ),
                    ),
                  ),
                ),
      ],
    ),
  );
}

/// Пьедестал топ-3.
class Podium extends StatelessWidget {
  const Podium({
    super.key,
    required this.entries,
    required this.value,
    required this.status,
    this.onDark = false,
  });
  final List<RatingEntry> entries;
  final String Function(RatingEntry) value;
  final Widget Function(RatingEntry) status;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    if (entries.length < 3) return const SizedBox.shrink();
    const medals = [
      [Color(0xFFFFD873), Color(0xFFE8961C)],
      [Color(0xFFE9EEF5), Color(0xFFA9B6C6)],
      [Color(0xFFF5C9A3), Color(0xFFC2733A)],
    ];
    Widget place(int rank, double avatar, double block) {
      final e = entries[rank];
      return Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                LetterAvatar(e.name, size: avatar, index: rank + 1),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: medals[rank]),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      '${rank + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: V2.amberInk,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              e.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: onDark ? Colors.white : V2.ink,
              ),
            ),
            Text(
              value(e),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: onDark ? const Color(0xE6FFFFFF) : AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: block,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.only(top: 8),
              alignment: Alignment.topCenter,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                  bottom: Radius.circular(6),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: onDark
                      ? const [Color(0x40FFFFFF), Color(0x14FFFFFF)]
                      : AppColors.dark
                      ? [AppColors.tint, AppColors.surface]
                      : rank == 0
                      ? const [Color(0xFFCFE6F8), Color(0xFFEEF6FD)]
                      : const [Color(0xFFE3F0FB), Color(0xFFF7FBFF)],
                ),
              ),
              child: block >= 40 ? FittedBox(child: status(e)) : null,
            ),
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [place(1, 44, 46), place(0, 52, 72), place(2, 44, 30)],
    );
  }
}
