import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../data/ai_names.dart';
import '../data/models.dart';

import '../data/session.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'application_screen.dart';

/// Приветствие: войти по телефону или смотреть без входа.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      body: OrnamentBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Center(child: Logo(size: 120)),
                const SizedBox(height: 16),
                Text(
                  l.appTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.welcomeTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l.welcomeText,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, height: 1.4),
                ),
                const Spacer(),
                const LanguageSwitch(),
                const SizedBox(height: 16),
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
                TextButton(
                  onPressed: Session.demoOwner,
                  child: Text(l.demoOwner),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final _ctrl = TextEditingController();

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
            onPressed: _valid
                ? () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CodeScreen(phone: '+996 ${_ctrl.text}'),
                    ),
                  )
                : null,
            child: Text(l.getCode),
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
              LengthLimitingTextInputFormatter(4),
            ],
            onChanged: (v) => setState(() => _code = v),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: 16,
            ),
            decoration: InputDecoration(
              hintText: '••••',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.codeDemo,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _code.length == 4
                ? () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProfileSetupScreen(phone: widget.phone),
                    ),
                  )
                : null,
            child: Text(l.confirm),
          ),
          TextButton(onPressed: () {}, child: Text(l.resendCode)),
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
    _aiName = AiNames.generate(Localizations.localeOf(context).languageCode);
    _name.text = _aiName!;
  }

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

  void _finish() {
    Session.user.value = UserProfile(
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
            onPressed: _valid ? _finish : null,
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
  });
  final String? label;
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
          child: Text(photo == null ? label ?? l.addPhoto : l.changePhoto),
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
