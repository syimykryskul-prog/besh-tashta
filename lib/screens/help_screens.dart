import 'dart:math' as math;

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
import 'auction_screen.dart';
import 'auth_screen.dart';
import 'needy_detail_screen.dart';

// Другие способы помочь: вещи, помощь делом, подписка, карта, отчёты.

String itemKindLabel(AppLocalizations l, ItemKind k) => switch (k) {
  ItemKind.clothes => l.kindClothes,
  ItemKind.shoes => l.kindShoes,
  ItemKind.food => l.kindFood,
  ItemKind.medicine => l.kindMedicine,
  ItemKind.school => l.kindSchool,
  ItemKind.furniture => l.kindFurniture,
  ItemKind.tech => l.kindTech,
  ItemKind.other => l.kindOther,
};

IconData itemKindIcon(ItemKind k) => switch (k) {
  ItemKind.clothes => Icons.checkroom,
  ItemKind.shoes => Icons.ice_skating_outlined,
  ItemKind.food => Icons.shopping_basket_outlined,
  ItemKind.medicine => Icons.medication_outlined,
  ItemKind.school => Icons.backpack_outlined,
  ItemKind.furniture => Icons.chair_outlined,
  ItemKind.tech => Icons.laptop_outlined,
  ItemKind.other => Icons.inventory_2_outlined,
};

String skillLabel(AppLocalizations l, Skill s) => switch (s) {
  Skill.doctor => l.skillDoctor,
  Skill.lawyer => l.skillLawyer,
  Skill.tutor => l.skillTutor,
  Skill.driver => l.skillDriver,
  Skill.other => l.skillOther,
};

String offerStateLabel(AppLocalizations l, OfferState s) => switch (s) {
  OfferState.pending => l.offerPending,
  OfferState.accepted => l.offerAccepted,
  OfferState.delivered => l.offerDelivered,
  OfferState.rejected => l.offerRejected,
};

InputDecoration _deco(String label) => InputDecoration(
  labelText: label,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
);

Widget _label(String text) => Padding(
  padding: const EdgeInsets.only(top: 16, bottom: 8),
  child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800)),
);

/// Блок «Другие способы помочь» для главной.
class OtherWaysCard extends StatelessWidget {
  const OtherWaysCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    Widget tile(IconData icon, String title, String sub, VoidCallback onTap) =>
        ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: AppColors.tint,
            child: Icon(icon, color: AppColors.primary),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(sub),
          trailing: const Icon(Icons.chevron_right),
        );
    void push(Widget w) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));
    return Card(
      child: Column(
        children: [
          tile(
            Icons.checkroom,
            l.giveItems,
            l.giveItemsHint,
            () => push(const ItemDonationScreen()),
          ),
          tile(
            Icons.handshake_outlined,
            l.giveTime,
            l.giveTimeHint,
            () => push(const ServiceOfferScreen()),
          ),
          tile(
            Icons.autorenew,
            l.monthlyHelp,
            l.monthlyHelpHint,
            () => showSubscriptionSheet(context),
          ),
          tile(
            Icons.gavel,
            l.auction,
            l.auctionHint,
            () => push(const AuctionScreen()),
          ),
          tile(
            Icons.map_outlined,
            l.mapTitle,
            l.mapHint,
            () => push(const HelpMapScreen()),
          ),
        ],
      ),
    );
  }
}

/// Пожертвование вещью.
class ItemDonationScreen extends StatefulWidget {
  const ItemDonationScreen({super.key, this.fundraiserId});
  final String? fundraiserId;

  @override
  State<ItemDonationScreen> createState() => _ItemDonationScreenState();
}

class _ItemDonationScreenState extends State<ItemDonationScreen> {
  final _desc = TextEditingController();
  late String? _target = widget.fundraiserId;
  ItemKind? _kind;
  ItemCondition _condition = ItemCondition.used;
  ItemDelivery _delivery = ItemDelivery.dropOff;
  int _photos = 0;
  final List<PickedFile> _files = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (_target != null) {
      final f = Store.fundraisers.value.firstWhere((f) => f.id == _target);
      if (f.needs.isNotEmpty) _kind = f.needs.first;
    }
  }

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  bool get _valid => _kind != null && _desc.text.trim().isNotEmpty;

  int get _photoCount => Repo.remote ? _files.length : _photos;

  Future<void> _send() async {
    final l = AppLocalizations.of(context)!;
    if (askSignInIfGuest(context)) return;
    setState(() => _busy = true);
    final ok = await Repo.guard(() => Repo.offerItem(
      ItemOffer(
        id: 'my${DateTime.now().microsecondsSinceEpoch}',
        donor: Session.user.value?.name ?? 'Гость',
        kind: _kind!,
        description: _desc.text.trim(),
        condition: _condition,
        delivery: _delivery,
        fundraiserId: _target,
        photos: Repo.remote ? _files.length : _photos,
        mine: true,
      ),
      _files,
    ).then((_) => true));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.favorite, color: AppColors.primary, size: 40),
        content: Text(l.itemSent, textAlign: TextAlign.center),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text(l.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final active = Store.fundraisers.value.where((f) => !f.isClosed).toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.giveItems)),
      body: ListView(
        key: const Key('itemList'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          DropdownButtonFormField<String?>(
            initialValue: _target,
            isExpanded: true,
            decoration: _deco(l.chooseFundraiser),
            items: [
              DropdownMenuItem(value: null, child: Text(l.toFund)),
              for (final f in active)
                DropdownMenuItem(
                  value: f.id,
                  child: Text(f.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => setState(() => _target = v),
          ),
          _label(l.whatGive),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in ItemKind.values)
                ChoiceChip(
                  key: Key('kind_${k.name}'),
                  avatar: Icon(itemKindIcon(k), size: 18),
                  label: Text(itemKindLabel(l, k)),
                  selected: _kind == k,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('itemDesc'),
            controller: _desc,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: _deco(l.itemDescription),
          ),
          _label(l.condition),
          SegmentedButton<ItemCondition>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ItemCondition.newItem,
                label: Text(l.condNew),
              ),
              ButtonSegment(value: ItemCondition.used, label: Text(l.condUsed)),
            ],
            selected: {_condition},
            onSelectionChanged: (s) => setState(() => _condition = s.first),
          ),
          _label(l.delivery),
          RadioGroup<ItemDelivery>(
            groupValue: _delivery,
            onChanged: (v) => setState(() => _delivery = v!),
            child: Column(
              children: [
                RadioListTile(
                  value: ItemDelivery.dropOff,
                  title: Text(l.dropOff),
                  subtitle: Text(
                    Store.dropPoints.value.map((p) => p.city).join(', '),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                RadioListTile(
                  value: ItemDelivery.pickup,
                  title: Text(l.pickup),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await addPhotos(_files, () => _photos++);
              if (mounted) setState(() {});
            },
            icon: Icon(
              _photoCount > 0 ? Icons.check_circle : Icons.add_a_photo_outlined,
            ),
            label: Text(
              _photoCount > 0 ? l.photosAdded(_photoCount) : l.addItemPhoto,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('sendItem'),
            onPressed: _valid && !_busy ? _send : null,
            child: Text(l.send),
          ),
        ],
      ),
    );
  }
}

/// Помощь делом: специалист предлагает своё время.
class ServiceOfferScreen extends StatefulWidget {
  const ServiceOfferScreen({super.key});

  @override
  State<ServiceOfferScreen> createState() => _ServiceOfferScreenState();
}

class _ServiceOfferScreenState extends State<ServiceOfferScreen> {
  final _text = TextEditingController();
  Skill? _skill;
  double _hours = 8;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final valid = _skill != null && _text.text.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(l.giveTime)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          _label(l.whatCanYouDo),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in Skill.values)
                ChoiceChip(
                  label: Text(skillLabel(l, s)),
                  selected: _skill == s,
                  onSelected: (_) => setState(() => _skill = s),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _text,
            maxLines: 4,
            onChanged: (_) => setState(() {}),
            decoration: _deco(l.serviceText),
          ),
          _label('${l.hoursPerMonth}: ${_hours.round()}'),
          Slider(
            value: _hours,
            min: 2,
            max: 40,
            divisions: 19,
            label: '${_hours.round()}',
            onChanged: (v) => setState(() => _hours = v),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: valid
                ? () async {
                    if (askSignInIfGuest(context)) return;
                    final messenger = ScaffoldMessenger.of(context);
                    final ok = await Repo.guard(() => Repo.offerService(
                      ServiceOffer(
                        'my${DateTime.now().microsecondsSinceEpoch}',
                        Session.user.value?.name ?? 'Гость',
                        _skill!,
                        _text.text.trim(),
                        _hours.round(),
                      ),
                    ).then((_) => true));
                    if (ok != true || !context.mounted) return;
                    Navigator.pop(context);
                    messenger
                        .showSnackBar(SnackBar(content: Text(l.serviceSent)));
                  }
                : null,
            child: Text(l.send),
          ),
        ],
      ),
    );
  }
}

/// С сервером помогать может только вошедший пользователь.
/// true — гостя отправили на вход.
bool askSignInIfGuest(BuildContext context) {
  if (!Repo.remote || Session.user.value != null) return false;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context)!.signInToHelp)),
  );
  Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const PhoneScreen()));
  return true;
}

/// Фото для формы: с сервером — настоящий выбор из галереи,
/// в демо — просто счётчик.
Future<void> addPhotos(List<PickedFile> files, VoidCallback demoIncrement) async {
  if (!Repo.remote) return demoIncrement();
  files.addAll(await FilePick.photos());
}

/// Оформление ежемесячной помощи фонду.
Future<void> showSubscriptionSheet(BuildContext context) async {
  final l = AppLocalizations.of(context)!;
  if (askSignInIfGuest(context)) return;
  const amounts = [300, 500, 1000, 3000];
  var amount = Store.subscription.value ?? 500;
  var day = Store.subscriptionDay.value;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.monthlyHelp,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              l.monthlyNote,
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in amounts)
                  ChoiceChip(
                    label: Text(l.som(fmt(a))),
                    selected: a == amount,
                    onSelected: (_) => set(() => amount = a),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              key: const Key('payDay'),
              initialValue: day,
              decoration: _deco(l.payDay),
              items: [
                for (var d = 1; d <= 28; d++)
                  DropdownMenuItem(value: d, child: Text(l.dayOfMonth(d))),
              ],
              onChanged: (v) => set(() => day = v ?? day),
            ),
            const SizedBox(height: 6),
            Text(
              l.subscriptionDayNote(day),
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.startSubscription),
            ),
          ],
        ),
      ),
    ),
  );
  if (ok == true && context.mounted) {
    final messenger = ScaffoldMessenger.of(context);
    final done = await Repo.guard(
      () => Repo.subscribe(amount, day).then((_) => true),
    );
    if (done == true) {
      messenger.showSnackBar(SnackBar(content: Text(l.subscriptionStarted)));
    }
  }
}

/// Поделиться сбором в мессенджерах.
void showShareSheet(BuildContext context, Fundraiser f) {
  final l = AppLocalizations.of(context)!;
  final url = 'https://beshtashta.kg/f/${f.id}';
  final text = l.shareText(f.name, url);
  void copy(BuildContext ctx) {
    // В приложении здесь откроется системное окно «Поделиться» (share_plus).
    Clipboard.setData(ClipboardData(text: text));
    Navigator.pop(ctx);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.linkCopied)));
  }

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.share,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(text, style: const TextStyle(fontSize: 13)),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 2.6,
              mainAxisSpacing: 8,
              children: [
                for (final (name, color) in const [
                  ('WhatsApp', Color(0xFF25D366)),
                  ('Telegram', Color(0xFF229ED9)),
                  ('Instagram', Color(0xFFC13584)),
                  ('Facebook', Color(0xFF1877F2)),
                  ('TikTok', Color(0xFF111111)),
                  ('Одноклассники', Color(0xFFEE8208)),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilledButton(
                      key: Key('soc_$name'),
                      style: FilledButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      onPressed: () => copy(ctx),
                      child: FittedBox(child: Text(name)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => copy(ctx),
              icon: const Icon(Icons.link),
              label: Text(l.copyLink),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Отчёт по сбору: куда ушли деньги.
class FundReportCard extends StatelessWidget {
  const FundReportCard(this.f, {super.key});
  final Fundraiser f;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final total = f.report.fold<int>(0, (s, e) => s + e.amount);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.fact_check_outlined, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.fundReport,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (f.report.isEmpty)
              Text(
                l.noReportYet,
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              )
            else ...[
              for (final e in f.report)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.text),
                            Text(
                              l.photosAndReceipts(e.photos),
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (e.videos > 0) ...[
                              const SizedBox(height: 6),
                              InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                      SnackBar(
                                        content: Text(l.videosN(e.videos)),
                                      ),
                                    ),
                                child: Container(
                                  height: 64,
                                  width: 110,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    gradient: heroGradient,
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      const Icon(
                                        Icons.play_circle_fill,
                                        color: Colors.white,
                                        size: 34,
                                      ),
                                      Positioned(
                                        right: 6,
                                        bottom: 4,
                                        child: Text(
                                          l.videosN(e.videos),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l.som(fmt(e.amount)),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l.som(fmt(f.collected))} ${l.collected}',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                  Text(
                    l.som(fmt(total)),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Админ публикует отчёт по сбору.
class NewReportScreen extends StatefulWidget {
  const NewReportScreen({super.key});

  @override
  State<NewReportScreen> createState() => _NewReportScreenState();
}

class _NewReportScreenState extends State<NewReportScreen> {
  final _text = TextEditingController();
  final _amount = TextEditingController();
  String? _target;
  int _photos = 0;
  final List<PickedFile> _files = [];
  bool _busy = false;

  int get _count => Repo.remote ? _files.length : _photos;

  @override
  void dispose() {
    _text.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final all = Store.fundraisers.value;
    final valid =
        _target != null &&
        _text.text.trim().isNotEmpty &&
        (int.tryParse(_amount.text) ?? 0) > 0;
    return Scaffold(
      appBar: AppBar(title: Text(l.addReport)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _target,
            isExpanded: true,
            decoration: _deco(l.chooseFundraiser),
            items: [
              for (final f in all)
                DropdownMenuItem(
                  value: f.id,
                  child: Text(f.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => setState(() => _target = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: _deco(l.reportText),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: _deco(l.amountSom),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await addPhotos(_files, () => _photos++);
              if (mounted) setState(() {});
            },
            icon: Icon(_count > 0 ? Icons.check_circle : Icons.attach_file),
            label: Text(
              _count > 0 ? l.photosAndReceipts(_count) : l.attachReceiptsPhotos,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: valid && !_busy
                ? () async {
                    setState(() => _busy = true);
                    final ok = await Repo.guard(() => Repo.addReport(
                      _target!,
                      ReportEntry(
                        _text.text.trim(),
                        int.parse(_amount.text),
                        _count,
                      ),
                      _files,
                    ).then((_) => true));
                    if (!context.mounted) return;
                    setState(() => _busy = false);
                    if (ok == true) Navigator.pop(context);
                  }
                : null,
            child: Text(l.publish),
          ),
        ],
      ),
    );
  }
}

/// Карта помощи (в прототипе — схема Кыргызстана).
class HelpMapScreen extends StatefulWidget {
  const HelpMapScreen({super.key});

  @override
  State<HelpMapScreen> createState() => _HelpMapScreenState();
}

class _HelpMapScreenState extends State<HelpMapScreen> {
  /// Примерные координаты городов (долгота, широта).
  static const _cities = <String, (double, double)>{
    'Бишкек': (74.6, 42.87),
    'Ош': (72.8, 40.53),
    'Нарын': (76.0, 41.43),
    'Каракол': (78.39, 42.49),
    'Жалал-Абад': (73.0, 40.93),
    'Талас': (72.24, 42.52),
    'Баткен': (70.82, 40.06),
    'Чолпон-Ата': (77.08, 42.65),
  };

  bool _needy = true;
  bool _points = true;

  static Offset _pos(double lon, double lat, Size s) => Offset(
    (lon - 69.0) / (80.5 - 69.0) * s.width,
    (43.4 - lat) / (43.4 - 39.2) * s.height,
  );

  void _openCity(String city) {
    final l = AppLocalizations.of(context)!;
    final needy = Store.fundraisers.value
        .where((f) => f.city == city && !f.isClosed)
        .toList();
    final points = Store.dropPoints.value.where((p) => p.city == city).toList();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(
              city,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            for (final f in needy)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.favorite, color: AppColors.urgent),
                title: Text(f.name),
                subtitle: FundProgress(f),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => NeedyDetailScreen(f.id)),
                  );
                },
              ),
            for (final p in points)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.primary,
                ),
                title: Text(p.name),
                subtitle: Text(p.hours),
              ),
            if (needy.isEmpty && points.isEmpty)
              Text(l.mapHint, style: TextStyle(color: AppColors.muted)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final active = Store.fundraisers.value.where((f) => !f.isClosed);
    return Scaffold(
      appBar: AppBar(title: Text(l.mapTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                avatar: Icon(Icons.favorite, color: AppColors.urgent),
                label: Text(l.needyOnMap),
                selected: _needy,
                showCheckmark: false,
                onSelected: (v) => setState(() => _needy = v),
              ),
              FilterChip(
                avatar: Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.primary,
                ),
                label: Text(l.dropPoints),
                selected: _points,
                showCheckmark: false,
                onSelected: (v) => setState(() => _points = v),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: 1.6,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.dark
                    ? const Color(0xFF17302A)
                    : const Color(0xFFE8F1E4),
                borderRadius: BorderRadius.circular(18),
              ),
              clipBehavior: Clip.antiAlias,
              child: LayoutBuilder(
                builder: (context, c) {
                  final size = Size(c.maxWidth, c.maxHeight);
                  final pins = <Widget>[];
                  _cities.forEach((city, ll) {
                    final p = _pos(ll.$1, ll.$2, size);
                    final n = active.where((f) => f.city == city).length;
                    final hasPoint = Store.dropPoints.value.any(
                      (d) => d.city == city,
                    );
                    final showNeedy = _needy && n > 0;
                    final showPoint = _points && hasPoint;
                    if (!showNeedy && !showPoint) return;
                    pins.add(
                      Positioned(
                        left: p.dx - 14,
                        top: p.dy - 28,
                        child: GestureDetector(
                          onTap: () => _openCity(city),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                showNeedy ? Icons.location_on : Icons.store,
                                size: 28,
                                color: showNeedy
                                    ? AppColors.urgent
                                    : AppColors.primary,
                              ),
                              Text(
                                city,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  });
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(painter: _CountryPainter(_pos)),
                      ),
                      ...pins,
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.mapDemoNote,
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          SectionHeader(l.dropPoints),
          for (final p in Store.dropPoints.value)
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.primary,
                ),
                title: Text('${p.name} · ${p.city}'),
                subtitle: Text(p.hours),
                onTap: () => _openCity(p.city),
              ),
            ),
        ],
      ),
    );
  }
}

class _CountryPainter extends CustomPainter {
  _CountryPainter(this.pos);
  final Offset Function(double, double, Size) pos;

  // Упрощённый контур Кыргызстана.
  static const _border = <(double, double)>[
    (69.3, 40.1),
    (70.6, 39.9),
    (71.8, 39.6),
    (73.6, 39.45),
    (74.9, 40.4),
    (76.8, 40.4),
    (78.3, 41.0),
    (80.2, 42.1),
    (79.3, 42.8),
    (76.0, 43.0),
    (74.3, 43.2),
    (73.4, 42.5),
    (71.2, 42.8),
    (70.9, 42.2),
    (71.6, 41.6),
    (70.7, 41.2),
    (70.0, 40.3),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (var i = 0; i < _border.length; i++) {
      final p = pos(_border[i].$1, _border[i].$2, size);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF9DBF8F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Озеро Иссык-Куль.
    final c = pos(77.3, 42.42, size);
    canvas.drawOval(
      Rect.fromCenter(
        center: c,
        width: size.width * 0.15,
        height: size.height * 0.07,
      ),
      Paint()..color = const Color(0xFFBFDDF2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Админ: вещи и помощь делом.
class AdminGoodsScreen extends StatefulWidget {
  const AdminGoodsScreen({super.key});

  @override
  State<AdminGoodsScreen> createState() => _AdminGoodsScreenState();
}

class _AdminGoodsScreenState extends State<AdminGoodsScreen> {
  bool _items = true;

  bool get _canEdit => Session.adminRole != AdminRole.viewer;

  Future<void> _accept(ItemOffer o) async {
    final l = AppLocalizations.of(context)!;
    final c = TextEditingController();
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(o.description),
        content: TextField(
          key: const Key('valueField'),
          controller: c,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: _deco(l.estimateValue),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.close)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(c.text) ?? 0),
            child: Text(l.approve),
          ),
        ],
      ),
    );
    if (value != null) await Repo.guard(() => Repo.acceptItem(o.id, value));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.goodsAndServices)),
      body: ListenableBuilder(
        listenable: Listenable.merge([Store.itemOffers, Store.serviceOffers]),
        builder: (context, _) {
          final names = {for (final f in Store.fundraisers.value) f.id: f.name};
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: true,
                    label: Text(
                      '${l.itemsTab} · ${Store.itemOffers.value.length}',
                    ),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text(
                      '${l.servicesTab} · ${Store.serviceOffers.value.length}',
                    ),
                  ),
                ],
                selected: {_items},
                onSelectionChanged: (s) => setState(() => _items = s.first),
              ),
              const SizedBox(height: 12),
              if (_items)
                for (final o in Store.itemOffers.value)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                itemKindIcon(o.kind),
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${itemKindLabel(l, o.kind)} · ${o.donor}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(o.description),
                          const SizedBox(height: 4),
                          Text(
                            [
                              o.condition == ItemCondition.newItem
                                  ? l.condNew
                                  : l.condUsed,
                              o.delivery == ItemDelivery.dropOff
                                  ? l.dropOff
                                  : l.pickup,
                              o.fundraiserId == null
                                  ? l.toFund
                                  : l.forFundraiser(
                                      names[o.fundraiserId] ?? '',
                                    ),
                              l.photosAdded(o.photos),
                            ].join(' · '),
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Pill(
                                offerStateLabel(l, o.state),
                                bg: o.state == OfferState.rejected
                                    ? AppColors.urgentBg
                                    : o.state == OfferState.pending
                                    ? AppColors.line
                                    : AppColors.successBg,
                                fg: o.state == OfferState.rejected
                                    ? AppColors.urgent
                                    : o.state == OfferState.pending
                                    ? AppColors.inkSoft
                                    : AppColors.success,
                              ),
                              if (o.value > 0)
                                Text(
                                  l.valueSom(l.som(fmt(o.value))),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                          if (_canEdit && o.state == OfferState.pending)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: FilledButton(
                                      key: Key('accept_${o.id}'),
                                      onPressed: () => _accept(o),
                                      child: Text(l.approve),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => Repo.guard(
                                        () => Repo.rejectItem(o.id),
                                      ),
                                      child: Text(l.reject),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (_canEdit && o.state == OfferState.accepted)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: OutlinedButton.icon(
                                onPressed: () => Repo.guard(
                                  () => Repo.deliverItem(o.id),
                                ),
                                icon: const Icon(Icons.local_shipping_outlined),
                                label: Text(l.markDelivered),
                              ),
                            ),
                        ],
                      ),
                    ),
                  )
              else
                for (final s in Store.serviceOffers.value)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.tint,
                        child: Text(
                          s.name.characters.first,
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ),
                      title: Text(
                        '${s.name} · ${skillLabel(l, s.skill)}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text('${s.text}\n${l.hoursN(s.hours)}'),
                      isThreeLine: true,
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// Мои вещи в кабинете.
class MyItemsCard extends StatelessWidget {
  const MyItemsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ValueListenableBuilder(
      valueListenable: Store.itemOffers,
      builder: (context, all, _) {
        final mine = all.where((o) => o.mine).toList();
        if (mine.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(l.myItems),
            Card(
              child: Column(
                children: [
                  for (final o in mine)
                    ListTile(
                      leading: Icon(
                        itemKindIcon(o.kind),
                        color: AppColors.primary,
                      ),
                      title: Text(o.description),
                      subtitle: Text(offerStateLabel(l, o.state)),
                      trailing: o.value > 0
                          ? Text(
                              '+${math.max(0, beshTashtaFor(o.value))}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            )
                          : null,
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Карточка подписки в кабинете.
class SubscriptionCard extends StatelessWidget {
  const SubscriptionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ValueListenableBuilder(
      valueListenable: Store.subscription,
      builder: (context, amount, _) => Card(
        child: ListTile(
          leading: Icon(Icons.autorenew, color: AppColors.primary),
          title: Text(
            amount == null
                ? l.monthlyHelp
                : l.subscriptionActive(l.som(fmt(amount))),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: amount == null
              ? Text(l.monthlyHelpHint)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.subscriptionDayNote(Store.subscriptionDay.value)),
                    TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => showSubscriptionSheet(context),
                      child: Text(l.payDay),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => Repo.guard(Repo.cancelSubscription),
                      child: Text(l.cancelSubscription),
                    ),
                  ],
                ),
          trailing: amount == null ? const Icon(Icons.chevron_right) : null,
          onTap: amount == null ? () => showSubscriptionSheet(context) : null,
        ),
      ),
    );
  }
}

String complaintReasonLabel(AppLocalizations l, ComplaintReason r) =>
    switch (r) {
      ComplaintReason.fraud => l.reasonFraud,
      ComplaintReason.falseInfo => l.reasonFalse,
      ComplaintReason.alreadyHelped => l.reasonHelped,
      ComplaintReason.other => l.reasonOther,
    };

/// Жалоба на сбор: видна администратору.
Future<void> showComplaintSheet(BuildContext context, Fundraiser f) async {
  final l = AppLocalizations.of(context)!;
  if (askSignInIfGuest(context)) return;
  final comment = TextEditingController();
  var reason = ComplaintReason.fraud;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          24 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.complaintTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            RadioGroup<ComplaintReason>(
              groupValue: reason,
              onChanged: (v) => set(() => reason = v!),
              child: Column(
                children: [
                  for (final r in ComplaintReason.values)
                    RadioListTile(
                      value: r,
                      title: Text(complaintReasonLabel(l, r)),
                      contentPadding: EdgeInsets.zero,
                    ),
                ],
              ),
            ),
            TextField(
              controller: comment,
              maxLines: 3,
              decoration: _deco(l.complaintComment),
            ),
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('sendComplaint'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.send),
            ),
          ],
        ),
      ),
    ),
  );
  if (ok == true && context.mounted) {
    final messenger = ScaffoldMessenger.of(context);
    final added = await Repo.guard(() => Repo.addComplaint(
      Complaint(
        id: 'c${DateTime.now().microsecondsSinceEpoch}',
        fundraiserId: f.id,
        reason: reason,
        comment: comment.text.trim(),
        from: Session.user.value?.name ?? 'Гость',
      ),
    ));
    if (added != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(added ? l.complaintSent : l.alreadyComplained)),
      );
    }
  }
  comment.dispose();
}

/// Админ: жалобы на сборы.
/// Больше 100 жалоб — сбор здесь, на проверке. Больше 1000 — удалён сам.
class ComplaintsScreen extends StatelessWidget {
  const ComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final canEdit = Session.adminRole != AdminRole.viewer;
    return Scaffold(
      appBar: AppBar(title: Text(l.complaints)),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          Store.complaints,
          Store.fundraisers,
          Store.removed,
        ]),
        builder: (context, _) {
          final review = Store.fundraisers.value
              .where((f) => f.complaints > complaintsReviewThreshold)
              .toList();
          final below = Store.fundraisers.value
              .where(
                (f) =>
                    f.complaints > 0 &&
                    f.complaints <= complaintsReviewThreshold,
              )
              .length;
          final removed = Store.removed.value;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  l.complaintsRule,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              SectionHeader(l.underReview),
              if (review.isEmpty)
                Text(l.noComplaints, style: TextStyle(color: AppColors.muted)),
              for (final f in review) _reviewCard(context, l, f, canEdit),
              if (below > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l.belowThreshold(below),
                    style: TextStyle(color: AppColors.muted, fontSize: 13),
                  ),
                ),
              if (removed.isNotEmpty) ...[
                SectionHeader(l.removedFundraisers),
                for (final f in removed)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.delete_outline,
                        color: AppColors.urgent,
                      ),
                      title: Text(
                        f.name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '${f.removedAuto ? l.removedAuto : l.removedByAdmin}\n'
                        '${l.movedToFund(l.som(fmt(f.collected)))}',
                      ),
                      isThreeLine: true,
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _reviewCard(
    BuildContext context,
    AppLocalizations l,
    Fundraiser f,
    bool canEdit,
  ) {
    final items = Store.complaints.value
        .where((c) => c.fundraiserId == f.id && !c.resolved)
        .toList();
    final byReason = <ComplaintReason, int>{};
    for (final c in items) {
      byReason[c.reason] = (byReason[c.reason] ?? 0) + 1;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flag, color: AppColors.urgent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    f.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  l.complaintsN(f.complaints),
                  style: TextStyle(
                    color: AppColors.urgent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: f.complaints / complaintsAutoRemoveThreshold,
              color: AppColors.urgent,
              backgroundColor: AppColors.line,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            for (final e in byReason.entries)
              Text('• ${complaintReasonLabel(l, e.key)}: ${e.value}'),
            for (final c in items.where((c) => c.comment.isNotEmpty).take(3))
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '«${c.comment}» — ${c.from}',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ),
            const SizedBox(height: 4),
            Text(
              '${l.som(fmt(f.collected))} ${l.collected}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => NeedyDetailScreen(f.id)),
                  ),
                  child: Text(l.fundraiser),
                ),
                if (canEdit) ...[
                  FilledButton(
                    onPressed: () =>
                        Repo.guard(() => Repo.clearComplaints(f.id)),
                    child: Text(l.allGood),
                  ),
                  FilledButton(
                    key: Key('remove_${f.id}'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.urgent,
                    ),
                    onPressed: () =>
                        Repo.guard(() => Repo.removeFundraiser(f.id)),
                    child: Text(l.removeFundraiser),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
