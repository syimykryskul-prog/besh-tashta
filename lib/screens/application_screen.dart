import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../data/session.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'auth_screen.dart';

/// Заявка нуждающегося: история, сумма и доказательства
/// (фото, видеообращение, документы, удостоверение личности).
class ApplicationScreen extends StatefulWidget {
  const ApplicationScreen({super.key});

  @override
  State<ApplicationScreen> createState() => _ApplicationScreenState();
}

enum _Ev { photos, video, docs, id }

class _ApplicationScreenState extends State<ApplicationScreen> {
  bool _forMe = true;
  Category _category = Category.treatment;
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _city = TextEditingController();
  final _amount = TextEditingController();
  final _story = TextEditingController();
  final Map<_Ev, int> _files = {for (final e in _Ev.values) e: 0};

  /// С сервером: настоящие файлы (счётчики _files считаются по ним).
  final Map<_Ev, List<PickedFile>> _picked = {for (final e in _Ev.values) e: []};
  bool _busy = false;

  Future<void> _add(_Ev kind) async {
    if (!Repo.remote) {
      setState(() => _files[kind] = _files[kind]! + 1);
      return;
    }
    final List<PickedFile> got = switch (kind) {
      _Ev.photos => await FilePick.photos(),
      _Ev.video => [?await FilePick.video()],
      _Ev.docs || _Ev.id => [
        if (await FilePick.photo() case final f?) f.asDoc(),
      ],
    };
    if (!mounted) return;
    setState(() {
      _picked[kind]!.addAll(got);
      _files[kind] = _picked[kind]!.length;
    });
  }

  void _remove(_Ev kind, int i) => setState(() {
    if (Repo.remote) _picked[kind]!.removeAt(i);
    _files[kind] = _files[kind]! - 1;
  });

  static const _minPhotos = 3;
  static const _minStory = 100;

  @override
  void initState() {
    super.initState();
    final u = Session.user.value;
    if (u != null) {
      _name.text = u.name;
      _city.text = u.city;
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _age, _city, _amount, _story]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _city.text.trim().isNotEmpty &&
      (int.tryParse(_amount.text) ?? 0) > 0 &&
      _story.text.trim().length >= _minStory &&
      _files[_Ev.photos]! >= _minPhotos &&
      _files[_Ev.video]! >= 1 &&
      _files[_Ev.docs]! >= 1 &&
      _files[_Ev.id]! >= 1;

  Future<void> _submit() async {
    final local = SubmittedApplication(
      name: _name.text.trim(),
      photos: _files[_Ev.photos]!,
      videos: _files[_Ev.video]!,
      docs: _files[_Ev.docs]! + _files[_Ev.id]!,
    );
    setState(() => _busy = true);
    final ok = await Repo.guard(() => Repo.submitApplication(
      fullName: _name.text.trim(),
      age: int.tryParse(_age.text),
      city: _city.text.trim(),
      category: _category,
      story: _story.text.trim(),
      goal: int.parse(_amount.text),
      files: [for (final l in _picked.values) ...l],
      local: local,
    ).then((_) => true));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ApplicationStatusScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
    final storyLen = _story.text.trim().length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.applicationTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        key: const Key('appList'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              l.applicationIntro,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(height: 16),
          Text(l.forWhom, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l.forMe)),
              ButtonSegment(value: false, label: Text(l.forRelative)),
            ],
            selected: {_forMe},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _forMe = s.first),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('appName'),
            controller: _name,
            onChanged: (_) => setState(() {}),
            decoration: deco(l.needyName),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _age,
                  keyboardType: TextInputType.number,
                  decoration: deco(l.age),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TextField(
                  key: const Key('appCity'),
                  controller: _city,
                  onChanged: (_) => setState(() {}),
                  decoration: deco(l.city),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(l.category, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in Category.values)
                ChoiceChip(
                  label: Text(categoryLabel(l, c)),
                  selected: _category == c,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _category == c ? Colors.white : AppColors.inkSoft,
                  ),
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('appAmount'),
            controller: _amount,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: deco(l.amountNeeded),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('appStory'),
            controller: _story,
            minLines: 4,
            maxLines: 8,
            onChanged: (_) => setState(() {}),
            decoration: deco(l.storyLabel).copyWith(
              alignLabelWithHint: true,
              helperText: l.storyMin(
                storyLen > _minStory ? _minStory : storyLen,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            l.evidence,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            l.evidenceHint,
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          _evidence(
            l,
            _Ev.photos,
            Icons.photo_camera_outlined,
            l.evPhotos,
            l.evPhotosHint,
            _minPhotos,
          ),
          _evidence(
            l,
            _Ev.video,
            Icons.videocam_outlined,
            l.evVideo,
            l.evVideoHint,
            1,
          ),
          _evidence(
            l,
            _Ev.docs,
            Icons.description_outlined,
            l.evDocs,
            l.evDocsHint,
            1,
          ),
          _evidence(l, _Ev.id, Icons.badge_outlined, l.evId, l.evIdHint, 1),
          Text(
            l.demoFiles,
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _valid && !_busy ? _submit : null,
            child: Text(l.submitApplication),
          ),
          if (!_valid)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l.fillRequired,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  Widget _evidence(
    AppLocalizations l,
    _Ev kind,
    IconData icon,
    String title,
    String hint,
    int min,
  ) {
    final n = _files[kind]!;
    final done = n >= min;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    done ? Icons.check_circle : icon,
                    color: done ? AppColors.success : AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '$hint · ${l.required}',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < n; i++)
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.tint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        children: [
                          Center(child: Icon(icon, color: AppColors.logoBlue)),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: InkWell(
                              onTap: () => _remove(kind, i),
                              child: Icon(
                                Icons.close,
                                size: 16,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(
                    height: 56,
                    child: OutlinedButton.icon(
                      key: Key('add_${kind.name}'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(56, 56),
                      ),
                      onPressed: () => _add(kind),
                      icon: const Icon(Icons.add),
                      label: Text(l.add),
                    ),
                  ),
                ],
              ),
              if (n > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l.addedCount(n),
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Что происходит с заявкой после отправки.
class ApplicationStatusScreen extends StatelessWidget {
  const ApplicationStatusScreen({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: Session.application,
    builder: (context, _, _) => _build(context),
  );

  Future<void> _sendMore(BuildContext context, SubmittedApplication app) async {
    final files = await FilePick.photos();
    if (files.isEmpty) return;
    await Repo.guard(
      () => Repo.resendApplication(app.id!, [for (final f in files) f.asDoc()]),
    );
  }

  Widget _build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final app = Session.application.value;
    final state = app?.state ?? ApplicationState.pending;
    final approved = state == ApplicationState.approved;
    Widget step(String text, {required bool done, required bool current}) =>
        Row(
          children: [
            Icon(
              done
                  ? Icons.check_circle
                  : current
                  ? Icons.hourglass_top
                  : Icons.radio_button_unchecked,
              color: done
                  ? AppColors.success
                  : current
                  ? AppColors.urgent
                  : AppColors.line,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontWeight: current ? FontWeight.w800 : FontWeight.w400,
                  color: done || current ? AppColors.ink : AppColors.muted,
                ),
              ),
            ),
          ],
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.myApplication)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Icon(
            Icons.mark_email_read_outlined,
            size: 64,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            l.applicationSent,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            l.applicationSentHint,
            textAlign: TextAlign.center,
            style: const TextStyle(height: 1.4),
          ),
          if (app != null) ...[
            const SizedBox(height: 12),
            Center(
              child: Pill(
                l.attachments(app.photos, app.videos, app.docs),
                bg: AppColors.tint,
                fg: AppColors.primary,
              ),
            ),
          ],
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  step(l.stepSent, done: true, current: false),
                  const SizedBox(height: 14),
                  step(l.stepReview, done: approved, current: !approved),
                  const SizedBox(height: 14),
                  step(l.stepApproved, done: approved, current: false),
                  const SizedBox(height: 14),
                  step(l.stepDetails, done: false, current: approved),
                ],
              ),
            ),
          ),
          if (app != null && state != ApplicationState.pending) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: approved ? AppColors.tint : AppColors.urgentBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(switch (state) {
                ApplicationState.needInfo => l.appStateNeedInfo(app.note),
                ApplicationState.rejected => l.appStateRejected(app.note),
                _ => l.appStateApproved,
              }),
            ),
            if (state == ApplicationState.needInfo && app.id != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: OutlinedButton.icon(
                  onPressed: () => _sendMore(context, app),
                  icon: const Icon(Icons.upload_file),
                  label: Text(l.sendMoreFiles),
                ),
              ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: Text(l.toHome),
          ),
        ],
      ),
    );
  }
}

/// Кнопка «Подать заявку»: гостя сначала просим войти.
void openApplication(BuildContext context) {
  final nav = Navigator.of(context);
  if (Session.user.value == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.signInToApply)),
    );
    nav.push(MaterialPageRoute(builder: (_) => const PhoneScreen()));
  } else if (Session.application.value != null &&
      Session.application.value!.state != ApplicationState.rejected) {
    nav.push(
      MaterialPageRoute(builder: (_) => const ApplicationStatusScreen()),
    );
  } else {
    nav.push(MaterialPageRoute(builder: (_) => const ApplicationScreen()));
  }
}
