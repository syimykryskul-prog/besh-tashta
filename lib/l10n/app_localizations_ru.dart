// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Беш Ташта';

  @override
  String get welcome => 'Добро пожаловать!';

  @override
  String get language => 'Язык';

  @override
  String get navHome => 'Главная';

  @override
  String get navNeedy => 'Нуждаются';

  @override
  String get navRating => 'Рейтинг';

  @override
  String get navNews => 'Новости';

  @override
  String get navCabinet => 'Кабинет';

  @override
  String get heroTitle => 'Каждый сом — чья-то надежда';

  @override
  String get heroSubtitle => 'Помогите тем, кому сейчас трудно';

  @override
  String get helpFund => 'Помочь фонду';

  @override
  String get whomToHelp => 'Кому помочь';

  @override
  String get statDonors => 'благотворителей';

  @override
  String get statVolunteers => 'волонтёров';

  @override
  String get statNeedy => 'нуждающихся';

  @override
  String get urgentFundraisers => 'Срочные сборы';

  @override
  String get all => 'Все';

  @override
  String get topDonorsMonth => 'Топ благотворителей месяца';

  @override
  String get fundNews => 'Новости фонда';

  @override
  String get urgent => 'Срочно';

  @override
  String get collected => 'собрано';

  @override
  String ofGoal(String goal) {
    return 'из $goal';
  }

  @override
  String som(String amount) {
    return '$amount сом';
  }

  @override
  String get needyTitle => 'Нуждаются в помощи';

  @override
  String get searchHint => 'Поиск по имени или городу';

  @override
  String get catAll => 'Все';

  @override
  String get catTreatment => 'Лечение';

  @override
  String get catHousing => 'Жильё';

  @override
  String get catFood => 'Продукты';

  @override
  String get catStudy => 'Учёба';

  @override
  String get verifiedByAdmin => 'Все заявки проверены администратором фонда';

  @override
  String get applyForHelp => 'Подать заявку на помощь';

  @override
  String get nothingFound => 'Ничего не найдено';

  @override
  String get fundraiser => 'Сбор';

  @override
  String get verifiedDetails => 'Заявка и реквизиты проверены фондом';

  @override
  String helpedPeople(int count) {
    return 'Помогли $count человек';
  }

  @override
  String get story => 'История';

  @override
  String get transferDetails => 'Реквизиты для перевода';

  @override
  String fundAccount(String name) {
    return 'Счёт фонда «Беш Ташта», назначение: $name';
  }

  @override
  String get accountPlaceholder => '[номер счёта фонда]';

  @override
  String get donateElqr => 'Пожертвовать через ELQR';

  @override
  String get iTransferred => 'Я перевёл сам — прислать чек';

  @override
  String get donationAmount => 'Сумма пожертвования';

  @override
  String get elqrHint =>
      'Отсканируйте QR в приложении своего банка или нажмите «Оплатить». Сумма сразу попадёт в рейтинг.';

  @override
  String pay(String amount) {
    return 'Оплатить $amount';
  }

  @override
  String get close => 'Закрыть';

  @override
  String get sendReceipt => 'Прислать чек';

  @override
  String get receiptHint =>
      'Администратор проверит чек. После одобрения сумма засчитается в рейтинг.';

  @override
  String get amountSom => 'Сумма, сом';

  @override
  String get attachReceipt => 'Прикрепить чек';

  @override
  String get receiptAttached => 'Скриншот прикреплён';

  @override
  String get sendForReview => 'Отправить на проверку';

  @override
  String get thanks => 'Рахмат! Спасибо!';

  @override
  String get thanksHint =>
      'Ваше пожертвование появится в кабинете и в рейтинге.';

  @override
  String get myDonations => 'Мои пожертвования';

  @override
  String get donors => 'Благотворители';

  @override
  String get volunteers => 'Волонтёры';

  @override
  String get thisMonth => 'Этот месяц';

  @override
  String get allTime => 'За всё время';

  @override
  String get monthNote => 'Рейтинг месяца начинается заново 1-го числа';

  @override
  String get allTimeNote => 'Общий рейтинг с момента открытия фонда';

  @override
  String projects(int count) {
    return '$count проектов';
  }

  @override
  String get statuses => 'Статусы';

  @override
  String get statusesVisible => 'Статусы видны всем пользователям';

  @override
  String get afterRegistration => 'после регистрации';

  @override
  String moreThanSom(String amount) {
    return 'более $amount сом';
  }

  @override
  String moreThanProjects(int count) {
    return 'более $count проектов';
  }

  @override
  String get youInRating => 'Вы в рейтинге месяца';

  @override
  String get statusKrasavchik => 'Красавчик';

  @override
  String get statusSeitek => 'Сейтек';

  @override
  String get statusSemetei => 'Семетей';

  @override
  String get statusManas => 'Манас';

  @override
  String get donorAndVolunteer => 'благотворитель и волонтёр';

  @override
  String get sinceDate => 'с ноября 2026';

  @override
  String get somDonated => 'сом пожертвовано';

  @override
  String get projectsAsVolunteer => 'проекта волонтёром';

  @override
  String get placeInRating => 'место в рейтинге';

  @override
  String get untilStatus => 'До статуса';

  @override
  String donorLeft(String amount) {
    return 'Благотворитель: ещё $amount сом';
  }

  @override
  String volunteerLeft(int count) {
    return 'Волонтёр: ещё $count проектов';
  }

  @override
  String get myRoles => 'Мои роли';

  @override
  String get roleDonor => 'Благотворитель';

  @override
  String get roleDonorHint => 'Помогаю деньгами и вещами';

  @override
  String get roleVolunteer => 'Волонтёр';

  @override
  String get roleVolunteerHint => 'Участвую в проектах фонда';

  @override
  String get roleNeedy => 'Нуждающийся';

  @override
  String get roleNeedyHint => 'Нужна помощь: заявка проверяется фондом';

  @override
  String get stateCounted => 'Зачтено';

  @override
  String get statePending => 'На проверке';

  @override
  String get adminCabinet => 'Кабинет администратора';

  @override
  String get adminOnly => 'Виден только администраторам';

  @override
  String get admin => 'Администратор';

  @override
  String get dashboard => 'Дашборд';

  @override
  String review(int count) {
    return 'Проверка · $count';
  }

  @override
  String get collectedThisMonth => 'Собрано в этом месяце';

  @override
  String get vsLastMonth => '+18% к прошлому месяцу';

  @override
  String get activeFundraisers => 'Активных сборов';

  @override
  String get closedFundraisers => 'Закрытых сборов';

  @override
  String get viaElqr => 'Через ELQR';

  @override
  String get byReceipts => '26% по чекам';

  @override
  String get newMembers => 'Новых участников';

  @override
  String get awaitingReview => 'Ждут проверки';

  @override
  String get monthlyChart => 'Собрано по месяцам';

  @override
  String get reports => 'Отчёты по сборам';

  @override
  String get open => 'Идёт сбор';

  @override
  String get closed => 'Закрыт';

  @override
  String get need => 'Нужно';

  @override
  String get paidOut => 'Передано';

  @override
  String donorsCount(int count) {
    return '$count благотворителей';
  }

  @override
  String get adminRule =>
      'Ничего не публикуется и не засчитывается без вашего одобрения. Реквизиты нуждающийся может прикрепить только после вашего разрешения.';

  @override
  String get tabRequests => 'Заявки';

  @override
  String get tabDetails => 'Реквизиты';

  @override
  String get tabReceipts => 'Чеки';

  @override
  String get tabVolunteers => 'Волонтёры';

  @override
  String get approve => 'Одобрить';

  @override
  String get reject => 'Отклонить';

  @override
  String get approved => 'Готово: одобрено';

  @override
  String get rejected => 'Отклонено, автор получит причину';

  @override
  String get writeNews => 'Написать новость';

  @override
  String get photoPlaceholder => 'Фото';

  @override
  String get prototypeNote => 'Прототип: данные примерные';

  @override
  String get welcomeTitle => 'Каждый сом — чья-то надежда';

  @override
  String get welcomeText =>
      'Фонд «Беш Ташта» соединяет тех, кому нужна помощь, с благотворителями и волонтёрами.';

  @override
  String get signInPhone => 'Войти по номеру телефона';

  @override
  String get browseAsGuest => 'Смотреть без входа';

  @override
  String get phoneTitle => 'Ваш номер телефона';

  @override
  String get phoneHint => 'Мы отправим SMS с кодом подтверждения';

  @override
  String get phoneLabel => 'Номер телефона';

  @override
  String get getCode => 'Получить код';

  @override
  String get codeTitle => 'Код из SMS';

  @override
  String codeSent(String phone) {
    return 'Код отправлен на $phone';
  }

  @override
  String get codeDemo => 'В прототипе подойдёт любой код из 4 цифр';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get resendCode => 'Отправить код ещё раз';

  @override
  String get profileTitle => 'Расскажите о себе';

  @override
  String get fullName => 'Имя и фамилия';

  @override
  String get city => 'Город или село';

  @override
  String get whoAreYou => 'Кем вы хотите быть в фонде? Можно выбрать несколько';

  @override
  String get showNameInRating =>
      'Показывать моё имя в рейтинге (иначе «Аноним»)';

  @override
  String get agreeRules => 'Я согласен с правилами фонда и обработкой данных';

  @override
  String get finish => 'Готово';

  @override
  String get next => 'Далее';

  @override
  String get applicationTitle => 'Заявка на помощь';

  @override
  String get applicationIntro =>
      'Администратор проверит заявку и документы. Только после одобрения она появится в приложении.';

  @override
  String get forWhom => 'Кому нужна помощь';

  @override
  String get forMe => 'Мне';

  @override
  String get forRelative => 'Родственнику или знакомому';

  @override
  String get needyName => 'Имя нуждающегося';

  @override
  String get age => 'Возраст';

  @override
  String get category => 'На что нужна помощь';

  @override
  String get amountNeeded => 'Нужная сумма, сом';

  @override
  String get storyLabel => 'История: что случилось и как помогут деньги';

  @override
  String storyMin(int count) {
    return 'Не меньше 100 знаков: $count/100';
  }

  @override
  String get evidence => 'Доказательства';

  @override
  String get evidenceHint =>
      'Без фото, видео и документов заявку не примут. Лица детей в приложении будут размыты по вашему желанию.';

  @override
  String get evPhotos => 'Фото нуждающегося и ситуации';

  @override
  String get evPhotosHint => 'Минимум 3 фото: человек, жильё, проблема';

  @override
  String get evVideo => 'Видеообращение';

  @override
  String get evVideoHint => 'До 2 минут: кто вы и что случилось';

  @override
  String get evDocs => 'Подтверждающие документы';

  @override
  String get evDocsHint =>
      'Справка из больницы, акт о пожаре, счёт за лечение и т.п.';

  @override
  String get evId => 'Паспорт или свидетельство о рождении';

  @override
  String get evIdHint => 'Видит только администратор, никому не показывается';

  @override
  String get required => 'обязательно';

  @override
  String get add => 'Добавить';

  @override
  String addedCount(int count) {
    return 'Добавлено: $count';
  }

  @override
  String get demoFiles => 'В прототипе файлы имитируются';

  @override
  String get submitApplication => 'Отправить заявку';

  @override
  String get fillRequired => 'Заполните обязательные пункты';

  @override
  String get applicationSent => 'Заявка отправлена';

  @override
  String get applicationSentHint =>
      'Обычно проверка занимает 1–3 дня. Мы напишем вам в приложении. Администратор может попросить дополнительные фото или документы.';

  @override
  String get stepSent => 'Заявка отправлена';

  @override
  String get stepReview => 'Проверка администратором';

  @override
  String get stepApproved => 'Заявка одобрена и опубликована';

  @override
  String get stepDetails => 'Разрешение прикрепить реквизиты';

  @override
  String get toHome => 'На главную';

  @override
  String get myApplication => 'Моя заявка';

  @override
  String attachments(int photos, int videos, int docs) {
    return '$photos фото · $videos видео · $docs док.';
  }

  @override
  String get viewEvidence => 'Смотреть доказательства';

  @override
  String get requestMore => 'Запросить ещё';

  @override
  String get requestedMore => 'Запрошены доп. материалы';

  @override
  String get requestMoreHint => 'Что нужно добавить?';

  @override
  String get send => 'Отправить';

  @override
  String get logout => 'Выйти';

  @override
  String get signInToApply => 'Чтобы подать заявку, войдите по номеру телефона';

  @override
  String get statusKrasavitsa => 'Красавица';

  @override
  String get gender => 'Пол';

  @override
  String get male => 'Мужчина';

  @override
  String get female => 'Женщина';

  @override
  String get company => 'Компания';

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get changePhoto => 'Сменить фото';

  @override
  String get aboutMe => 'О себе';

  @override
  String get aboutHint => 'Пара слов о себе: чем занимаетесь, почему помогаете';

  @override
  String get editProfile => 'Редактировать профиль';

  @override
  String get save => 'Сохранить';

  @override
  String get ratingAll => 'Общий';

  @override
  String get ratingMen => 'Мужчины';

  @override
  String get ratingWomen => 'Женщины';

  @override
  String get ratingCompanies => 'Компании';

  @override
  String get activeTab => 'Активные';

  @override
  String get closedTab => 'Закрытые';

  @override
  String get closedNote =>
      'Сюда автоматически попадают сборы, где собрана вся сумма или которые закрыл администратор';

  @override
  String get fundClosed => 'Сбор закрыт';

  @override
  String get fullyCollected => 'Собрано 100%. Спасибо всем!';

  @override
  String get closeFundraiser => 'Закрыть сбор';

  @override
  String get notifications => 'Уведомления';

  @override
  String get noNotifications => 'Пока нет уведомлений';

  @override
  String get aiThanks => 'Слова благодарности от ИИ';

  @override
  String beshTashtaBalance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лепёшек',
      few: '$count лепёшки',
      one: '$count лепёшка',
    );
    return '$_temp0';
  }

  @override
  String get beshTashtaRule => '100 сом пожертвований = 1 лепёшка';

  @override
  String beshTashtaEarned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count лепёшек',
      few: '+$count лепёшки',
      one: '+$count лепёшка',
    );
    return '$_temp0';
  }

  @override
  String get spendAtPartners => 'Обменять у партнёров';

  @override
  String get partners => 'Партнёры';

  @override
  String get partnersIntro => 'Обменивайте лепёшки на скидки у партнёров фонда';

  @override
  String costBt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лепёшек',
      few: '$count лепёшки',
      one: '$count лепёшка',
    );
    return '$_temp0';
  }

  @override
  String get exchange => 'Обменять';

  @override
  String get notEnough => 'Не хватает лепёшек';

  @override
  String get yourCode => 'Ваш код скидки';

  @override
  String get showCashier =>
      'Покажите код кассиру партнёра. Код действует 24 часа.';

  @override
  String youHave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лепёшек',
      few: '$count лепёшки',
      one: '$count лепёшка',
    );
    return 'У вас: $_temp0';
  }

  @override
  String get access => 'Доступ';

  @override
  String get accessIntro =>
      'Кабинет администратора видят только владелец и те, кому он дал доступ';

  @override
  String get roleOwner => 'Владелец';

  @override
  String get roleEditor => 'Изменение';

  @override
  String get roleViewer => 'Только просмотр';

  @override
  String get addAdmin => 'Дать доступ';

  @override
  String get removeAccess => 'Забрать доступ';

  @override
  String get viewOnlyBanner =>
      'У вас права «Только просмотр»: изменять ничего нельзя';

  @override
  String get openFundraiser => 'Открыть сбор';

  @override
  String get newFundraiser => 'Новый сбор';

  @override
  String get title => 'Название или имя';

  @override
  String get goalSom => 'Цель, сом';

  @override
  String get urgentLabel => 'Срочный сбор';

  @override
  String get publishAndNotify => 'Опубликовать и уведомить всех';

  @override
  String get newsTitle => 'Заголовок';

  @override
  String get newsText => 'Текст новости';

  @override
  String get demoOwner => 'Демо: войти как владелец фонда';

  @override
  String get phoneOrName => 'Имя';

  @override
  String get otherWays => 'Другие способы помочь';

  @override
  String get giveItems => 'Отдать вещи';

  @override
  String get giveItemsHint => 'Одежда, продукты, лекарства и другое';

  @override
  String get giveTime => 'Помочь делом';

  @override
  String get giveTimeHint => 'Врач, юрист, репетитор, водитель';

  @override
  String get mapTitle => 'Карта помощи';

  @override
  String get mapHint => 'Нуждающиеся и пункты приёма вещей';

  @override
  String get monthlyHelp => 'Ежемесячная помощь';

  @override
  String get monthlyHelpHint =>
      'Автоматическое пожертвование фонду раз в месяц';

  @override
  String get itemsNeeded => 'Нужны вещи';

  @override
  String get kindClothes => 'Одежда';

  @override
  String get kindShoes => 'Обувь';

  @override
  String get kindFood => 'Продукты';

  @override
  String get kindMedicine => 'Лекарства';

  @override
  String get kindSchool => 'Для школы';

  @override
  String get kindFurniture => 'Мебель';

  @override
  String get kindTech => 'Техника';

  @override
  String get kindOther => 'Другое';

  @override
  String get whatGive => 'Что вы отдаёте?';

  @override
  String get itemDescription => 'Описание: размер, количество';

  @override
  String get condition => 'Состояние';

  @override
  String get condNew => 'Новое';

  @override
  String get condUsed => 'Б/у, в хорошем состоянии';

  @override
  String get delivery => 'Как передать';

  @override
  String get dropOff => 'Привезу в пункт фонда';

  @override
  String get pickup => 'Пусть заберёт волонтёр';

  @override
  String get addItemPhoto => 'Добавить фото вещи';

  @override
  String photosAdded(int count) {
    return 'Фото: $count';
  }

  @override
  String forFundraiser(String name) {
    return 'Для сбора: $name';
  }

  @override
  String get toFund => 'Фонду (кому нужнее)';

  @override
  String get itemSent =>
      'Спасибо! Фонд проверит вещь и свяжется с вами. Когда её примут, стоимость засчитается в рейтинг и в лепёшки.';

  @override
  String get myItems => 'Мои вещи';

  @override
  String get offerPending => 'На проверке';

  @override
  String get offerAccepted => 'Принято фондом';

  @override
  String get offerDelivered => 'Передано нуждающемуся';

  @override
  String get offerRejected => 'Отклонено';

  @override
  String get dropPoints => 'Пункты приёма';

  @override
  String get skillDoctor => 'Врач';

  @override
  String get skillLawyer => 'Юрист';

  @override
  String get skillTutor => 'Репетитор';

  @override
  String get skillDriver => 'Водитель';

  @override
  String get skillOther => 'Другое';

  @override
  String get whatCanYouDo => 'Чем вы можете помочь?';

  @override
  String get serviceText => 'Коротко о себе и опыте';

  @override
  String get hoursPerMonth => 'Часов в месяц';

  @override
  String get serviceSent =>
      'Спасибо! Фонд свяжется с вами, когда понадобится ваша помощь.';

  @override
  String get monthly => 'Каждый месяц';

  @override
  String get monthlyNote =>
      'Сумма списывается раз в месяц. Отменить можно в кабинете.';

  @override
  String get inHonor => 'В честь человека';

  @override
  String get honoreeName => 'Имя';

  @override
  String get occBirthday => 'День рождения';

  @override
  String get occMemory => 'Светлая память';

  @override
  String get occThanks => 'Благодарность';

  @override
  String honorDone(String name) {
    return 'Пожертвование сделано в честь: $name';
  }

  @override
  String subscriptionActive(String amount) {
    return 'Вы помогаете $amount каждый месяц';
  }

  @override
  String get cancelSubscription => 'Отменить подписку';

  @override
  String get startSubscription => 'Оформить';

  @override
  String get subscriptionStarted => 'Спасибо! Ежемесячная помощь оформлена.';

  @override
  String get share => 'Поделиться';

  @override
  String get copyLink => 'Скопировать ссылку';

  @override
  String get linkCopied => 'Ссылка скопирована';

  @override
  String shareText(String name, String url) {
    return 'Помогите: $name. Сбор фонда «Беш Ташта»: $url';
  }

  @override
  String get fundReport => 'Отчёт: куда ушли деньги';

  @override
  String get noReportYet =>
      'После покупки фонд опубликует отчёт с фото и чеками.';

  @override
  String get addReport => 'Отчёт по сбору';

  @override
  String get reportText => 'Что купили или сделали';

  @override
  String get attachReceiptsPhotos => 'Прикрепить фото и чеки';

  @override
  String get publish => 'Опубликовать';

  @override
  String get chooseFundraiser => 'Выберите сбор';

  @override
  String photosAndReceipts(int count) {
    return '$count фото и чеков';
  }

  @override
  String get goodsAndServices => 'Вещи и услуги';

  @override
  String get itemsTab => 'Вещи';

  @override
  String get servicesTab => 'Услуги';

  @override
  String get markDelivered => 'Передано';

  @override
  String get estimateValue => 'Оценка в сомах (засчитается в рейтинг)';

  @override
  String get needyOnMap => 'Нуждающиеся';

  @override
  String get mapDemoNote =>
      'В прототипе это схема. В приложении будет настоящая карта.';

  @override
  String hoursN(int count) {
    return '$count ч в месяц';
  }

  @override
  String get contact => 'Связаться';

  @override
  String valueSom(String amount) {
    return 'Оценка: $amount';
  }

  @override
  String get reportProblem => 'Пожаловаться на сбор';

  @override
  String get complaintTitle => 'Что не так со сбором?';

  @override
  String get reasonFraud => 'Похоже на мошенничество';

  @override
  String get reasonFalse => 'Неверная информация';

  @override
  String get reasonHelped => 'Человеку уже помогли';

  @override
  String get reasonOther => 'Другое';

  @override
  String get complaintComment => 'Подробнее (необязательно)';

  @override
  String get complaintSent => 'Жалоба отправлена. Администратор проверит сбор.';

  @override
  String get complaints => 'Жалобы';

  @override
  String get allGood => 'Всё в порядке';

  @override
  String get resolved => 'Проверено';

  @override
  String get noComplaints => 'Жалоб нет';

  @override
  String get companyName => 'Название компании';

  @override
  String get inn => 'ИНН (14 цифр)';

  @override
  String get contactPerson => 'Контактное лицо';

  @override
  String get companyLogo => 'Логотип компании';

  @override
  String get aboutCompany => 'О компании';

  @override
  String get companyHint => 'Компания попадёт в рейтинг компаний';

  @override
  String innLabel(String inn) {
    return 'ИНН: $inn';
  }

  @override
  String complaintsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жалоб',
      few: '$count жалобы',
      one: '$count жалоба',
    );
    return '$_temp0';
  }

  @override
  String get complaintsRule =>
      'Сбор попадает на проверку администратору, когда жалоб больше 100. Если жалоб больше 1000, сбор удаляется автоматически, а собранные деньги переходят в фонд.';

  @override
  String get underReview => 'На проверке';

  @override
  String get removedFundraisers => 'Удалённые сборы';

  @override
  String get removeFundraiser => 'Удалить сбор';

  @override
  String get removedAuto => 'Удалён автоматически: больше 1000 жалоб';

  @override
  String get removedByAdmin => 'Удалён администратором после проверки';

  @override
  String movedToFund(String amount) {
    return '$amount передано в фонд';
  }

  @override
  String get alreadyComplained => 'Вы уже пожаловались на этот сбор';

  @override
  String get fundraiserRemoved =>
      'Сбор удалён. Собранные деньги переданы в фонд и пойдут другим нуждающимся.';

  @override
  String belowThreshold(int count) {
    return 'Ещё $count сборов с жалобами (меньше 100)';
  }

  @override
  String get helpedShort => 'помогли';

  @override
  String get togetherCollected => 'Вместе мы уже собрали';

  @override
  String get helpFundElqr => 'Помочь фонду через ELQR';

  @override
  String get verifiedByFund => 'Проверено фондом';

  @override
  String get remainingLabel => 'осталось';

  @override
  String get daysLabel => 'дней';

  @override
  String get donate => 'Пожертвовать';

  @override
  String get yourPlace => 'Ваше место';

  @override
  String pendingReviewN(int count) {
    return '$count ждут проверки';
  }

  @override
  String get payDay => 'День пожертвования и напоминания';

  @override
  String dayOfMonth(int day) {
    return '$day-го числа';
  }

  @override
  String subscriptionDayNote(int day) {
    return 'Каждый месяц $day-го числа напомним вам о пожертвовании';
  }

  @override
  String get logoutConfirm => 'Выйти из аккаунта?';

  @override
  String get cancel => 'Отмена';

  @override
  String get searchUserHint => 'Номер телефона или имя';

  @override
  String get alreadyStaff => 'Уже сотрудник';

  @override
  String get noUsersFound =>
      'Пользователь не найден. Сотрудником можно сделать только зарегистрированного пользователя.';

  @override
  String get grantAccess => 'Дать доступ';

  @override
  String get chooseStaff => 'Выберите сотрудника из пользователей';

  @override
  String get darkTheme => 'Тёмная тема (ночь)';

  @override
  String get darkThemeHint => 'Удобно вечером и бережёт глаза';

  @override
  String get appearance => 'Оформление';

  @override
  String get auction => 'Аукцион добра';

  @override
  String get auctionHint =>
      'Вещи известных людей. Все деньги — на благотворительность';

  @override
  String get auctionActive => 'Идут торги';

  @override
  String get auctionFinished => 'Завершённые';

  @override
  String get currentBid => 'Текущая ставка';

  @override
  String get startPriceLabel => 'Стартовая цена';

  @override
  String bidsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ставок',
      few: '$n ставки',
      one: '$n ставка',
      zero: 'нет ставок',
    );
    return '$_temp0';
  }

  @override
  String timeLeftDays(int d, int h) {
    return 'осталось $d д $h ч';
  }

  @override
  String timeLeftHours(int h, int m) {
    return 'осталось $h ч $m мин';
  }

  @override
  String get auctionEnded => 'Торги завершены';

  @override
  String fromOwner(String name) {
    return 'От: $name';
  }

  @override
  String get moneyGoesTo => 'Куда пойдут деньги';

  @override
  String get toFundGeneral => 'В фонд «Беш Ташта», кому нужнее';

  @override
  String get bidHistory => 'История ставок';

  @override
  String get noBidsYet => 'Ставок пока нет — станьте первым!';

  @override
  String get placeBid => 'Сделать ставку';

  @override
  String get yourBid => 'Ваша ставка, сом';

  @override
  String minBidNote(String sum, String step) {
    return 'Минимум $sum сом · шаг $step сом';
  }

  @override
  String get bidPlaced => 'Ставка принята! Вы лидируете.';

  @override
  String get bidTooLow => 'Ставка меньше минимальной';

  @override
  String get signInToBid =>
      'Чтобы делать ставки, войдите или зарегистрируйтесь';

  @override
  String get youLead => 'Вы лидируете';

  @override
  String get youWon => 'Вы выиграли! Оплатите лот';

  @override
  String payLot(String sum) {
    return 'Оплатить $sum сом через ELQR';
  }

  @override
  String get lotPaid => 'Оплачено. Деньги переданы на благотворительность';

  @override
  String winnerIs(String name, String sum) {
    return 'Победитель: $name — $sum сом';
  }

  @override
  String get noWinner => 'Ставок не было';

  @override
  String get finishAuction => 'Завершить торги';

  @override
  String get finishAuctionConfirm =>
      'Завершить торги сейчас? Победит последняя ставка.';

  @override
  String get newLot => 'Выставить лот на аукцион';

  @override
  String get lotTitle => 'Что за вещь';

  @override
  String get lotOwner => 'Чья вещь (известный человек)';

  @override
  String get lotStory => 'История вещи';

  @override
  String get lotStart => 'Стартовая цена, сом';

  @override
  String get lotStep => 'Шаг ставки, сом';

  @override
  String get lotDays => 'Сколько дней идут торги';

  @override
  String daysN(int n) {
    return '$n дн.';
  }

  @override
  String get auctionRules =>
      'Лоты выставляет только фонд. Ставки могут делать все зарегистрированные пользователи. Побеждает самая высокая ставка в момент окончания. Победитель оплачивает через ELQR — деньги идут на благотворительность и засчитываются в рейтинг и лепёшки.';

  @override
  String get raisedByAuction => 'Собрано на аукционе';

  @override
  String get openAuction => 'Смотреть лоты';

  @override
  String get helpBtn => 'Помочь';

  @override
  String get users => 'Пользователи';

  @override
  String get usersHint => 'Предупреждения и блокировка';

  @override
  String get warnUser => 'Предупредить';

  @override
  String warningsCount(int n) {
    return 'Предупреждений: $n из 2';
  }

  @override
  String get blockUser => 'Заблокировать';

  @override
  String get blockNow => 'Заблокировать сразу';

  @override
  String get unblockUser => 'Разблокировать';

  @override
  String get blockedLabel => 'Заблокирован';

  @override
  String get warnReason => 'Причина (пользователь увидит её)';

  @override
  String warnTitle(String name) {
    return 'Предупреждение: $name';
  }

  @override
  String blockConfirm(String name) {
    return 'Заблокировать $name? Он не сможет помогать, делать ставки, подавать заявки и жалобы.';
  }

  @override
  String get moderationRules =>
      'Сначала 2 предупреждения, после них — блокировка. Заблокированный пользователь не может помогать, делать ставки, подавать заявки и жалобы. Разблокировка обнуляет предупреждения.';

  @override
  String get youAreBlocked => 'Ваш аккаунт заблокирован администратором фонда';

  @override
  String warnedSnack(int n) {
    return 'Предупреждение отправлено ($n из 2)';
  }

  @override
  String get reportsByDay => 'Отчёты по дням';

  @override
  String get reportsByDayHint => 'Приход, расход и выгрузка в Excel';

  @override
  String get periodToday => 'Сегодня';

  @override
  String get periodYesterday => 'Вчера';

  @override
  String get period7 => '7 дней';

  @override
  String get period30 => '30 дней';

  @override
  String get pickDay => 'Выбрать день';

  @override
  String get pickRange => 'Период';

  @override
  String get allFundraisers => 'Все сборы';

  @override
  String get generalFund => 'Общий фонд';

  @override
  String get incomeLabel => 'Приход';

  @override
  String get expenseLabel => 'Расход';

  @override
  String get balanceLabel => 'Остаток';

  @override
  String operationsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n операций',
      few: '$n операции',
      one: '$n операция',
    );
    return '$_temp0';
  }

  @override
  String get noOperations => 'За эти дни операций нет';

  @override
  String get exportExcel => 'Выгрузить в Excel';

  @override
  String excelSaved(String name) {
    return 'Файл $name сохранён';
  }

  @override
  String get addExpense => 'Добавить расход';

  @override
  String get expenseKind => 'Вид расхода';

  @override
  String get expenseNote => 'Описание';

  @override
  String get expenseAmount => 'Сумма, сом';

  @override
  String get expenseDate => 'Дата';

  @override
  String get expenseFund => 'Сбор (если расход по сбору)';

  @override
  String receiptsN(int n) {
    return 'Чеков: $n';
  }

  @override
  String get expenseAdded => 'Расход добавлен';

  @override
  String get expPayout => 'Выплата по сбору';

  @override
  String get expPurchase => 'Покупка';

  @override
  String get expTransport => 'Транспорт и доставка';

  @override
  String get expRent => 'Аренда';

  @override
  String get expSalary => 'Зарплата';

  @override
  String get expBankFee => 'Комиссия банка';

  @override
  String get expOther => 'Прочие расходы';

  @override
  String get mElqr => 'ELQR';

  @override
  String get mReceipt => 'Перевод с чеком';

  @override
  String get mItems => 'Вещи (оценка)';

  @override
  String get mAuction => 'Аукцион';

  @override
  String get mMonthly => 'Ежемесячно';

  @override
  String get xDate => 'Дата';

  @override
  String get xTime => 'Время';

  @override
  String get xFund => 'Сбор';

  @override
  String get xWho => 'Благотворитель';

  @override
  String get xMethod => 'Способ';

  @override
  String get xSum => 'Сумма, сом';

  @override
  String get xAddedBy => 'Добавил';

  @override
  String get xCount => 'Операций';

  @override
  String get xSheetDays => 'По дням';

  @override
  String get xSheetFunds => 'По сборам';

  @override
  String get xTotal => 'Итого';

  @override
  String xPeriod(String from, String to) {
    return 'Период: $from — $to';
  }

  @override
  String get budgetTitle => 'Смета: на что пойдут деньги';

  @override
  String get budgetTotal => 'Итого по смете';

  @override
  String helpingNow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Сейчас помогают $n человек',
      few: 'Сейчас помогают $n человека',
      one: 'Сейчас помогает $n человек',
    );
    return '$_temp0';
  }

  @override
  String get anonymousHelp => 'Помочь анонимно';

  @override
  String get anonymousHint =>
      'Ваше имя и сумму не покажут в списках и рейтинге';

  @override
  String get lastAmountNote =>
      'Выбрана ваша прошлая сумма — можно сразу оплатить';

  @override
  String videosN(int n) {
    return '$n видео';
  }

  @override
  String get sortUrgent => 'Срочные';

  @override
  String get sortNew => 'Новые';

  @override
  String get sortAlmost => 'Почти собраны';

  @override
  String get commentsTitle => 'Комментарии';

  @override
  String get commentHint => 'Напишите слова поддержки…';

  @override
  String get sendComment => 'Отправить';

  @override
  String get noComments => 'Пока нет комментариев. Напишите первым!';

  @override
  String get signInToComment => 'Чтобы писать комментарии, войдите';

  @override
  String get deleteComment => 'Удалить';

  @override
  String get aiNameHint =>
      'Имя придумал ИИ. Можно оставить его или написать своё.';

  @override
  String get aiNameAnother => 'Другое имя от ИИ';

  @override
  String get mCash => 'Наличные';

  @override
  String get payCreating => 'Создаём QR…';

  @override
  String get payWaiting =>
      'Ждём оплату. Отсканируйте QR в приложении любого банка или откройте ссылку банка.';

  @override
  String get payOpenBank => 'Открыть в приложении банка';

  @override
  String get payTest => 'Оплатить (тест, без банка)';

  @override
  String get payExpired => 'Время QR вышло. Создайте новый.';

  @override
  String get payFailed =>
      'Оплата не прошла. Деньги не списаны — попробуйте ещё раз.';

  @override
  String get payCheck => 'Я оплатил — проверить';

  @override
  String get payNotYet => 'Оплата ещё не пришла. Подождите минуту.';

  @override
  String payTimeLeft(int min) {
    return 'QR действует ещё $min мин';
  }

  @override
  String vsLastMonthPct(String value) {
    return '$value к прошлому месяцу';
  }

  @override
  String appStateNeedInfo(String note) {
    return 'Фонд просит дослать: $note';
  }

  @override
  String appStateRejected(String note) {
    return 'Заявка отклонена: $note';
  }

  @override
  String get appStateApproved => 'Заявка одобрена — сбор опубликован';

  @override
  String codeSms(int n) {
    return 'Введите код из SMS ($n цифр)';
  }

  @override
  String get sending => 'Отправляем…';

  @override
  String get loadingEvidence => 'Загружаем файлы…';

  @override
  String get noFiles => 'Файлов нет';

  @override
  String get retry => 'Повторить';

  @override
  String get signInToHelp => 'Чтобы помочь, войдите по номеру телефона';

  @override
  String get sendMoreFiles => 'Дослать файлы';
}
