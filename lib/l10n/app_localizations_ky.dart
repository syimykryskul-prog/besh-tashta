// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kirghiz Kyrgyz (`ky`).
class AppLocalizationsKy extends AppLocalizations {
  AppLocalizationsKy([String locale = 'ky']) : super(locale);

  @override
  String get appTitle => 'Беш Ташта';

  @override
  String get welcome => 'Кош келиңиз!';

  @override
  String get language => 'Тил';

  @override
  String get navHome => 'Башкы';

  @override
  String get navNeedy => 'Муктаждар';

  @override
  String get navRating => 'Рейтинг';

  @override
  String get navNews => 'Жаңылыктар';

  @override
  String get navCabinet => 'Кабинет';

  @override
  String get heroTitle => 'Салам! Бирге жардам берели';

  @override
  String get heroSubtitle => 'Азыр кыйналып жүргөндөргө жардам бериңиз';

  @override
  String get helpFund => 'Фондго жардам';

  @override
  String get whomToHelp => 'Кимге жардам';

  @override
  String get statDonors => 'кайрымдуу';

  @override
  String get statVolunteers => 'волонтёр';

  @override
  String get statNeedy => 'муктаж';

  @override
  String get urgentFundraisers => 'Шашылыш чогултуулар';

  @override
  String get all => 'Баары';

  @override
  String get topDonorsMonth => 'Айдын мыкты кайрымдуулары';

  @override
  String get fundNews => 'Фонддун жаңылыктары';

  @override
  String get urgent => 'Шашылыш';

  @override
  String get collected => 'чогулду';

  @override
  String ofGoal(String goal) {
    return '$goal ичинен';
  }

  @override
  String som(String amount) {
    return '$amount сом';
  }

  @override
  String get needyTitle => 'Жардамга муктаждар';

  @override
  String get searchHint => 'Аты же шаары боюнча издөө';

  @override
  String get catAll => 'Баары';

  @override
  String get catTreatment => 'Дарылоо';

  @override
  String get catHousing => 'Турак жай';

  @override
  String get catFood => 'Азык-түлүк';

  @override
  String get catStudy => 'Окуу';

  @override
  String get verifiedByAdmin =>
      'Бардык арыздарды фонддун администратору текшерген';

  @override
  String get applyForHelp => 'Жардамга арыз берүү';

  @override
  String get nothingFound => 'Эч нерсе табылган жок';

  @override
  String get fundraiser => 'Чогултуу';

  @override
  String get verifiedDetails =>
      'Арыз жана реквизиттер фонд тарабынан текшерилген';

  @override
  String helpedPeople(int count) {
    return '$count адам жардам берди';
  }

  @override
  String get story => 'Окуя';

  @override
  String get transferDetails => 'Которуу үчүн реквизиттер';

  @override
  String fundAccount(String name) {
    return '«Беш Ташта» фондунун эсеби, дайындалышы: $name';
  }

  @override
  String get accountPlaceholder => '[фонддун эсеп номери]';

  @override
  String get donateElqr => 'ELQR аркылуу жардам берүү';

  @override
  String get iTransferred => 'Өзүм которудум — чек жөнөтүү';

  @override
  String get donationAmount => 'Жардамдын суммасы';

  @override
  String get elqrHint =>
      'Банкыңыздын тиркемесинде QR\'ды сканерлеңиз же «Төлөө» баскычын басыңыз. Сумма дароо рейтингге кошулат.';

  @override
  String pay(String amount) {
    return '$amount төлөө';
  }

  @override
  String get close => 'Жабуу';

  @override
  String get sendReceipt => 'Чек жөнөтүү';

  @override
  String get receiptHint =>
      'Администратор чекти текшерет. Жактырылгандан кийин сумма рейтингге кошулат.';

  @override
  String get amountSom => 'Сумма, сом';

  @override
  String get attachReceipt => 'Чектин скриншотун тиркөө';

  @override
  String get receiptAttached => 'Скриншот тиркелди';

  @override
  String get sendForReview => 'Текшерүүгө жөнөтүү';

  @override
  String get thanks => 'Рахмат!';

  @override
  String get thanksHint => 'Жардамыңыз кабинетте жана рейтингде көрүнөт.';

  @override
  String get myDonations => 'Менин жардамдарым';

  @override
  String get donors => 'Кайрымдуулар';

  @override
  String get volunteers => 'Волонтёрлор';

  @override
  String get thisMonth => 'Ушул ай';

  @override
  String get allTime => 'Бардык убакыт';

  @override
  String get monthNote => 'Айлык рейтинг ар айдын 1-күнү жаңыдан башталат';

  @override
  String get allTimeNote => 'Фонд ачылгандан берги жалпы рейтинг';

  @override
  String projects(int count) {
    return '$count долбоор';
  }

  @override
  String get statuses => 'Статустар';

  @override
  String get statusesVisible => 'Статустар бардык колдонуучуларга көрүнөт';

  @override
  String get afterRegistration => 'катталгандан кийин';

  @override
  String moreThanSom(String amount) {
    return '$amount сомдон ашык';
  }

  @override
  String moreThanProjects(int count) {
    return '$count долбоордон ашык';
  }

  @override
  String get youInRating => 'Сиз айлык рейтингде';

  @override
  String get statusKrasavchik => 'Красавчик';

  @override
  String get statusSeitek => 'Сейтек';

  @override
  String get statusSemetei => 'Семетей';

  @override
  String get statusManas => 'Манас';

  @override
  String get donorAndVolunteer => 'кайрымдуу жана волонтёр';

  @override
  String get sinceDate => '2026-жылдын ноябрынан бери';

  @override
  String get somDonated => 'сом жардам берилди';

  @override
  String get projectsAsVolunteer => 'долбоор волонтёр катары';

  @override
  String get placeInRating => 'рейтингдеги орун';

  @override
  String get untilStatus => 'Статуска чейин';

  @override
  String donorLeft(String amount) {
    return 'Кайрымдуу: дагы $amount сом';
  }

  @override
  String volunteerLeft(int count) {
    return 'Волонтёр: дагы $count долбоор';
  }

  @override
  String get myRoles => 'Менин ролдорум';

  @override
  String get roleDonor => 'Кайрымдуу';

  @override
  String get roleDonorHint => 'Акча жана буюм менен жардам берем';

  @override
  String get roleVolunteer => 'Волонтёр';

  @override
  String get roleVolunteerHint => 'Фонддун долбоорлоруна катышам';

  @override
  String get roleNeedy => 'Муктаж';

  @override
  String get roleNeedyHint => 'Жардам керек: арызды фонд текшерет';

  @override
  String get stateCounted => 'Эсептелди';

  @override
  String get statePending => 'Текшерүүдө';

  @override
  String get adminCabinet => 'Администратордун кабинети';

  @override
  String get adminOnly => 'Администраторлорго гана көрүнөт';

  @override
  String get admin => 'Администратор';

  @override
  String get dashboard => 'Дашборд';

  @override
  String review(int count) {
    return 'Текшерүү · $count';
  }

  @override
  String get collectedThisMonth => 'Ушул айда чогулду';

  @override
  String get vsLastMonth => 'өткөн айга салыштырмалуу +18%';

  @override
  String get activeFundraisers => 'Активдүү чогултуулар';

  @override
  String get closedFundraisers => 'Жабылган чогултуулар';

  @override
  String get viaElqr => 'ELQR аркылуу';

  @override
  String get byReceipts => '26% чек менен';

  @override
  String get newMembers => 'Жаңы катышуучулар';

  @override
  String get awaitingReview => 'Текшерүүнү күтүүдө';

  @override
  String get monthlyChart => 'Айлар боюнча чогулду';

  @override
  String get reports => 'Чогултуулар боюнча отчёттор';

  @override
  String get open => 'Чогултуу жүрүүдө';

  @override
  String get closed => 'Жабылды';

  @override
  String get need => 'Керек';

  @override
  String get paidOut => 'Берилди';

  @override
  String donorsCount(int count) {
    return '$count кайрымдуу';
  }

  @override
  String get adminRule =>
      'Сиздин макулдугуңузсуз эч нерсе жарыяланбайт жана эсептелбейт. Муктаж реквизиттерди сиздин уруксатыңыздан кийин гана тиркей алат.';

  @override
  String get tabRequests => 'Арыздар';

  @override
  String get tabDetails => 'Реквизиттер';

  @override
  String get tabReceipts => 'Чектер';

  @override
  String get tabVolunteers => 'Волонтёрлор';

  @override
  String get approve => 'Жактыруу';

  @override
  String get reject => 'Четке кагуу';

  @override
  String get approved => 'Даяр: жактырылды';

  @override
  String get rejected => 'Четке кагылды, автор себебин алат';

  @override
  String get writeNews => 'Жаңылык жазуу';

  @override
  String get photoPlaceholder => 'Сүрөт';

  @override
  String get prototypeNote => 'Прототип: маалыматтар үлгү катары';
}
