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
  String get navNews => 'Кабарлар';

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

  @override
  String get welcomeTitle => 'Бирге жардам берели';

  @override
  String get welcomeText =>
      '«Беш Ташта» фонду жардамга муктаждарды кайрымдуулар жана волонтёрлор менен байланыштырат.';

  @override
  String get signInPhone => 'Телефон номери менен кирүү';

  @override
  String get browseAsGuest => 'Кирбей эле көрүү';

  @override
  String get phoneTitle => 'Телефон номериңиз';

  @override
  String get phoneHint => 'Ырастоо коду менен SMS жөнөтөбүз';

  @override
  String get phoneLabel => 'Телефон номери';

  @override
  String get getCode => 'Код алуу';

  @override
  String get codeTitle => 'SMS\'теги код';

  @override
  String codeSent(String phone) {
    return 'Код $phone номерине жөнөтүлдү';
  }

  @override
  String get codeDemo => 'Прототипте 4 сандан турган каалаган код туура келет';

  @override
  String get confirm => 'Ырастоо';

  @override
  String get resendCode => 'Кодду кайра жөнөтүү';

  @override
  String get profileTitle => 'Өзүңүз жөнүндө';

  @override
  String get fullName => 'Аты-жөнү';

  @override
  String get city => 'Шаар же айыл';

  @override
  String get whoAreYou =>
      'Фонддо ким болгуңуз келет? Бир нечесин тандаса болот';

  @override
  String get showNameInRating => 'Рейтингде атымды көрсөтүү (болбосо «Аноним»)';

  @override
  String get agreeRules =>
      'Фонддун эрежелерине жана маалыматтарды иштетүүгө макулмун';

  @override
  String get finish => 'Даяр';

  @override
  String get next => 'Кийинки';

  @override
  String get applicationTitle => 'Жардамга арыз';

  @override
  String get applicationIntro =>
      'Администратор арызды жана документтерди текшерет. Жактырылгандан кийин гана тиркемеде пайда болот.';

  @override
  String get forWhom => 'Кимге жардам керек';

  @override
  String get forMe => 'Мага';

  @override
  String get forRelative => 'Тууганыма же тааныш адамга';

  @override
  String get needyName => 'Муктаж адамдын аты';

  @override
  String get age => 'Жашы';

  @override
  String get category => 'Эмнеге жардам керек';

  @override
  String get amountNeeded => 'Керектүү сумма, сом';

  @override
  String get storyLabel => 'Окуя: эмне болду жана акча кантип жардам берет';

  @override
  String storyMin(int count) {
    return 'Кеминде 100 белги: $count/100';
  }

  @override
  String get evidence => 'Далилдер';

  @override
  String get evidenceHint =>
      'Сүрөт, видео жана документсиз арыз кабыл алынбайт. Каалооңуз боюнча балдардын жүзү бүдөмүк көрсөтүлөт.';

  @override
  String get evPhotos => 'Муктаж адамдын жана абалдын сүрөттөрү';

  @override
  String get evPhotosHint => 'Кеминде 3 сүрөт: адам, турак жай, көйгөй';

  @override
  String get evVideo => 'Видеокайрылуу';

  @override
  String get evVideoHint => '2 мүнөткө чейин: ким экениңиз жана эмне болгону';

  @override
  String get evDocs => 'Тастыктоочу документтер';

  @override
  String get evDocsHint =>
      'Оорукананын справкасы, өрт актысы, дарылоо эсеби ж.б.';

  @override
  String get evId => 'Паспорт же туулгандыгы тууралуу күбөлүк';

  @override
  String get evIdHint => 'Администратор гана көрөт, эч кимге көрсөтүлбөйт';

  @override
  String get required => 'милдеттүү';

  @override
  String get add => 'Кошуу';

  @override
  String addedCount(int count) {
    return 'Кошулду: $count';
  }

  @override
  String get demoFiles => 'Прототипте файлдар шарттуу түрдө кошулат';

  @override
  String get submitApplication => 'Арызды жөнөтүү';

  @override
  String get fillRequired => 'Милдеттүү пункттарды толтуруңуз';

  @override
  String get applicationSent => 'Арыз жөнөтүлдү';

  @override
  String get applicationSentHint =>
      'Адатта текшерүү 1–3 күн созулат. Тиркеме аркылуу кабар беребиз. Администратор кошумча сүрөт же документ сурашы мүмкүн.';

  @override
  String get stepSent => 'Арыз жөнөтүлдү';

  @override
  String get stepReview => 'Администратор текшерүүдө';

  @override
  String get stepApproved => 'Арыз жактырылып, жарыяланды';

  @override
  String get stepDetails => 'Реквизиттерди тиркөөгө уруксат';

  @override
  String get toHome => 'Башкы бетке';

  @override
  String get myApplication => 'Менин арызым';

  @override
  String attachments(int photos, int videos, int docs) {
    return '$photos сүрөт · $videos видео · $docs док.';
  }

  @override
  String get viewEvidence => 'Далилдерди көрүү';

  @override
  String get requestMore => 'Дагы суроо';

  @override
  String get requestedMore => 'Кошумча материалдар суралды';

  @override
  String get requestMoreHint => 'Эмне кошуу керек?';

  @override
  String get send => 'Жөнөтүү';

  @override
  String get logout => 'Чыгуу';

  @override
  String get signInToApply => 'Арыз берүү үчүн телефон номери менен кириңиз';
}
