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
  String get heroTitle => 'Салам! Бирге жардам берели';

  @override
  String get heroSubtitle => 'Помогите тем, кому сейчас трудно';

  @override
  String get helpFund => 'Помочь фонду';

  @override
  String get whomToHelp => 'Кому помочь';

  @override
  String get statDonors => 'жертвователей';

  @override
  String get statVolunteers => 'волонтёров';

  @override
  String get statNeedy => 'нуждающихся';

  @override
  String get urgentFundraisers => 'Срочные сборы';

  @override
  String get all => 'Все';

  @override
  String get topDonorsMonth => 'Топ жертвователей месяца';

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
  String get attachReceipt => 'Прикрепить скриншот чека';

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
  String get donors => 'Жертвователи';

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
  String get donorAndVolunteer => 'жертвователь и волонтёр';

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
    return 'Жертвователь: ещё $amount сом';
  }

  @override
  String volunteerLeft(int count) {
    return 'Волонтёр: ещё $count проектов';
  }

  @override
  String get myRoles => 'Мои роли';

  @override
  String get roleDonor => 'Жертвователь';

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
    return '$count жертвователей';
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
}
