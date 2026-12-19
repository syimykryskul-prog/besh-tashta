// Модели приложения. В демо-режиме их заполняет mock_data.dart,
// с сервером — lib/data/backend/mappers.dart.

/// Статус участника: Красавчик/Красавица → Сейтек → Семетей → Манас.
enum Status { krasavchik, seitek, semetei, manas }

/// Кто участник: мужчина, женщина или компания.
/// Первый статус: мужчинам «Красавчик», женщинам «Красавица».
enum Gender { male, female, company }

/// Сколько «Беш Ташта» даёт сумма: 100 сом = 1 Беш Ташта.
int beshTashtaFor(int som) => som ~/ 100;

/// Статус благотворителя по общей сумме пожертвований (сом).
Status donorStatus(int totalSom) {
  if (totalSom > 1000000) return Status.manas;
  if (totalSom > 200000) return Status.semetei;
  if (totalSom > 50000) return Status.seitek;
  return Status.krasavchik;
}

/// Статус волонтёра по числу проектов.
Status volunteerStatus(int projects) {
  if (projects > 200) return Status.manas;
  if (projects > 50) return Status.semetei;
  if (projects > 10) return Status.seitek;
  return Status.krasavchik;
}

enum Category { treatment, housing, food, study }

class Fundraiser {
  const Fundraiser({
    required this.id,
    required this.name,
    required this.city,
    required this.category,
    required this.collected,
    required this.goal,
    required this.donors,
    required this.story,
    this.urgent = false,
    this.closedByAdmin = false,
    this.needs = const [],
    this.report = const [],
    this.complaints = 0,
    this.removedAuto = false,
    this.budget = const [],
    this.postedDaysAgo = 0,
    this.coverUrl,
    this.nameKy,
    this.storyKy,
  });

  /// Обложка сбора (с сервера). null — рисуется картинка по категории.
  final String? coverUrl;

  /// Название и история на кыргызском (если фонд заполнил).
  final String? nameKy;
  final String? storyKy;

  String nameFor(String lang) => lang == 'ky' ? nameKy ?? name : name;
  String storyFor(String lang) => lang == 'ky' ? storyKy ?? story : story;

  /// Смета: на что пойдут деньги.
  final List<BudgetLine> budget;

  /// Сколько дней назад опубликован (для сортировки «Новые»).
  final int postedDaysAgo;

  final String id;
  final String name;
  final String city;
  final Category category;
  final int collected;
  final int goal;
  final int donors;
  final String story;
  final bool urgent;

  /// Администратор закрыл сбор вручную.
  final bool closedByAdmin;

  /// Сколько жалоб (от разных пользователей).
  /// Больше 100 — проверка администратором, больше 1000 — автоудаление.
  final int complaints;

  /// Удалён автоматически (больше 1000 жалоб).
  final bool removedAuto;

  /// Какие вещи нужны (кроме денег).
  final List<ItemKind> needs;

  /// Отчёт фонда: на что потрачены деньги (с фото и чеками).
  final List<ReportEntry> report;

  /// Закрыт: вся сумма собрана или закрыт администратором.
  /// Такие сборы автоматически попадают во вкладку «Закрытые».
  bool get isClosed => closedByAdmin || collected >= goal;

  double get progress => goal == 0 ? 0 : (collected / goal).clamp(0, 1);

  Fundraiser copyWith({
    int? collected,
    int? donors,
    bool? closedByAdmin,
    List<ReportEntry>? report,
    int? complaints,
    bool? removedAuto,
  }) => Fundraiser(
    id: id,
    name: name,
    city: city,
    category: category,
    collected: collected ?? this.collected,
    goal: goal,
    donors: donors ?? this.donors,
    story: story,
    urgent: urgent,
    closedByAdmin: closedByAdmin ?? this.closedByAdmin,
    needs: needs,
    report: report ?? this.report,
    complaints: complaints ?? this.complaints,
    removedAuto: removedAuto ?? this.removedAuto,
    budget: budget,
    postedDaysAgo: postedDaysAgo,
    coverUrl: coverUrl,
    nameKy: nameKy,
    storyKy: storyKy,
  );
}

/// Строка сметы сбора.
class BudgetLine {
  const BudgetLine(this.title, this.amount);
  final String title;
  final int amount;
}

/// Комментарий к сбору.
class FundComment {
  const FundComment(
    this.author,
    this.text,
    this.time, {
    this.mine = false,
    this.id,
  });

  /// id на сервере (null в демо-режиме).
  final String? id;
  final String author;
  final String text;
  final DateTime time;
  final bool mine;
}

/// «Сейчас помогают» с сервера: id сбора → открытые QR.
/// null — демо-режим (число придумывается).
Map<String, int>? liveHelpingNow;

/// «Сейчас помогают»: с сервером — открытые оплаты по сбору, в демо —
/// правдоподобное число, меняется каждые несколько минут.
int helpingNow(Fundraiser f, DateTime now) {
  if (f.isClosed) return 0;
  final live = liveHelpingNow;
  if (live != null) return live[f.id] ?? 0;
  final seed = f.id.codeUnits.fold<int>(0, (s, c) => s + c) + now.minute ~/ 5;
  return 2 + (seed * 37) % (f.urgent ? 24 : 9);
}

class RatingEntry {
  const RatingEntry(
    this.name,
    this.value,
    this.gender, {
    this.status,
    this.mine = false,
  });
  final String name;

  /// Статус с сервера (в демо считается по сумме).
  final Status? status;

  /// Это текущий пользователь.
  final bool mine;

  /// Сумма в сомах (благотворители) или число проектов (волонтёры).
  final int value;
  final Gender gender;
}

enum NotificationKind { thanks, fundraiser, news, application, auction }

class AppNotification {
  const AppNotification(
    this.kind,
    this.title,
    this.text,
    this.time, {
    this.titleKy,
    this.textKy,
    this.id,
    this.data = const {},
  });

  /// id на сервере (null в демо-режиме).
  final String? id;

  /// Куда вести по нажатию: {"fundraiser_id": ...}, {"lot_id": ...}.
  final Map<String, dynamic> data;
  final NotificationKind kind;
  final String title;
  final String text;
  final DateTime time;

  /// Тексты на кыргызском (если есть).
  final String? titleKy;
  final String? textKy;

  String titleFor(String lang) => lang == 'ky' ? titleKy ?? title : title;
  String textFor(String lang) => lang == 'ky' ? textKy ?? text : text;
}

/// Жалоба на сбор.
/// Пороги жалоб.
const complaintsReviewThreshold = 100;
const complaintsAutoRemoveThreshold = 1000;

enum ComplaintReason { fraud, falseInfo, alreadyHelped, other }

class Complaint {
  const Complaint({
    required this.id,
    required this.fundraiserId,
    required this.reason,
    required this.comment,
    required this.from,
    this.resolved = false,
  });
  final String id;
  final String fundraiserId;
  final ComplaintReason reason;
  final String comment;
  final String from;
  final bool resolved;
}

class Partner {
  const Partner(this.id, this.name, this.kind, this.offer, this.cost);
  final String id;
  final String name;

  /// Вид деятельности: кафе, аптека и т.п.
  final String kind;

  /// Что получает участник, например «Скидка 10%».
  final String offer;

  /// Сколько Беш Ташта стоит скидка.
  final int cost;
}

enum AdminRole { owner, editor, viewer }

class AdminAccess {
  const AdminAccess(this.name, this.phone, this.role, {this.userId});

  /// id пользователя на сервере (null в демо-режиме).
  final String? userId;
  final String name;
  final String phone;
  final AdminRole role;
}

class NewsItem {
  const NewsItem(this.date, this.title, this.text, {this.titleKy, this.textKy});
  final String? titleKy;
  final String? textKy;
  String titleFor(String lang) => lang == 'ky' ? titleKy ?? title : title;
  String textFor(String lang) => lang == 'ky' ? textKy ?? text : text;
  final DateTime date;
  final String title;
  final String text;
}

enum DonationState { counted, pending }

class Donation {
  const Donation(this.target, this.method, this.amount, this.state);
  final String target;
  final String method;
  final int amount;
  final DonationState state;
}

enum ReviewKind { request, details, receipt, volunteer }

class ReviewItem {
  const ReviewItem(
    this.id,
    this.kind,
    this.title,
    this.sub,
    this.note, {
    this.photos = 0,
    this.videos = 0,
    this.docs = 0,
  });
  final String id;
  final ReviewKind kind;
  final String title;
  final String sub;
  final String note;

  /// Вложения заявки: фото, видеообращения, документы.
  final int photos;
  final int videos;
  final int docs;

  bool get hasEvidence => photos + videos + docs > 0;
}

class FundReport {
  const FundReport(
    this.name,
    this.open,
    this.goal,
    this.collected,
    this.paidOut,
    this.donors,
  );
  final String name;
  final bool open;
  final int goal;
  final int collected;
  final int paidOut;
  final int donors;
}

/// Строка отчёта по сбору.
class ReportEntry {
  const ReportEntry(this.text, this.amount, this.photos, {this.videos = 0});
  final String text;
  final int amount;

  /// Сколько видео приложено.
  final int videos;

  /// Сколько фото и чеков приложено.
  final int photos;
}

/// Вещи, которые можно пожертвовать.
enum ItemKind { clothes, shoes, food, medicine, school, furniture, tech, other }

enum ItemCondition { newItem, used }

enum ItemDelivery { dropOff, pickup }

enum OfferState { pending, accepted, delivered, rejected }

/// Предложение вещи от благотворителя.
class ItemOffer {
  const ItemOffer({
    required this.id,
    required this.donor,
    required this.kind,
    required this.description,
    required this.condition,
    required this.delivery,
    this.fundraiserId,
    this.photos = 0,
    this.state = OfferState.pending,
    this.value = 0,
    this.mine = false,
  });

  final String id;
  final String donor;
  final ItemKind kind;
  final String description;
  final ItemCondition condition;
  final ItemDelivery delivery;

  /// Для какого сбора; null — фонду, кому нужнее.
  final String? fundraiserId;
  final int photos;
  final OfferState state;

  /// Оценка администратора в сомах: идёт в рейтинг и в лепёшки.
  final int value;

  /// Предложение текущего пользователя.
  final bool mine;

  ItemOffer copyWith({OfferState? state, int? value}) => ItemOffer(
    id: id,
    donor: donor,
    kind: kind,
    description: description,
    condition: condition,
    delivery: delivery,
    fundraiserId: fundraiserId,
    photos: photos,
    state: state ?? this.state,
    value: value ?? this.value,
    mine: mine,
  );
}

/// Помощь делом: врач, юрист, репетитор, водитель.
enum Skill { doctor, lawyer, tutor, driver, other }

class ServiceOffer {
  const ServiceOffer(this.id, this.name, this.skill, this.text, this.hours);
  final String id;
  final String name;
  final Skill skill;
  final String text;

  /// Часов в месяц.
  final int hours;
}

/// Пункт приёма вещей.
class DropPoint {
  const DropPoint(this.name, this.city, this.hours);
  final String name;
  final String city;
  final String hours;
}

/// Русское склонение: 1 лепёшка, 2 лепёшки, 5 лепёшек.
String lepeshkaWord(int n) {
  final m10 = n % 10, m100 = n % 100;
  if (m10 == 1 && m100 != 11) return 'лепёшка';
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'лепёшки';
  return 'лепёшек';
}

/// Ставка на аукционе.
class Bid {
  const Bid(this.name, this.amount, this.time, {this.mine = false});
  final String name;
  final int amount;
  final DateTime time;

  /// Ставка текущего пользователя.
  final bool mine;
}

/// Лот благотворительного аукциона. Выставляет только администратор.
/// Все деньги от продажи идут на благотворительность.
class AuctionLot {
  const AuctionLot({
    required this.id,
    required this.title,
    required this.owner,
    required this.story,
    required this.startPrice,
    required this.step,
    required this.endsAt,
    this.titleKy,
    this.ownerKy,
    this.storyKy,
    this.bids = const [],
    this.fundraiserId,
    this.paid = false,
    this.closedEarly = false,
  });

  final String id;
  final String title;

  /// Чья вещь (известный человек).
  final String owner;
  final String story;
  final String? titleKy;
  final String? ownerKy;
  final String? storyKy;
  final int startPrice;

  /// Минимальный шаг ставки, сом.
  final int step;
  final DateTime endsAt;

  /// Ставки по порядку: последняя — самая большая.
  final List<Bid> bids;

  /// Куда пойдут деньги: сбор или (null) общий фонд.
  final String? fundraiserId;

  /// Победитель оплатил.
  final bool paid;

  /// Администратор завершил раньше срока.
  final bool closedEarly;

  String titleFor(String lang) => lang == 'ky' ? titleKy ?? title : title;
  String ownerFor(String lang) => lang == 'ky' ? ownerKy ?? owner : owner;
  String storyFor(String lang) => lang == 'ky' ? storyKy ?? story : story;

  int get current => bids.isEmpty ? startPrice : bids.last.amount;

  /// Минимальная следующая ставка.
  int get minNext => bids.isEmpty ? startPrice : current + step;
  Bid? get leader => bids.isEmpty ? null : bids.last;
  bool isEnded(DateTime now) => closedEarly || !now.isBefore(endsAt);

  AuctionLot copyWith({
    List<Bid>? bids,
    bool? paid,
    bool? closedEarly,
    DateTime? endsAt,
  }) => AuctionLot(
    id: id,
    title: title,
    owner: owner,
    story: story,
    titleKy: titleKy,
    ownerKy: ownerKy,
    storyKy: storyKy,
    startPrice: startPrice,
    step: step,
    endsAt: endsAt ?? this.endsAt,
    bids: bids ?? this.bids,
    fundraiserId: fundraiserId,
    paid: paid ?? this.paid,
    closedEarly: closedEarly ?? this.closedEarly,
  );
}

/// Результат попытки сделать ставку.
enum BidResult { ok, signIn, tooLow, ended, blocked }

/// Модерация пользователя: предупреждения и блокировка.
/// Правило: 2 предупреждения, после них — блокировка.
class Moderation {
  const Moderation({this.warnings = 0, this.blocked = false});
  final int warnings;
  final bool blocked;
}

const maxWarnings = 2;

/// Способ поступления денег.
enum IncomeMethod { elqr, receipt, items, auction, monthly, cash }

/// Поступление (приход) — для отчётов по дням.
class Income {
  const Income(
    this.time,
    this.donor,
    this.amount,
    this.method, {
    this.fundraiserId,
  });
  final DateTime time;
  final String donor;
  final int amount;
  final IncomeMethod method;

  /// null — в общий фонд.
  final String? fundraiserId;
}

/// Вид расхода.
enum ExpenseKind { payout, purchase, transport, rent, salary, bankFee, other }

/// Расход фонда. Выплаты по сборам и прочие расходы добавляет администратор.
class Expense {
  const Expense(
    this.time,
    this.kind,
    this.amount,
    this.note, {
    this.fundraiserId,
    this.addedBy = 'Сыймык Р.',
    this.receipts = 0,
  });
  final DateTime time;
  final ExpenseKind kind;
  final int amount;
  final String note;
  final String? fundraiserId;
  final String addedBy;

  /// Сколько чеков приложено.
  final int receipts;
}

/// Сводка для кабинета администратора.
class AdminDash {
  const AdminDash({
    required this.collectedMonth,
    required this.collectedPrevMonth,
    required this.collectedTotal,
    required this.activeFundraisers,
    required this.closedFundraisers,
    required this.onlineShare,
    required this.newMembers,
    required this.monthly,
    required this.monthLabels,
  });
  final int collectedMonth;
  final int collectedPrevMonth;
  final int collectedTotal;
  final int activeFundraisers;
  final int closedFundraisers;

  /// Доля онлайн-оплат (ELQR, ежемесячно, аукцион) за месяц, %.
  final int onlineShare;
  final int newMembers;

  /// Приход по месяцам (последние 6) и подписи «07», «08»…
  final List<int> monthly;
  final List<String> monthLabels;

  /// Изменение к прошлому месяцу, % (null — в прошлом месяце было 0).
  int? get changePct => collectedPrevMonth == 0
      ? null
      : ((collectedMonth - collectedPrevMonth) * 100 / collectedPrevMonth)
            .round();
}

/// Публичные цифры для главной.
class PublicStats {
  const PublicStats(this.donors, this.volunteers, this.needy);
  final int donors;
  final int volunteers;
  final int needy;
}

/// Заявка нуждающегося на сервере: что с ней сейчас.
enum ApplicationState { pending, needInfo, approved, rejected }
