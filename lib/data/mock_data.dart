import 'models.dart';

/// Пример данных для прототипа (как в макетах). Не настоящие люди.
class MockData {
  static const donorsCount = 1284;
  static const volunteersCount = 356;
  static const needyCount = 142;

  static const fundraisers = <Fundraiser>[
    Fundraiser(
      id: 'aibek',
      name: 'Айбек, 7 лет',
      city: 'Бишкек',
      category: Category.treatment,
      collected: 186000,
      goal: 300000,
      donors: 48,
      urgent: true,
      complaints: 2,
      story:
          'Айбеку нужна операция на сердце. Мама воспитывает троих детей одна. '
          'Сумма на операцию и реабилитацию подтверждена справкой из больницы.',
      budget: [
        BudgetLine('Операция на сердце', 220000),
        BudgetLine('Реабилитация, 3 недели', 60000),
        BudgetLine('Лекарства и анализы', 20000),
      ],
      postedDaysAgo: 1,
    ),
    Fundraiser(
      id: 'toktogulovy',
      name: 'Семья Токтогуловых',
      city: 'Ош',
      category: Category.housing,
      collected: 70000,
      goal: 200000,
      donors: 21,
      urgent: true,
      needs: [ItemKind.clothes, ItemKind.furniture],
      story:
          'Дом семьи пострадал от пожара. Нужны средства на крышу и окна, '
          'чтобы пережить зиму.',
      budget: [
        BudgetLine('Стройматериалы для крыши и стен', 120000),
        BudgetLine('Работа мастеров', 60000),
        BudgetLine('Окна и двери', 20000),
      ],
      postedDaysAgo: 4,
    ),
    Fundraiser(
      id: 'saira',
      name: 'Бабушка Сайра, 78 лет',
      city: 'Нарын',
      category: Category.food,
      collected: 16000,
      goal: 20000,
      donors: 12,
      needs: [ItemKind.food, ItemKind.clothes],
      story: 'Одинокая пенсионерка. Сбор на продукты и уголь на зиму.',
      budget: [
        BudgetLine('Уголь на зиму, 2 тонны', 16000),
        BudgetLine('Доставка', 4000),
      ],
      postedDaysAgo: 2,
    ),
    Fundraiser(
      id: 'eliza',
      name: 'Студентка Элиза',
      city: 'Каракол',
      category: Category.study,
      collected: 9000,
      goal: 45000,
      donors: 6,
      needs: [ItemKind.school, ItemKind.tech],
      complaints: 134,
      story: 'Сирота, учится на медсестру. Сбор на оплату учёбы за семестр.',
      budget: [
        BudgetLine('Оплата учёбы за семестр', 40000),
        BudgetLine('Учебники', 5000),
      ],
      postedDaysAgo: 9,
    ),
    Fundraiser(
      id: 'naryn',
      name: 'Продукты для Нарына',
      city: 'Нарын',
      category: Category.food,
      collected: 152400,
      goal: 150000,
      donors: 96,
      story: 'Продуктовые наборы для 120 семей в сёлах Нарынской области.',
      report: [
        ReportEntry(
          'Куплено 120 продуктовых наборов (мука, масло, сахар, крупы)',
          138000,
          6,
          videos: 2,
        ),
        ReportEntry('Доставка по 9 сёлам', 14400, 3, videos: 1),
      ],
      budget: [
        BudgetLine('120 продуктовых наборов', 138000),
        BudgetLine('Доставка по сёлам', 12000),
      ],
      postedDaysAgo: 20,
    ),
    Fundraiser(
      id: 'nuria',
      name: 'Нурия, 5 лет',
      city: 'Жалал-Абад',
      category: Category.treatment,
      collected: 95000,
      goal: 95000,
      donors: 57,
      story: 'Слуховой аппарат для Нурии. Сумма собрана полностью, аппарат куплен.',
      report: [ReportEntry('Слуховой аппарат и настройка у врача', 95000, 4)],
      budget: [
        BudgetLine('Слуховой аппарат', 85000),
        BudgetLine('Настройка у врача', 10000),
      ],
      postedDaysAgo: 30,
    ),
  ];

  static final notifications = <AppNotification>[
    AppNotification(
      NotificationKind.fundraiser,
      'Новый сбор: Студентка Элиза',
      'Помогите Элизе оплатить учёбу на медсестру.',
      DateTime(2026, 12, 7, 18, 30),
      titleKy: 'Жаңы чогултуу: Студент Элиза',
      textKy: 'Элизага медайымдыкка окуусун төлөөгө жардам бериңиз.',
    ),
    AppNotification(
      NotificationKind.news,
      'Раздали 120 продуктовых наборов в Нарыне',
      'Спасибо всем благотворителям и волонтёрам!',
      DateTime(2026, 12, 5, 12, 0),
      titleKy: 'Нарында 120 азык-түлүк топтому таратылды',
      textKy: 'Бардык кайрымдууларга жана волонтёрлорго рахмат!',
    ),
  ];

  static const partners = <Partner>[
    Partner('coffee', 'Кофейня «Тоо»', 'Кафе', 'Скидка 10% на заказ', 5),
    Partner(
      'pharmacy',
      'Аптека «Дарыгер»',
      'Аптека',
      'Скидка 7% на лекарства',
      8,
    ),
    Partner('books', 'Книжный «Китеп»', 'Книги', 'Скидка 15% на книги', 10),
    Partner('fitness', 'Фитнес-клуб «Күч»', 'Спорт', 'Бесплатное занятие', 20),
    Partner('taxi', 'Такси «Жолдо»', 'Такси', 'Скидка 100 сом на поездку', 3),
  ];

  static const admins = <AdminAccess>[
    AdminAccess('Сыймык Р.', '+996 700 000 001', AdminRole.owner),
    AdminAccess('Айжан К.', '+996 555 123 456', AdminRole.editor),
    AdminAccess('Эльмира (бухгалтер)', '+996 777 654 321', AdminRole.viewer),
  ];

  // Рейтинг благотворителей: сумма в сомах. M — мужчина, F — женщина, C — компания.
  static const donorsMonth = <RatingEntry>[
    RatingEntry('ОсОО «Ала-Тоо Строй»', 150000, Gender.company),
    RatingEntry('Нурлан А.', 85000, Gender.male),
    RatingEntry('Аноним', 60000, Gender.male),
    RatingEntry('Гулзат М.', 42500, Gender.female),
    RatingEntry('Аптека «Дарыгер»', 40000, Gender.company),
    RatingEntry('Тимур К.', 30000, Gender.male),
    RatingEntry('Асель Б.', 21000, Gender.female),
    RatingEntry('Жылдыз Т.', 18000, Gender.female),
    RatingEntry('Кафе «Боорсок»', 15000, Gender.company),
    RatingEntry('Айгерим С.', 9000, Gender.female),
  ];

  static const donorsAll = <RatingEntry>[
    RatingEntry('ОсОО «Ала-Тоо Строй»', 1250000, Gender.company),
    RatingEntry('Нурлан А.', 640000, Gender.male),
    RatingEntry('Аноним', 410000, Gender.male),
    RatingEntry('Жылдыз Т.', 275000, Gender.female),
    RatingEntry('Аптека «Дарыгер»', 230000, Gender.company),
    RatingEntry('Гулзат М.', 198000, Gender.female),
    RatingEntry('Тимур К.', 120000, Gender.male),
    RatingEntry('Асель Б.', 64000, Gender.female),
    RatingEntry('Кафе «Боорсок»', 52000, Gender.company),
    RatingEntry('Айгерим С.', 31000, Gender.female),
  ];

  /// Статус благотворителя по сумме за всё время.
  static Status donorStatusOf(RatingEntry e) => donorStatus(
    donorsAll.firstWhere((a) => a.name == e.name, orElse: () => e).value,
  );

  // Рейтинг волонтёров: число проектов.
  static const volunteersMonth = <RatingEntry>[
    RatingEntry('Бакыт С.', 6, Gender.male),
    RatingEntry('Айпери Ж.', 5, Gender.female),
    RatingEntry('Данияр О.', 4, Gender.male),
    RatingEntry('Мээрим К.', 3, Gender.female),
    RatingEntry('Эрлан Т.', 2, Gender.male),
    RatingEntry('Нуриза А.', 2, Gender.female),
  ];

  static const volunteersAll = <RatingEntry>[
    RatingEntry('Айпери Ж.', 74, Gender.female),
    RatingEntry('Бакыт С.', 61, Gender.male),
    RatingEntry('Канат М.', 45, Gender.male),
    RatingEntry('Данияр О.', 38, Gender.male),
    RatingEntry('Мээрим К.', 27, Gender.female),
    RatingEntry('Нуриза А.', 8, Gender.female),
  ];

  static final news = <NewsItem>[
    NewsItem(
      DateTime(2026, 12, 5),
      'Раздали 120 продуктовых наборов в Нарыне',
      'Спасибо всем благотворителям и 18 волонтёрам, которые помогли собрать и развезти наборы по сёлам.',
    ),
    NewsItem(
      DateTime(2026, 12, 1),
      'Волонтёры отремонтировали дом для семьи из Оша',
      'За два выходных заменили крышу и окна. Семья Токтогуловых встретит зиму в тёплом доме.',
    ),
    NewsItem(
      DateTime(2026, 11, 24),
      'Айбек успешно прошёл первый этап лечения',
      'Благодаря 48 благотворителям собрано 62% суммы. Сбор продолжается.',
    ),
  ];

  static const myDonations = <Donation>[
    Donation('Айбек, 7 лет', 'ELQR', 1000, DonationState.counted),
    Donation('Фонд «Беш Ташта»', 'чек', 2000, DonationState.pending),
    Donation('Бабушка Сайра', 'ELQR', 500, DonationState.counted),
  ];

  static const reviewQueue = <ReviewItem>[
    ReviewItem(
      'r1',
      ReviewKind.request,
      'Айгуль, 41 год',
      'Лечение · Талас',
      'Справка из больницы, паспорт',
      photos: 4,
      videos: 1,
      docs: 2,
    ),
    ReviewItem(
      'r2',
      ReviewKind.request,
      'Семья Абдыкеровых',
      'Жильё · Баткен',
      'Акт о пожаре, фото дома',
      photos: 6,
      videos: 1,
      docs: 3,
    ),
    ReviewItem(
      'd1',
      ReviewKind.details,
      'Айбек, 7 лет',
      'Запрос на реквизиты',
      'Заявка одобрена 2 декабря',
    ),
    ReviewItem(
      'd2',
      ReviewKind.details,
      'Бабушка Сайра',
      'Новые реквизиты',
      'Счёт Элдик Банк, проверить владельца',
    ),
    ReviewItem(
      'c1',
      ReviewKind.receipt,
      'Тимур К. → фонд',
      '5 000 сом',
      'Чек Optima, 7 декабря',
      photos: 1,
    ),
    ReviewItem(
      'c2',
      ReviewKind.receipt,
      'Асель Б. → Айбек',
      '2 000 сом',
      'Чек MBank, 7 декабря',
      photos: 1,
    ),
    ReviewItem(
      'c3',
      ReviewKind.receipt,
      'Сыймык Р. → фонд',
      '2 000 сом',
      'Чек Элдик Банк, 8 декабря',
      photos: 1,
    ),
    ReviewItem(
      'v1',
      ReviewKind.volunteer,
      'Эрлан Т.',
      '«Тёплая зима»',
      'Участие 6 декабря',
    ),
    ReviewItem(
      'v2',
      ReviewKind.volunteer,
      'Мээрим К.',
      '«Тёплая зима»',
      'Участие 6 декабря',
    ),
  ];

  static const reports = <FundReport>[
    FundReport('Айбек, 7 лет', true, 300000, 186000, 120000, 48),
    FundReport('Семья Токтогуловых', true, 200000, 70000, 70000, 21),
    FundReport('Продукты для Нарына', false, 150000, 152400, 152400, 96),
    FundReport('Нурия, 5 лет', false, 95000, 95000, 95000, 57),
  ];

  /// Собрано по месяцам (июль–декабрь), сом.
  static const monthly = <int>[210000, 265000, 240000, 330000, 412000, 486200];

  static const itemOffers = <ItemOffer>[
    ItemOffer(
      id: 'i1',
      donor: 'Гульнара А.',
      kind: ItemKind.clothes,
      description: 'Зимние куртки для детей, 3 шт., размеры 110–128',
      condition: ItemCondition.used,
      delivery: ItemDelivery.pickup,
      fundraiserId: 'toktogulovy',
      photos: 3,
    ),
    ItemOffer(
      id: 'i2',
      donor: 'Тимур Б.',
      kind: ItemKind.tech,
      description: 'Ноутбук, рабочий, 2019 год',
      condition: ItemCondition.used,
      delivery: ItemDelivery.dropOff,
      fundraiserId: 'eliza',
      photos: 2,
    ),
    ItemOffer(
      id: 'i3',
      donor: 'Магазин «Достук»',
      kind: ItemKind.food,
      description: 'Мука 10 мешков по 50 кг',
      condition: ItemCondition.newItem,
      delivery: ItemDelivery.pickup,
      photos: 1,
      state: OfferState.accepted,
      value: 30000,
    ),
  ];

  static const serviceOffers = <ServiceOffer>[
    ServiceOffer(
      's1',
      'Асель К.',
      Skill.doctor,
      'Педиатр, 12 лет опыта. Могу консультировать семьи бесплатно.',
      8,
    ),
    ServiceOffer(
      's2',
      'Бакыт Т.',
      Skill.driver,
      'Есть свой бус, могу возить вещи и продукты по Бишкеку.',
      16,
    ),
    ServiceOffer(
      's3',
      'Нургуль М.',
      Skill.tutor,
      'Учитель английского, занятия для школьников.',
      6,
    ),
  ];

  static const dropPoints = <DropPoint>[
    DropPoint('Пункт фонда №1', 'Бишкек', 'Пн–Сб, 10:00–18:00'),
    DropPoint('Пункт фонда №2', 'Ош', 'Пн–Пт, 10:00–17:00'),
    DropPoint('Пункт фонда №3', 'Каракол', 'Сб, 11:00–16:00'),
  ];

  static const complaints = <Complaint>[
    Complaint(
      id: 'c1',
      fundraiserId: 'eliza',
      reason: ComplaintReason.alreadyHelped,
      comment: 'Кажется, учёбу уже оплатил университет.',
      from: 'Бакыт Т.',
    ),
  ];

  /// Зарегистрированные пользователи (из них админ выбирает сотрудников).
  static const users = <(String, String)>[
    ('Сыймык Р.', '+996 700 000 001'),
    ('Айжан К.', '+996 555 123 456'),
    ('Эльмира (бухгалтер)', '+996 777 654 321'),
    ('Нурлан А.', '+996 700 111 222'),
    ('Гулзат М.', '+996 555 333 444'),
    ('Бакыт Т.', '+996 777 555 666'),
    ('Асель К.', '+996 700 777 888'),
    ('Тимур Б.', '+996 555 999 000'),
  ];

  /// Комментарии к сборам.
  static Map<String, List<FundComment>> comments() {
    final t = DateTime.now();
    return {
      'aibek': [
        FundComment(
          'Добрый Тулпар 12',
          'Айбек, выздоравливай! Перевела немного, поделилась в WhatsApp.',
          t.subtract(const Duration(hours: 3)),
        ),
        FundComment(
          'Айжан К.',
          'Спасибо фонду за смету, всё понятно, на что идут деньги.',
          t.subtract(const Duration(days: 1, hours: 2)),
        ),
      ],
      'toktogulovy': [
        FundComment(
          'Нурлан А.',
          'Могу помочь с доставкой стройматериалов, есть грузовик.',
          t.subtract(const Duration(hours: 20)),
        ),
      ],
    };
  }

  /// Поступления за последние 45 дней (стабильные «случайные» данные).
  static List<Income> incomes() {
    final today = DateTime.now();
    var seed = 7;
    int rnd(int n) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return seed % n;
    }

    const ids = <String?>['aibek', 'toktogulovy', 'saira', 'naryn', null];
    const names = [
      'Нурлан А.',
      'Айжан К.',
      'Бакыт Т.',
      'Асель К.',
      'Гулзат М.',
      'Тимур Б.',
      'ОсОО «Ала-Тоо Трейд»',
      'Эльмира С.',
    ];
    const sums = [500, 1000, 1000, 2000, 3000, 5000, 5000, 10000, 20000];
    final list = <Income>[];
    for (var d = 0; d < 45; d++) {
      final day = DateTime(today.year, today.month, today.day - d);
      final n = 2 + rnd(5);
      for (var i = 0; i < n; i++) {
        final maxHour = d == 0 ? today.hour.clamp(9, 23) : 21;
        final m = rnd(10);
        list.add(
          Income(
            day.add(Duration(hours: 9 + rnd(maxHour - 8), minutes: rnd(60))),
            names[rnd(names.length)],
            sums[rnd(sums.length)],
            m < 6
                ? IncomeMethod.elqr
                : m < 8
                ? IncomeMethod.receipt
                : m < 9
                ? IncomeMethod.monthly
                : IncomeMethod.items,
            fundraiserId: ids[rnd(ids.length)],
          ),
        );
      }
    }
    list.sort((a, b) => b.time.compareTo(a.time));
    return list;
  }

  /// Расходы: выплаты по сборам и прочие расходы фонда.
  static List<Expense> expenses() {
    final t = DateTime.now();
    DateTime day(int back, int hour) =>
        DateTime(t.year, t.month, t.day - back, hour);
    return [
      Expense(
        day(1, 15),
        ExpenseKind.payout,
        60000,
        'Оплата операции в больнице',
        fundraiserId: 'aibek',
        receipts: 2,
      ),
      Expense(
        day(3, 11),
        ExpenseKind.transport,
        4500,
        'Доставка продуктов в Нарын',
        fundraiserId: 'naryn',
        receipts: 1,
      ),
      Expense(day(5, 10), ExpenseKind.bankFee, 1200, 'Комиссия банка за ELQR'),
      Expense(
        day(8, 14),
        ExpenseKind.purchase,
        38000,
        'Стройматериалы для дома',
        fundraiserId: 'toktogulovy',
        receipts: 3,
      ),
      Expense(day(9, 9), ExpenseKind.rent, 25000, 'Аренда склада вещей'),
      Expense(
        day(12, 16),
        ExpenseKind.payout,
        60000,
        'Оплата лекарств',
        fundraiserId: 'aibek',
        receipts: 1,
      ),
      Expense(day(20, 12), ExpenseKind.salary, 30000, 'Бухгалтер (полставки)'),
      Expense(day(30, 10), ExpenseKind.other, 3500, 'Печать листовок'),
    ];
  }

  /// Лоты благотворительного аукциона (время — от момента запуска).
  static List<AuctionLot> auctions() {
    final now = DateTime.now();
    DateTime ago(int h) => now.subtract(Duration(hours: h));
    return [
      AuctionLot(
        id: 'kimono',
        title: 'Кимоно чемпиона мира по борьбе с автографом',
        titleKy: 'Күрөш боюнча дүйнө чемпионунун колтамгасы бар кимоносу',
        owner: 'Чемпион мира по борьбе',
        ownerKy: 'Күрөш боюнча дүйнө чемпиону',
        story:
            'В этом кимоно спортсмен выиграл чемпионат Азии. '
            'Подпись поставлена лично, есть фото с передачи вещи фонду.',
        storyKy:
            'Спортсмен ушул кимоно менен Азия чемпионатын утуп алган. '
            'Колтамганы өзү койгон, буюмду фондго тапшырган сүрөтү бар.',
        startPrice: 20000,
        step: 1000,
        endsAt: now.add(const Duration(days: 2, hours: 5)),
        fundraiserId: 'aibek',
        bids: [
          Bid('Нурлан А.', 20000, ago(30)),
          Bid('Асель К.', 22000, ago(20)),
          Bid('Бакыт Т.', 25000, ago(6)),
        ],
      ),
      AuctionLot(
        id: 'komuz',
        title: 'Комуз народного артиста',
        titleKy: 'Эл артистинин комузу',
        owner: 'Народный артист Кыргызстана',
        ownerKy: 'Кыргыз Республикасынын эл артисти',
        story:
            'Комуз, на котором артист играл на концертах 10 лет. '
            'Вместе с ним — письмо от артиста новому владельцу.',
        storyKy:
            'Артист 10 жыл концерттерде черткен комуз. '
            'Аны менен кошо артисттин жаңы ээсине каты бар.',
        startPrice: 50000,
        step: 2000,
        endsAt: now.add(const Duration(days: 5)),
        bids: [Bid('Гулзат М.', 50000, ago(12))],
      ),
      AuctionLot(
        id: 'ball',
        title: 'Мяч с подписями игроков сборной',
        titleKy: 'Курама команданын оюнчулары кол койгон топ',
        owner: 'Сборная Кыргызстана по футболу',
        ownerKy: 'Кыргызстандын футбол боюнча курама командасы',
        story: 'Мяч из отборочного матча, расписались все игроки основы.',
        storyKy: 'Тандоо оюнундагы топ, негизги курамдын баары кол койгон.',
        startPrice: 10000,
        step: 500,
        endsAt: now.add(const Duration(hours: 9)),
        fundraiserId: 'naryn',
      ),
      AuctionLot(
        id: 'chapan',
        title: 'Чапан известной певицы со сцены',
        titleKy: 'Белгилүү ырчынын сахнадагы чапаны',
        owner: 'Известная певица',
        ownerKy: 'Белгилүү ырчы',
        story: 'Сценический чапан ручной работы из новогоднего концерта.',
        storyKy: 'Жаңы жылдык концерттеги кол менен тигилген сахна чапаны.',
        startPrice: 15000,
        step: 1000,
        endsAt: ago(48),
        paid: true,
        bids: [
          Bid('Айжан К.', 15000, ago(120)),
          Bid('Тимур Б.', 21000, ago(80)),
          Bid('Айжан К.', 34000, ago(50)),
        ],
      ),
    ];
  }
}
