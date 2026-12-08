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
      story:
          'Айбеку нужна операция на сердце. Мама воспитывает троих детей одна. '
          'Сумма на операцию и реабилитацию подтверждена справкой из больницы.',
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
      story:
          'Дом семьи пострадал от пожара. Нужны средства на крышу и окна, '
          'чтобы пережить зиму.',
    ),
    Fundraiser(
      id: 'saira',
      name: 'Бабушка Сайра, 78 лет',
      city: 'Нарын',
      category: Category.food,
      collected: 16000,
      goal: 20000,
      donors: 12,
      story: 'Одинокая пенсионерка. Сбор на продукты и уголь на зиму.',
    ),
    Fundraiser(
      id: 'eliza',
      name: 'Студентка Элиза',
      city: 'Каракол',
      category: Category.study,
      collected: 9000,
      goal: 45000,
      donors: 6,
      story: 'Сирота, учится на медсестру. Сбор на оплату учёбы за семестр.',
    ),
  ];

  static const donorsMonth = <RatingEntry>[
    RatingEntry('Нурлан А.', 85000, Status.semetei),
    RatingEntry('Аноним', 60000, Status.semetei),
    RatingEntry('Гулзат М.', 42500, Status.seitek),
    RatingEntry('Тимур К.', 30000, Status.seitek),
    RatingEntry('Асель Б.', 21000, Status.krasavchik),
  ];

  static const donorsAll = <RatingEntry>[
    RatingEntry('Компания «Ала-Тоо»', 1250000, Status.manas),
    RatingEntry('Нурлан А.', 640000, Status.semetei),
    RatingEntry('Аноним', 410000, Status.semetei),
    RatingEntry('Жылдыз Т.', 275000, Status.semetei),
    RatingEntry('Гулзат М.', 198000, Status.seitek),
  ];

  static const volunteersMonth = <RatingEntry>[
    RatingEntry('Бакыт С.', 6, Status.semetei),
    RatingEntry('Айпери Ж.', 5, Status.semetei),
    RatingEntry('Данияр О.', 4, Status.seitek),
    RatingEntry('Мээрим К.', 3, Status.seitek),
    RatingEntry('Эрлан Т.', 2, Status.krasavchik),
  ];

  static const volunteersAll = <RatingEntry>[
    RatingEntry('Айпери Ж.', 74, Status.semetei),
    RatingEntry('Бакыт С.', 61, Status.semetei),
    RatingEntry('Канат М.', 45, Status.seitek),
    RatingEntry('Данияр О.', 38, Status.seitek),
    RatingEntry('Мээрим К.', 27, Status.seitek),
  ];

  static final news = <NewsItem>[
    NewsItem(
      DateTime(2026, 12, 5),
      'Раздали 120 продуктовых наборов в Нарыне',
      'Спасибо всем жертвователям и 18 волонтёрам, которые помогли собрать и развезти наборы по сёлам.',
    ),
    NewsItem(
      DateTime(2026, 12, 1),
      'Волонтёры отремонтировали дом для семьи из Оша',
      'За два выходных заменили крышу и окна. Семья Токтогуловых встретит зиму в тёплом доме.',
    ),
    NewsItem(
      DateTime(2026, 11, 24),
      'Айбек успешно прошёл первый этап лечения',
      'Благодаря 48 жертвователям собрано 62% суммы. Сбор продолжается.',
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
  ];

  /// Собрано по месяцам (июль–декабрь), сом.
  static const monthly = <int>[210000, 265000, 240000, 330000, 412000, 486200];
}
