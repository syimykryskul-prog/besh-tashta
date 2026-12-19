import 'package:flutter/foundation.dart';

import 'mock_data.dart';
import 'models.dart';

/// Данные, которые показывают экраны.
///
/// В демо-режиме заполняются из mock_data.dart, и методы ниже меняют их
/// прямо в памяти (так работают прототип и тесты). С сервером их
/// заполняет lib/data/backend/remote.dart, а экраны вызывают действия
/// через lib/data/repo.dart: деньги, статусы и счётчики считает сервер.
class Store {
  static final ValueNotifier<List<Fundraiser>> fundraisers = ValueNotifier(
    List.of(MockData.fundraisers),
  );

  static final ValueNotifier<List<NewsItem>> news = ValueNotifier(
    List.of(MockData.news),
  );

  static final ValueNotifier<List<AppNotification>> notifications =
      ValueNotifier(List.of(MockData.notifications));

  static final ValueNotifier<int> unread = ValueNotifier(2);

  /// Засчитанные пожертвования текущего пользователя, сом.
  static final ValueNotifier<int> donated = ValueNotifier(3500);

  /// Потрачено Беш Ташта у партнёров.
  static final ValueNotifier<int> spent = ValueNotifier(0);

  static final ValueNotifier<List<AdminAccess>> admins = ValueNotifier(
    List.of(MockData.admins),
  );

  /// Цифры на главной: благотворители, волонтёры, нуждающиеся.
  static final ValueNotifier<PublicStats> stats = ValueNotifier(_mockStats);
  static const _mockStats = PublicStats(
    MockData.donorsCount,
    MockData.volunteersCount,
    MockData.needyCount,
  );

  static final ValueNotifier<List<Partner>> partners = ValueNotifier(
    List.of(MockData.partners),
  );
  static final ValueNotifier<List<DropPoint>> dropPoints = ValueNotifier(
    List.of(MockData.dropPoints),
  );

  /// Рейтинг: благотворители и волонтёры, за месяц и за всё время.
  static final ValueNotifier<List<RatingEntry>> donorsMonth = ValueNotifier(
    MockData.donorsMonth,
  );
  static final ValueNotifier<List<RatingEntry>> donorsAll = ValueNotifier(
    MockData.donorsAll,
  );
  static final ValueNotifier<List<RatingEntry>> volunteersMonth =
      ValueNotifier(MockData.volunteersMonth);
  static final ValueNotifier<List<RatingEntry>> volunteersAll = ValueNotifier(
    MockData.volunteersAll,
  );

  /// Мои пожертвования (кабинет).
  static final ValueNotifier<List<Donation>> myDonations = ValueNotifier(
    MockData.myDonations,
  );

  /// Кабинет администратора: очередь проверки, сводка, отчёты по сборам,
  /// пользователи (имя, телефон).
  static final ValueNotifier<List<ReviewItem>> reviewQueue = ValueNotifier(
    MockData.reviewQueue,
  );
  static final ValueNotifier<AdminDash> dash = ValueNotifier(_mockDash);
  static const _mockDash = AdminDash(
    collectedMonth: 486200,
    collectedPrevMonth: 412000,
    collectedTotal: 3140000,
    activeFundraisers: 12,
    closedFundraisers: 57,
    onlineShare: 74,
    newMembers: 38,
    monthly: MockData.monthly,
    monthLabels: ['07', '08', '09', '10', '11', '12'],
  );
  static final ValueNotifier<List<FundReport>> fundReports = ValueNotifier(
    MockData.reports,
  );
  static final ValueNotifier<List<(String, String)>> users = ValueNotifier(
    MockData.users,
  );

  /// Вещи, которые предложили благотворители.
  static final ValueNotifier<List<ItemOffer>> itemOffers = ValueNotifier(
    List.of(MockData.itemOffers),
  );

  /// Предложения помощи делом.
  static final ValueNotifier<List<ServiceOffer>> serviceOffers = ValueNotifier(
    List.of(MockData.serviceOffers),
  );

  /// Жалобы на сборы.
  static final ValueNotifier<List<Complaint>> complaints = ValueNotifier(
    List.of(MockData.complaints),
  );

  /// Удалённые сборы (по жалобам). Их деньги переданы в фонд.
  static final ValueNotifier<List<Fundraiser>> removed = ValueNotifier([]);

  /// Деньги удалённых сборов, переданные в общий фонд.
  static final ValueNotifier<int> movedToFund = ValueNotifier(0);

  /// На какие сборы текущий пользователь уже пожаловался (1 жалоба на сбор).
  static final Set<String> myComplaints = {};

  /// Предупреждения и блокировки: ключ — цифры номера телефона.
  static final ValueNotifier<Map<String, Moderation>> moderation =
      ValueNotifier({'996777555666': const Moderation(warnings: 1)});

  static String _digits(String phone) => phone.replaceAll(RegExp(r'\D'), '');

  static Moderation moderationOf(String phone) =>
      moderation.value[_digits(phone)] ?? const Moderation();

  static bool isBlocked(String? phone) =>
      phone != null && moderationOf(phone).blocked;

  /// Предупреждение. Возвращает число предупреждений.
  static int warnUser(String phone, {String reason = '', bool isMe = false}) {
    final m = moderationOf(phone);
    final n = (m.warnings + 1).clamp(0, maxWarnings);
    moderation.value = {
      ...moderation.value,
      _digits(phone): Moderation(warnings: n, blocked: m.blocked),
    };
    if (isMe) {
      notify(
        AppNotification(
          NotificationKind.application,
          'Предупреждение от фонда ($n из $maxWarnings)',
          reason.isEmpty
              ? 'Пожалуйста, соблюдайте правила. После $maxWarnings предупреждений аккаунт блокируется.'
              : '$reason. После $maxWarnings предупреждений аккаунт блокируется.',
          DateTime.now(),
          titleKy: 'Фонддон эскертүү ($n/$maxWarnings)',
          textKy:
              '${reason.isEmpty ? 'Эрежелерди сактаңыз' : reason}. '
              '$maxWarnings эскертүүдөн кийин аккаунт бөгөттөлөт.',
        ),
      );
    }
    return n;
  }

  static void blockUser(String phone) {
    final m = moderationOf(phone);
    moderation.value = {
      ...moderation.value,
      _digits(phone): Moderation(warnings: m.warnings, blocked: true),
    };
  }

  /// Разблокировать и обнулить предупреждения.
  static void unblockUser(String phone) {
    moderation.value = {
      ...moderation.value,
      _digits(phone): const Moderation(),
    };
  }

  /// Поступления и расходы (для отчётов по дням и Excel).
  static final ValueNotifier<List<Income>> incomes = ValueNotifier(
    MockData.incomes(),
  );
  static final ValueNotifier<List<Expense>> expenses = ValueNotifier(
    MockData.expenses(),
  );

  static void _income(Income i) => incomes.value = [i, ...incomes.value];

  /// Администратор добавляет расход (выплата по сбору или прочий расход).
  static void addExpense(Expense e) {
    expenses.value = [e, ...expenses.value]
      ..sort((a, b) => b.time.compareTo(a.time));
  }

  /// Последняя сумма помощи — подставляется сразу (помощь в 2 нажатия).
  static final ValueNotifier<int> lastAmount = ValueNotifier(1000);

  /// Комментарии к сборам.
  static final ValueNotifier<Map<String, List<FundComment>>> comments =
      ValueNotifier(MockData.comments());

  static void addComment(String fundId, String author, String text) {
    final list = comments.value[fundId] ?? const [];
    comments.value = {
      ...comments.value,
      fundId: [FundComment(author, text, DateTime.now(), mine: true), ...list],
    };
  }

  /// Удалить комментарий (администратор или автор).
  static void deleteComment(String fundId, FundComment c) {
    comments.value = {
      ...comments.value,
      fundId: [
        for (final x in comments.value[fundId] ?? const <FundComment>[])
          if (!identical(x, c)) x,
      ],
    };
  }

  /// Благотворительный аукцион.
  static final ValueNotifier<List<AuctionLot>> auctions = ValueNotifier(
    MockData.auctions(),
  );

  /// Ежемесячная подписка текущего пользователя, сом (null — нет).
  static final ValueNotifier<int?> subscription = ValueNotifier(null);

  /// День месяца (1–28), когда напоминать о ежемесячной помощи.
  static final ValueNotifier<int> subscriptionDay = ValueNotifier(10);

  /// Включить ежемесячную помощь. В приложении напоминание придёт
  /// push-уведомлением в выбранный день (по расписанию на сервере).
  static void subscribe(int amount, int day, {DateTime? now}) {
    subscription.value = amount;
    subscriptionDay.value = day;
    remindIfDue(now ?? DateTime.now());
  }

  /// Напоминание в день ежемесячной помощи.
  static void remindIfDue(DateTime now) {
    final amount = subscription.value;
    if (amount == null || now.day != subscriptionDay.value) return;
    notify(
      AppNotification(
        NotificationKind.thanks,
        'Сегодня день вашей ежемесячной помощи',
        'Пожертвуйте $amount сом фонду «Беш Ташта». Спасибо, что вы с нами!',
        now,
        titleKy: 'Бүгүн ай сайынкы жардамыңыздын күнү',
        textKy:
            '«Беш Ташта» фондуна $amount сом жардам бериңиз. '
            'Биз менен болгонуңузга рахмат!',
      ),
    );
  }

  /// Баланс: 100 сом = 1 Беш Ташта, минус потраченные.
  static int get beshTashta => beshTashtaFor(donated.value) - spent.value;

  /// Сервер: убрать тестовые данные до первой загрузки.
  static void clearForServer() {
    fundraisers.value = [];
    news.value = [];
    admins.value = [];
    stats.value = const PublicStats(0, 0, 0);
    partners.value = [];
    dropPoints.value = [];
    donorsMonth.value = [];
    donorsAll.value = [];
    volunteersMonth.value = [];
    volunteersAll.value = [];
    auctions.value = [];
    comments.value = {};
    clearPersonal();
    clearStaff();
  }

  /// Сервер: выйти — убрать всё личное.
  static void clearPersonal() {
    notifications.value = [];
    unread.value = 0;
    donated.value = 0;
    spent.value = 0;
    lastAmount.value = 1000;
    subscription.value = null;
    subscriptionDay.value = 10;
    myComplaints.clear();
    myDonations.value = [];
    moderation.value = {};
    itemOffers.value = [];
    serviceOffers.value = [];
  }

  /// Сервер: данные кабинета администратора.
  static void clearStaff() {
    reviewQueue.value = [];
    fundReports.value = [];
    users.value = [];
    complaints.value = [];
    removed.value = [];
    movedToFund.value = 0;
    incomes.value = [];
    expenses.value = [];
  }

  static void reset() {
    stats.value = _mockStats;
    partners.value = List.of(MockData.partners);
    dropPoints.value = List.of(MockData.dropPoints);
    donorsMonth.value = MockData.donorsMonth;
    donorsAll.value = MockData.donorsAll;
    volunteersMonth.value = MockData.volunteersMonth;
    volunteersAll.value = MockData.volunteersAll;
    myDonations.value = MockData.myDonations;
    reviewQueue.value = MockData.reviewQueue;
    dash.value = _mockDash;
    fundReports.value = MockData.reports;
    users.value = MockData.users;
    fundraisers.value = List.of(MockData.fundraisers);
    news.value = List.of(MockData.news);
    notifications.value = List.of(MockData.notifications);
    unread.value = 2;
    donated.value = 3500;
    spent.value = 0;
    admins.value = List.of(MockData.admins);
    itemOffers.value = List.of(MockData.itemOffers);
    serviceOffers.value = List.of(MockData.serviceOffers);
    subscription.value = null;
    subscriptionDay.value = 10;
    complaints.value = List.of(MockData.complaints);
    removed.value = [];
    movedToFund.value = 0;
    myComplaints.clear();
    auctions.value = MockData.auctions();
    comments.value = MockData.comments();
    lastAmount.value = 1000;
    incomes.value = MockData.incomes();
    expenses.value = MockData.expenses();
    moderation.value = {'996777555666': const Moderation(warnings: 1)};
  }

  static void notify(AppNotification n) {
    notifications.value = [n, ...notifications.value];
    unread.value = unread.value + 1;
  }

  /// Пожертвование через ELQR: сумма засчитывается сразу.
  /// Если собрана вся сумма — сбор автоматически становится закрытым.
  static void donate(
    String fundraiserId,
    int amount,
    String thanksText, [
    String? thanksKy,
    bool anonymous = false,
  ]) {
    lastAmount.value = amount;
    fundraisers.value = [
      for (final f in fundraisers.value)
        if (f.id == fundraiserId)
          f.copyWith(collected: f.collected + amount, donors: f.donors + 1)
        else
          f,
    ];
    donated.value = donated.value + amount;
    _income(
      Income(
        DateTime.now(),
        anonymous ? 'Аноним' : 'Вы',
        amount,
        IncomeMethod.elqr,
        fundraiserId: fundraiserId,
      ),
    );
    notify(
      AppNotification(
        NotificationKind.thanks,
        'Рахмат!',
        thanksText,
        DateTime.now(),
        textKy: thanksKy,
      ),
    );
  }

  /// Ставка на лот. Только зарегистрированные; не меньше [AuctionLot.minNext].
  static BidResult placeBid(
    String lotId,
    int amount,
    String? name, {
    DateTime? now,
    bool blocked = false,
  }) {
    if (name == null) return BidResult.signIn;
    if (blocked) return BidResult.blocked;
    final t = now ?? DateTime.now();
    final lot = auctions.value.firstWhere((a) => a.id == lotId);
    if (lot.isEnded(t)) return BidResult.ended;
    if (amount < lot.minNext) return BidResult.tooLow;
    // В настоящем приложении прошлому лидеру придёт push «Вашу ставку перебили».
    _replaceLot(
      lot.copyWith(bids: [...lot.bids, Bid(name, amount, t, mine: true)]),
    );
    return BidResult.ok;
  }

  /// Администратор выставляет лот — все получают уведомление.
  static void addAuction(AuctionLot lot) {
    auctions.value = [lot, ...auctions.value];
    notify(
      AppNotification(
        NotificationKind.auction,
        'Новый лот на аукционе',
        '«${lot.title}» — от ${lot.owner}. Все деньги пойдут на благотворительность.',
        DateTime.now(),
        titleKy: 'Аукциондо жаңы лот',
        textKy:
            '«${lot.titleFor('ky')}» — ${lot.ownerFor('ky')}. '
            'Бардык акча кайрымдуулукка кетет.',
      ),
    );
  }

  /// Администратор завершает торги досрочно. Победителю — уведомление.
  static void finishAuction(String lotId) {
    final lot = auctions.value.firstWhere((a) => a.id == lotId);
    _replaceLot(lot.copyWith(closedEarly: true));
    final w = lot.leader;
    if (w != null && w.mine) {
      notify(
        AppNotification(
          NotificationKind.auction,
          'Вы выиграли аукцион!',
          '«${lot.title}» — ваш за ${w.amount} сом. Оплатите через ELQR, '
              'и деньги пойдут на благотворительность.',
          DateTime.now(),
          titleKy: 'Сиз аукциондо уттуңуз!',
          textKy:
              '«${lot.titleFor('ky')}» — ${w.amount} сомго сиздики. '
              'ELQR аркылуу төлөңүз, акча кайрымдуулукка кетет.',
        ),
      );
    }
  }

  /// Победитель оплатил лот: сумма идёт в сбор/фонд, в рейтинг и в лепёшки.
  static void payAuction(String lotId) {
    final lot = auctions.value.firstWhere((a) => a.id == lotId);
    if (lot.paid) return;
    _replaceLot(lot.copyWith(paid: true));
    final amount = lot.current;
    _income(
      Income(
        DateTime.now(),
        lot.leader?.name ?? '—',
        amount,
        IncomeMethod.auction,
        fundraiserId: lot.fundraiserId,
      ),
    );
    if (lot.fundraiserId != null) {
      fundraisers.value = [
        for (final f in fundraisers.value)
          if (f.id == lot.fundraiserId)
            f.copyWith(collected: f.collected + amount, donors: f.donors + 1)
          else
            f,
      ];
    }
    donated.value = donated.value + amount;
  }

  static void _replaceLot(AuctionLot lot) {
    auctions.value = [
      for (final a in auctions.value)
        if (a.id == lot.id) lot else a,
    ];
  }

  static void closeFundraiser(String id) {
    fundraisers.value = [
      for (final f in fundraisers.value)
        if (f.id == id) f.copyWith(closedByAdmin: true) else f,
    ];
  }

  static void addFundraiser(Fundraiser f) {
    fundraisers.value = [f, ...fundraisers.value];
    notify(
      AppNotification(
        NotificationKind.fundraiser,
        'Новый сбор: ${f.name}',
        f.story,
        DateTime.now(),
        titleKy: 'Жаңы чогултуу: ${f.name}',
      ),
    );
  }

  static void addNews(NewsItem n) {
    news.value = [n, ...news.value];
    notify(
      AppNotification(NotificationKind.news, n.title, n.text, DateTime.now()),
    );
  }

  static bool redeem(Partner p) {
    if (beshTashta < p.cost) return false;
    spent.value = spent.value + p.cost;
    return true;
  }

  static void offerItem(ItemOffer o) {
    itemOffers.value = [o, ...itemOffers.value];
  }

  static void _updateItem(String id, ItemOffer Function(ItemOffer) f) {
    itemOffers.value = [
      for (final o in itemOffers.value)
        if (o.id == id) f(o) else o,
    ];
  }

  /// Админ принял вещь и оценил её. Оценка идёт в рейтинг и в лепёшки.
  static void acceptItem(String id, int value) {
    final o = itemOffers.value.firstWhere((o) => o.id == id);
    _updateItem(
      id,
      (o) => o.copyWith(state: OfferState.accepted, value: value),
    );
    _income(
      Income(
        DateTime.now(),
        o.donor,
        value,
        IncomeMethod.items,
        fundraiserId: o.fundraiserId,
      ),
    );
    if (o.mine) {
      donated.value = donated.value + value;
      notify(
        AppNotification(
          NotificationKind.thanks,
          'Рахмат! Вещь принята',
          'Фонд принял: ${o.description}. Оценка $value сом засчитана в рейтинг, '
              '+${beshTashtaFor(value)} ${lepeshkaWord(beshTashtaFor(value))}.',
          DateTime.now(),
          titleKy: 'Рахмат! Буюм кабыл алынды',
          textKy:
              'Фонд кабыл алды: ${o.description}. $value сом баасы рейтингге '
              'кошулду, +${beshTashtaFor(value)} нан.',
        ),
      );
    }
  }

  static void deliverItem(String id) =>
      _updateItem(id, (o) => o.copyWith(state: OfferState.delivered));

  static void rejectItem(String id) =>
      _updateItem(id, (o) => o.copyWith(state: OfferState.rejected));

  static void offerService(ServiceOffer s) {
    serviceOffers.value = [s, ...serviceOffers.value];
  }

  static void addReport(String fundraiserId, ReportEntry e) {
    fundraisers.value = [
      for (final f in fundraisers.value)
        if (f.id == fundraiserId) f.copyWith(report: [...f.report, e]) else f,
    ];
  }

  /// Жалоба: +1 к счётчику сбора. Больше 1000 — сбор удаляется сам.
  /// Возвращает false, если пользователь уже жаловался на этот сбор.
  static bool addComplaint(Complaint c) {
    if (!myComplaints.add(c.fundraiserId)) return false;
    complaints.value = [c, ...complaints.value];
    Fundraiser? f;
    fundraisers.value = [
      for (final x in fundraisers.value)
        if (x.id == c.fundraiserId)
          f = x.copyWith(complaints: x.complaints + 1)
        else
          x,
    ];
    if (f != null && f.complaints > complaintsAutoRemoveThreshold) {
      removeFundraiser(f.id, auto: true);
    }
    return true;
  }

  /// Удалить сбор: он пропадает из списков, собранные деньги идут в фонд.
  static void removeFundraiser(String id, {bool auto = false}) {
    final f = fundraisers.value.firstWhere((f) => f.id == id);
    fundraisers.value = [
      for (final x in fundraisers.value)
        if (x.id != id) x,
    ];
    removed.value = [f.copyWith(removedAuto: auto), ...removed.value];
    movedToFund.value = movedToFund.value + f.collected;
    complaints.value = [
      for (final c in complaints.value)
        if (c.fundraiserId == id) _resolved(c) else c,
    ];
  }

  /// Админ проверил: всё в порядке — счётчик жалоб обнуляется.
  static void clearComplaints(String fundraiserId) {
    fundraisers.value = [
      for (final x in fundraisers.value)
        if (x.id == fundraiserId) x.copyWith(complaints: 0) else x,
    ];
    complaints.value = [
      for (final c in complaints.value)
        if (c.fundraiserId == fundraiserId) _resolved(c) else c,
    ];
  }

  static Complaint _resolved(Complaint c) => Complaint(
    id: c.id,
    fundraiserId: c.fundraiserId,
    reason: c.reason,
    comment: c.comment,
    from: c.from,
    resolved: true,
  );
}
