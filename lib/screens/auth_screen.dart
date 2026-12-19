import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../data/ai_names.dart';
import '../data/models.dart';
import '../data/repo.dart';
import '../data/session.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/v2.dart';
import 'application_screen.dart';

/// Приветствие: войти по телефону или смотреть без входа.
/// Тот же образ, что на сайте: ночь над горами, светящийся түндүк,
/// палитра Deep Teal / Mist Blue / Acid Lime.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final parts = l.welcomeTitle.split('—');
    final dark = Theme.of(context).copyWith(
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 52),
          side: const BorderSide(color: Color(0x59FFFFFF), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontFamilyFallback: ['KyrgyzExtra'],
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: const Color(0x14FFFFFF),
          foregroundColor: Colors.white,
          selectedBackgroundColor: Colors.white,
          selectedForegroundColor: AppColors.onLime,
          side: const BorderSide(color: Color(0x33FFFFFF)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.mist),
      ),
    );
    return Scaffold(
      backgroundColor: const Color(0xFF021A24),
      body: Stack(
        children: [
          const Positioned.fill(child: _NightSky()),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: const OrnamentPattern(opacity: 0.05, tile: 64),
              ),
            ),
          ),
          SafeArea(
            child: Theme(
              data: dark,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Expanded(flex: 6, child: _TundukGlow()),
                    Text(
                      parts.first.trim() + (parts.length > 1 ? ' —' : ''),
                      textAlign: TextAlign.center,
                      style: headingStyle(context, 30, color: Colors.white),
                    ),
                    if (parts.length > 1)
                      ShaderMask(
                        shaderCallback: (r) => const LinearGradient(
                          colors: [AppColors.lime, AppColors.mist],
                        ).createShader(r),
                        child: Text(
                          parts.sublist(1).join('—').trim(),
                          textAlign: TextAlign.center,
                          style: headingStyle(context, 30, color: Colors.white),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      l.welcomeText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xD9DCEBEF),
                        height: 1.45,
                      ),
                    ),
                    const Spacer(flex: 2),
                    const LanguageSwitch(),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const PhoneScreen()),
                      ),
                      icon: const Icon(Icons.phone_iphone),
                      label: Text(l.signInPhone),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => Session.started.value = true,
                      child: Text(l.browseAsGuest),
                    ),
                    // Демо-вход владельцем — только без сервера.
                    if (!Repo.remote)
                      TextButton(
                        onPressed: Session.demoOwner,
                        child: Text(l.demoOwner),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ночное небо: градиент, звёзды и горы.
class _NightSky extends StatelessWidget {
  const _NightSky();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF00121B),
          Color(0xFF003247),
          Color(0xFF0A5A72),
          Color(0xFF021A24),
        ],
        stops: [0, 0.32, 0.5, 0.72],
      ),
    ),
    child: CustomPaint(painter: _SkyPainter()),
  );
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    var seed = 7;
    double rnd() => (seed = (seed * 16807) % 2147483647) / 2147483647;
    final star = Paint()..color = const Color(0xFFDCEBEF);
    for (var i = 0; i < 70; i++) {
      star.color = AppColors.mist.withValues(alpha: 0.2 + rnd() * 0.6);
      canvas.drawCircle(
        Offset(rnd() * size.width, rnd() * size.height * 0.38),
        0.4 + rnd() * 1.1,
        star,
      );
    }
    final horizon = size.height * 0.5;
    Path ridge(double base, double amp, List<(double, double, double)> peaks) {
      final p = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width + 8; x += 8) {
        var y = base;
        for (final (c, w, h) in peaks) {
          final d = (x / size.width - c).abs() / w;
          if (d < 1) y -= h * (1 - d);
        }
        y -= rnd() * amp;
        p.lineTo(x, y);
      }
      return p
        ..lineTo(size.width, size.height)
        ..close();
    }

    canvas.drawPath(
      ridge(horizon, 4, [(0.15, 0.35, 70), (0.8, 0.4, 90), (0.5, 0.2, 30)]),
      Paint()..color = const Color(0xFF2F6F82).withValues(alpha: 0.7),
    );
    canvas.drawPath(
      ridge(horizon + 14, 3, [(0.0, 0.3, 40), (1.0, 0.35, 50)]),
      Paint()..color = const Color(0xFF0B3A4A),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Светящийся түндүк с логотипом внутри; медленно «дышит».
class _TundukGlow extends StatefulWidget {
  const _TundukGlow();

  @override
  State<_TundukGlow> createState() => _TundukGlowState();
}

class _TundukGlowState extends State<_TundukGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat(count: 5); // конечное число: тесты с pumpAndSettle не зависают

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return LayoutBuilder(
      builder: (context, box) {
        final s = (box.biggest.shortestSide * 0.86).clamp(120.0, 300.0);
        return Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = reduce ? 0.0 : _c.value * 2 * math.pi;
              return SizedBox(
                width: s,
                height: s,
                child: CustomPaint(
                  painter: _TundukPainter(t),
                  child: Center(
                    child: Transform.scale(
                      scale: 1 + math.sin(t) * 0.03,
                      child: Image.asset(
                        'assets/images/logo_white.png',
                        width: s * 0.34,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _TundukPainter extends CustomPainter {
  _TundukPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 * 0.82;
    // свечение
    canvas.drawCircle(
      c,
      size.width * 0.62,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.lime.withValues(alpha: 0.55 + math.sin(t) * 0.08),
            AppColors.lime.withValues(alpha: 0.12),
            AppColors.lime.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.62)),
    );
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(math.sin(t * 0.5) * 0.05);
    // перекладины (купол): по три в каждую сторону
    final bar = Paint()
      ..color = const Color(0xFF0A3747)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.07
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    for (final o in [-0.42, 0.0, 0.42]) {
      final y = o * r;
      canvas.drawPath(
        Path()
          ..moveTo(-r, y)
          ..quadraticBezierTo(0, y - r * 0.22, r, y),
        bar,
      );
      canvas.drawPath(
        Path()
          ..moveTo(y, -r)
          ..quadraticBezierTo(y + r * 0.22 * (o == 0 ? 0 : o.sign), 0, y, r),
        bar,
      );
    }
    canvas.restore();
    // обод
    canvas.drawCircle(
      Offset.zero,
      r + r * 0.06,
      Paint()
        ..color = const Color(0xFF0A3747)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.13,
    );
    canvas.drawCircle(
      Offset.zero,
      r - r * 0.005,
      Paint()
        ..color = AppColors.lime
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      Offset.zero,
      r * 1.22,
      Paint()
        ..color = AppColors.mist.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final tie = Paint()..color = const Color(0xFF0E4456);
    for (var i = 0; i < 24; i++) {
      final a = i / 24 * 2 * math.pi;
      canvas.drawCircle(
        Offset(math.cos(a), math.sin(a)) * (r * 1.12),
        r * 0.035,
        tie,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TundukPainter old) => old.t != t;
}

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final _ctrl = TextEditingController();
  bool _busy = false;

  Future<void> _send() async {
    final phone = '+996 ${_ctrl.text}';
    setState(() => _busy = true);
    final ok = await Repo.guard(() => Repo.sendCode(phone).then((_) => true));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CodeScreen(phone: phone)),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool get _valid => _ctrl.text.replaceAll(' ', '').length == 9;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            l.phoneTitle,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(l.phoneHint, style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 24),
          TextField(
            key: const Key('phone'),
            controller: _ctrl,
            autofocus: true,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(9),
            ],
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              labelText: l.phoneLabel,
              prefixText: '+996 ',
              hintText: '700 123 456',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _valid && !_busy ? _send : null,
            child: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l.getCode),
          ),
        ],
      ),
    );
  }
}

class CodeScreen extends StatefulWidget {
  const CodeScreen({super.key, required this.phone});
  final String phone;

  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> {
  String _code = '';
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final isNew = await Repo.guard(
      () => Repo.verifyCode(widget.phone, _code),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (isNew == null) return;
    final nav = Navigator.of(context);
    if (isNew) {
      nav.push(
        MaterialPageRoute(
          builder: (_) => ProfileSetupScreen(phone: widget.phone),
        ),
      );
    } else {
      // Уже был в приложении — профиль загружен с сервера.
      nav.popUntil((r) => r.isFirst);
      Session.started.value = true;
    }
  }

  Future<void> _resend() async {
    final ok = await Repo.guard(
      () => Repo.sendCode(widget.phone).then((_) => true),
    );
    if (ok == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.codeSent(widget.phone),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            l.codeTitle,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            l.codeSent(widget.phone),
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          TextField(
            key: const Key('code'),
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(Repo.codeLength),
            ],
            onChanged: (v) => setState(() => _code = v),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: 16,
            ),
            decoration: InputDecoration(
              hintText: '•' * Repo.codeLength,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            Repo.remote ? l.codeSms(Repo.codeLength) : l.codeDemo,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _code.length == Repo.codeLength && !_busy
                ? _confirm
                : null,
            child: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l.confirm),
          ),
          TextButton(onPressed: _resend, child: Text(l.resendCode)),
        ],
      ),
    );
  }
}

/// Имя, город, роли, согласие.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.phone});
  final String phone;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _inn = TextEditingController();
  final _contact = TextEditingController();
  bool _donor = true;
  bool _volunteer = false;
  bool _needy = false;
  bool _showName = true;
  bool _agree = false;
  Gender _gender = Gender.male;
  Uint8List? _photo;
  final _about = TextEditingController();

  /// Имя, которое предложил ИИ (пока пользователь его не изменил).
  String? _aiName;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_aiName == null && _name.text.isEmpty) _newAiName();
  }

  void _newAiName() {
    final lang = Localizations.localeOf(context).languageCode;
    _aiName = AiNames.generate(lang);
    _name.text = _aiName!;
    if (!Repo.remote) return;
    // С сервером имя придумывает ИИ (ai-nickname); пока ждём — шаблон.
    final asked = _aiName;
    Repo.nickname(_gender, lang).then((n) {
      if (!mounted || _name.text != asked) return;
      setState(() {
        _aiName = n;
        _name.text = n;
      });
    });
  }

  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _inn.dispose();
    _contact.dispose();
    _about.dispose();
    super.dispose();
  }

  bool get _isCompany => _gender == Gender.company;

  bool get _valid =>
      _name.text.trim().length >= 2 &&
      (_gender != Gender.company ||
          _inn.text.replaceAll(RegExp(r'\D'), '').length == 14) &&
      _agree &&
      (_donor || _volunteer || _needy);

  Future<void> _finish() async {
    final u = UserProfile(
      id: Session.user.value?.id,
      // Имя от ИИ — это и псевдоним (виден, если имя скрыто).
      nickname: _aiName,
      phone: widget.phone,
      name: _name.text.trim(),
      city: _city.text.trim(),
      gender: _gender,
      about: _about.text.trim(),
      photo: _photo,
      inn: _gender == Gender.company ? _inn.text.trim() : '',
      contactPerson: _gender == Gender.company ? _contact.text.trim() : '',
      isDonor: _donor,
      isVolunteer: _volunteer,
      isNeedy: _needy,
      showName: _showName,
    );
    setState(() => _busy = true);
    final ok = await Repo.guard(
      () => Repo.saveProfile(u, photo: _photo, onboarding: true).then((_) => true),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    if (_photo != null) Session.user.value = Session.user.value?.copyWith(photo: _photo);
    final nav = Navigator.of(context);
    nav.popUntil((r) => r.isFirst);
    Session.started.value = true;
    if (_needy) {
      nav.push(MaterialPageRoute(builder: (_) => const ApplicationScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
    Widget role(bool v, ValueChanged<bool> on, String title, String hint) =>
        CheckboxListTile(
          value: v,
          onChanged: (x) => setState(() => on(x ?? false)),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(hint),
          controlAffinity: ListTileControlAffinity.leading,
        );
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          Text(
            l.profileTitle,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          GenderPicker(
            value: _gender,
            onChanged: (g) => setState(() {
              _gender = g;
              // Для компании — её название, а не псевдоним.
              if (g == Gender.company && _name.text == _aiName) {
                _name.clear();
              } else if (g != Gender.company && _name.text.isEmpty) {
                _newAiName();
              }
            }),
          ),
          if (_isCompany) ...[
            const SizedBox(height: 6),
            Text(
              l.companyHint,
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ],
          const SizedBox(height: 16),
          Center(
            child: PhotoPicker(
              name: _name.text,
              photo: _photo,
              label: _isCompany ? l.companyLogo : null,
              onPicked: (b) => setState(() => _photo = b),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('name'),
            controller: _name,
            onChanged: (_) => setState(() {}),
            decoration: deco(_isCompany ? l.companyName : l.fullName),
          ),
          if (!_isCompany) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.auto_awesome, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.aiNameHint,
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('aiName'),
                onPressed: () => setState(_newAiName),
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(l.aiNameAnother),
              ),
            ),
          ],
          if (_isCompany) ...[
            const SizedBox(height: 12),
            TextField(
              key: const Key('inn'),
              controller: _inn,
              keyboardType: TextInputType.number,
              maxLength: 14,
              onChanged: (_) => setState(() {}),
              decoration: deco(l.inn),
            ),
            const SizedBox(height: 4),
            TextField(controller: _contact, decoration: deco(l.contactPerson)),
          ],
          const SizedBox(height: 12),
          TextField(controller: _city, decoration: deco(l.city)),
          const SizedBox(height: 12),
          TextField(
            controller: _about,
            minLines: 2,
            maxLines: 4,
            decoration: deco(_isCompany ? l.aboutCompany : l.aboutMe)
                .copyWith(hintText: _isCompany ? null : l.aboutHint),
          ),
          const SizedBox(height: 20),
          Text(
            l.whoAreYou,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: [
                role(_donor, (x) => _donor = x, l.roleDonor, l.roleDonorHint),
                role(
                  _volunteer,
                  (x) => _volunteer = x,
                  l.roleVolunteer,
                  l.roleVolunteerHint,
                ),
                role(_needy, (x) => _needy = x, l.roleNeedy, l.roleNeedyHint),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            value: _showName,
            onChanged: (v) => setState(() => _showName = v),
            title: Text(l.showNameInRating),
            contentPadding: EdgeInsets.zero,
          ),
          CheckboxListTile(
            key: const Key('agree'),
            value: _agree,
            onChanged: (v) => setState(() => _agree = v ?? false),
            title: Text(l.agreeRules),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _valid && !_busy ? _finish : null,
            child: Text(_needy ? l.next : l.finish),
          ),
        ],
      ),
    );
  }
}

/// Переключатель языка Кыргызча / Русский.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'ky', label: Text('Кыргызча')),
        ButtonSegment(value: 'ru', label: Text('Русский')),
      ],
      selected: {lang},
      showSelectedIcon: false,
      onSelectionChanged: (s) => appLocale.value = Locale(s.first),
    );
  }
}

/// Фото профиля: нажать — выбрать из галереи (на телефоне) или файл (в браузере).
class PhotoPicker extends StatelessWidget {
  const PhotoPicker({
    super.key,
    required this.name,
    required this.photo,
    required this.onPicked,
    this.label,
    this.url,
  });
  final String? label;

  /// Текущее фото с сервера.
  final String? url;
  final String name;
  final Uint8List? photo;
  final ValueChanged<Uint8List> onPicked;

  Future<void> _pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (file != null) onPicked(await file.readAsBytes());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      children: [
        InkWell(
          onTap: _pick,
          customBorder: const CircleBorder(),
          child: Stack(
            children: [
              UserAvatar(
                name: name.isEmpty ? '?' : name,
                photo: photo,
                url: url,
                radius: 44,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.primary,
                  child: const Icon(
                    Icons.photo_camera,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: _pick,
          child: Text(
            photo == null && url == null
                ? label ?? l.addPhoto
                : l.changePhoto,
          ),
        ),
      ],
    );
  }
}

/// Мужчина / Женщина / Компания (от этого зависит «Красавчик» или «Красавица»).
class GenderPicker extends StatelessWidget {
  const GenderPicker({super.key, required this.value, required this.onChanged});
  final Gender value;
  final ValueChanged<Gender> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return SegmentedButton<Gender>(
      segments: [
        ButtonSegment(value: Gender.male, label: Text(l.male)),
        ButtonSegment(value: Gender.female, label: Text(l.female)),
        ButtonSegment(value: Gender.company, label: Text(l.company)),
      ],
      selected: {value},
      showSelectedIcon: false,
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}
