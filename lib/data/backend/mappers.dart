// Строки Supabase → модели приложения.
//
// Имена полей — как в supabase/migrations. Суммы на сервере bigint,
// в приложении int (сомы).
import '../models.dart';
import '../session.dart';

typedef Json = Map<String, dynamic>;

/// Публичная ссылка на файл в бакете `public`.
typedef PublicUrl = String Function(String path);

int _int(Object? v) => v == null ? 0 : (v as num).toInt();
String _str(Object? v) => v == null ? '' : '$v';
String? _strOrNull(Object? v) => v == null || '$v'.isEmpty ? null : '$v';
DateTime _time(Object? v) =>
    v == null ? DateTime.now() : DateTime.parse('$v').toLocal();
List<Json> _list(Object? v) => v is List
    ? v.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
    : const [];

/// «996700000001» → «+996 700 000 001».
String formatPhone(String? digits) {
  final d = (digits ?? '').replaceAll(RegExp(r'\D'), '');
  if (d.length != 12) return d.isEmpty ? '' : '+$d';
  return '+${d.substring(0, 3)} ${d.substring(3, 6)} '
      '${d.substring(6, 9)} ${d.substring(9)}';
}

/// «+996 700 000 001» → «996700000001».
String phoneDigits(String phone) => phone.replaceAll(RegExp(r'\D'), '');

/// Номер для Supabase Auth: «+996700000001».
String phoneE164(String phone) => '+${phoneDigits(phone)}';

Status statusOf(Object? v) => switch (v) {
  'seitek' => Status.seitek,
  'semetei' => Status.semetei,
  'manas' => Status.manas,
  _ => Status.krasavchik,
};

Gender genderOf(Object? v) => switch (v) {
  'female' => Gender.female,
  'company' => Gender.company,
  _ => Gender.male,
};

Category categoryOf(Object? v) => switch (v) {
  'housing' => Category.housing,
  'food' => Category.food,
  'study' => Category.study,
  _ => Category.treatment,
};

ItemKind itemKindOf(Object? v) => ItemKind.values.firstWhere(
  (k) => k.name == v,
  orElse: () => ItemKind.other,
);

/// Значения перечислений для записи на сервер.
String itemConditionName(ItemCondition c) =>
    c == ItemCondition.newItem ? 'new' : 'used';
String itemDeliveryName(ItemDelivery d) =>
    d == ItemDelivery.dropOff ? 'drop_off' : 'pickup';
String complaintReasonName(ComplaintReason r) => switch (r) {
  ComplaintReason.fraud => 'fraud',
  ComplaintReason.falseInfo => 'false_info',
  ComplaintReason.alreadyHelped => 'already_helped',
  ComplaintReason.other => 'other',
};
String expenseKindName(ExpenseKind k) =>
    k == ExpenseKind.bankFee ? 'bank_fee' : k.name;

ComplaintReason complaintReasonOf(Object? v) => switch (v) {
  'fraud' => ComplaintReason.fraud,
  'false_info' => ComplaintReason.falseInfo,
  'already_helped' => ComplaintReason.alreadyHelped,
  _ => ComplaintReason.other,
};

AdminRole? roleOf(Object? v) => switch (v) {
  'owner' => AdminRole.owner,
  'editor' => AdminRole.editor,
  'viewer' => AdminRole.viewer,
  _ => null,
};

IncomeMethod incomeMethodOf(Object? v) => switch (v) {
  'receipt' => IncomeMethod.receipt,
  'items' => IncomeMethod.items,
  'auction' => IncomeMethod.auction,
  'monthly' => IncomeMethod.monthly,
  'cash' => IncomeMethod.cash,
  _ => IncomeMethod.elqr,
};

ExpenseKind expenseKindOf(Object? v) => switch (v) {
  'payout' => ExpenseKind.payout,
  'purchase' => ExpenseKind.purchase,
  'transport' => ExpenseKind.transport,
  'rent' => ExpenseKind.rent,
  'salary' => ExpenseKind.salary,
  'bank_fee' => ExpenseKind.bankFee,
  _ => ExpenseKind.other,
};

/// В приложении 5 видов уведомлений; служебные виды сервера
/// показываются ближайшим по смыслу значком.
NotificationKind notificationKindOf(Object? v) => switch (v) {
  'thanks' || 'reminder' => NotificationKind.thanks,
  'fundraiser' => NotificationKind.fundraiser,
  'application' || 'moderation' => NotificationKind.application,
  'auction' => NotificationKind.auction,
  _ => NotificationKind.news,
};

/// Поля сбора для select (со сметой, вещами и отчётом).
const fundraiserSelect =
    'id, title, title_ky, city, category, story, story_ky, goal, urgent, '
    'cover_path, collected, donors_count, complaints_count, status, '
    'close_reason, removed_reason, created_at, '
    'budget_lines(title, title_ky, amount, position), '
    'fundraiser_needs(kind), '
    'fundraiser_reports(id, text, text_ky, amount, created_at, attachments(kind))';

Fundraiser fundraiserFrom(Json r, PublicUrl url) {
  final budget = _list(r['budget_lines'])
    ..sort((a, b) => _int(a['position']).compareTo(_int(b['position'])));
  final reports = _list(r['fundraiser_reports'])
    ..sort((a, b) => _str(a['created_at']).compareTo(_str(b['created_at'])));
  final created = _time(r['created_at']);
  return Fundraiser(
    id: r['id'] as String,
    name: _str(r['title']),
    nameKy: _strOrNull(r['title_ky']),
    city: _str(r['city']),
    category: categoryOf(r['category']),
    collected: _int(r['collected']),
    goal: _int(r['goal']),
    donors: _int(r['donors_count']),
    story: _str(r['story']),
    storyKy: _strOrNull(r['story_ky']),
    urgent: r['urgent'] == true,
    // Закрыт (цель собрана или админом) — во вкладке «Закрытые».
    closedByAdmin: r['status'] == 'closed',
    complaints: _int(r['complaints_count']),
    removedAuto: r['removed_reason'] == 'complaints',
    needs: [
      for (final n in _list(r['fundraiser_needs'])) itemKindOf(n['kind']),
    ],
    budget: [
      for (final b in budget) BudgetLine(_str(b['title']), _int(b['amount'])),
    ],
    report: [
      for (final e in reports)
        ReportEntry(
          _str(e['text']),
          _int(e['amount']),
          _list(e['attachments']).where((a) => a['kind'] != 'video').length,
          videos: _list(e['attachments'])
              .where((a) => a['kind'] == 'video')
              .length,
        ),
    ],
    postedDaysAgo: DateTime.now().difference(created).inDays,
    coverUrl: r['cover_path'] == null ? null : url(r['cover_path'] as String),
  );
}

FundComment commentFrom(Json r) => FundComment(
  _str(r['author']),
  _str(r['text']),
  _time(r['created_at']),
  mine: r['mine'] == true,
  id: r['id'] as String?,
);

AppNotification notificationFrom(Json r) => AppNotification(
  notificationKindOf(r['kind']),
  _str(r['title']),
  _str(r['body']),
  _time(r['created_at']),
  titleKy: _strOrNull(r['title_ky']),
  textKy: _strOrNull(r['body_ky']),
  id: r['id'] as String?,
  data: (r['data'] as Map?)?.cast<String, dynamic>() ?? const {},
);

NewsItem newsFrom(Json r) => NewsItem(
  _time(r['published_at']),
  _str(r['title']),
  _str(r['text']),
  titleKy: _strOrNull(r['title_ky']),
  textKy: _strOrNull(r['text_ky']),
);

Partner partnerFrom(Json r) => Partner(
  r['id'] as String,
  _str(r['name']),
  _str(r['kind']),
  _str(r['offer']),
  _int(r['cost']),
);

DropPoint dropPointFrom(Json r) => DropPoint(
  [_str(r['name']), _str(r['address'])].where((s) => s.isNotEmpty).join(', '),
  _str(r['city']),
  _str(r['hours']),
);

AuctionLot lotFrom(Json r, List<Json> bids) {
  final sorted = [...bids]
    ..sort((a, b) => _int(a['amount']).compareTo(_int(b['amount'])));
  final status = r['status'];
  return AuctionLot(
    id: r['id'] as String,
    title: _str(r['title']),
    titleKy: _strOrNull(r['title_ky']),
    owner: _str(r['owner_name']),
    ownerKy: _strOrNull(r['owner_name_ky']),
    story: _str(r['story']),
    storyKy: _strOrNull(r['story_ky']),
    startPrice: _int(r['start_price']),
    step: _int(r['step']),
    // Продление «в последние минуты» сервер делает сам — ends_at уже новый.
    endsAt: _time(r['ends_at']),
    fundraiserId: r['fundraiser_id'] as String?,
    paid: status == 'paid',
    closedEarly: r['closed_early'] == true || (status != 'active'),
    bids: [
      for (final b in sorted)
        Bid(
          _str(b['bidder']),
          _int(b['amount']),
          _time(b['created_at']),
          mine: b['mine'] == true,
        ),
    ],
  );
}

ItemOffer itemOfferFrom(Json r, String? me) => ItemOffer(
  id: r['id'] as String,
  donor: _str((r['profiles'] as Map?)?['name']),
  kind: itemKindOf(r['kind']),
  description: _str(r['description']),
  condition: r['condition'] == 'new'
      ? ItemCondition.newItem
      : ItemCondition.used,
  delivery: r['delivery'] == 'pickup'
      ? ItemDelivery.pickup
      : ItemDelivery.dropOff,
  fundraiserId: r['fundraiser_id'] as String?,
  photos: _list(r['attachments']).length,
  state: OfferState.values.firstWhere(
    (s) => s.name == r['state'],
    orElse: () => OfferState.pending,
  ),
  value: _int(r['value']),
  mine: me != null && r['user_id'] == me,
);

Skill skillOf(Object? v) =>
    Skill.values.firstWhere((s) => s.name == v, orElse: () => Skill.other);

ServiceOffer serviceOfferFrom(Json r) => ServiceOffer(
  r['id'] as String,
  _str((r['profiles'] as Map?)?['name']),
  skillOf(r['skill']),
  _str(r['text']),
  _int(r['hours']),
);

Complaint complaintFrom(Json r) => Complaint(
  id: r['id'] as String,
  fundraiserId: r['fundraiser_id'] as String,
  reason: complaintReasonOf(r['reason']),
  comment: _str(r['comment']),
  from: _str((r['profiles'] as Map?)?['name']),
  resolved: r['resolved'] == true,
);

/// Строка admin_report → приход или расход.
Object reportRowFrom(Json r) {
  final at = _time(r['at']);
  if (r['op'] == 'in') {
    return Income(
      at,
      _str(r['title']),
      _int(r['amount']),
      incomeMethodOf(r['method']),
      fundraiserId: r['fundraiser_id'] as String?,
    );
  }
  return Expense(
    at,
    expenseKindOf(r['method']),
    _int(r['amount']),
    _str(r['note']),
    fundraiserId: r['fundraiser_id'] as String?,
    addedBy: _str(r['by_name']).isEmpty ? '—' : _str(r['by_name']),
  );
}

RatingEntry ratingFrom(Json r) => RatingEntry(
  _str(r['name']),
  _int(r['value']),
  genderOf(r['gender']),
  status: statusOf(r['status']),
  mine: r['is_me'] == true,
);

/// Ответ `me()` → профиль.
UserProfile profileFrom(Json r, PublicUrl url) => UserProfile(
  id: r['id'] as String?,
  phone: formatPhone(r['phone'] as String?),
  name: _str(r['name']),
  nickname: _strOrNull(r['nickname']),
  city: _str(r['city']),
  gender: genderOf(r['gender']),
  about: _str(r['about']),
  avatarUrl: r['avatar_path'] == null ? null : url(r['avatar_path'] as String),
  inn: _str(r['inn']),
  contactPerson: _str(r['contact_person']),
  isDonor: r['is_donor'] != false,
  isVolunteer: r['is_volunteer'] == true,
  isNeedy: r['is_needy'] == true,
  showName: r['show_name'] != false,
);

Donation donationFrom(Json r) {
  final f = r['fundraisers'] as Map?;
  final method = switch (r['method']) {
    'receipt' => 'Чек',
    'items' => 'Вещи',
    'auction' => 'Аукцион',
    'monthly' => 'Ежемесячно',
    'cash' => 'Наличные',
    _ => 'ELQR',
  };
  return Donation(
    f == null ? 'Фонд «Беш Ташта»' : _str(f['title']),
    method,
    _int(r['amount']),
    r['status'] == 'confirmed' ? DonationState.counted : DonationState.pending,
  );
}

ApplicationState applicationStateOf(Object? v) => switch (v) {
  'need_info' => ApplicationState.needInfo,
  'approved' => ApplicationState.approved,
  'rejected' => ApplicationState.rejected,
  _ => ApplicationState.pending,
};

SubmittedApplication applicationFrom(Json r) {
  final files = _list(r['attachments']);
  int count(String k) => files.where((a) => a['kind'] == k).length;
  return SubmittedApplication(
    id: r['id'] as String?,
    name: _str(r['full_name']),
    photos: count('photo'),
    videos: count('video'),
    docs: count('doc'),
    state: applicationStateOf(r['status']),
    note: _str(r['admin_note']),
    fundraiserId: r['fundraiser_id'] as String?,
  );
}

AdminDash dashFrom(Json r) {
  final monthly = _list(r['monthly']);
  return AdminDash(
    collectedMonth: _int(r['collected_month']),
    collectedPrevMonth: _int(r['collected_prev_month']),
    collectedTotal: _int(r['collected_total']),
    activeFundraisers: _int(r['active_fundraisers']),
    closedFundraisers: _int(r['closed_fundraisers']),
    onlineShare: _int(r['online_share_month']),
    newMembers: _int(r['new_users_month']),
    monthly: [for (final m in monthly) _int(m['income'])],
    monthLabels: [for (final m in monthly) _str(m['month']).split('-').last],
  );
}

FundReport fundReportFrom(Json r) => FundReport(
  _str(r['title']),
  r['status'] == 'active',
  _int(r['goal']),
  _int(r['collected']),
  _int(r['paid_out']),
  _int(r['donors_count']),
);
