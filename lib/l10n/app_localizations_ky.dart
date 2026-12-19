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
  String get heroTitle => 'Ар бир сом — бирөөнүн үмүтү';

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
  String get attachReceipt => 'Чек тиркөө';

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
  String get welcomeTitle => 'Ар бир сом — бирөөнүн үмүтү';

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

  @override
  String get statusKrasavitsa => 'Красавица';

  @override
  String get gender => 'Жынысы';

  @override
  String get male => 'Эркек';

  @override
  String get female => 'Аял';

  @override
  String get company => 'Компания';

  @override
  String get addPhoto => 'Сүрөт кошуу';

  @override
  String get changePhoto => 'Сүрөттү алмаштыруу';

  @override
  String get aboutMe => 'Өзүм жөнүндө';

  @override
  String get aboutHint =>
      'Өзүңүз жөнүндө бир-эки сөз: эмне менен алектенесиз, эмне үчүн жардам бересиз';

  @override
  String get editProfile => 'Профилди оңдоо';

  @override
  String get save => 'Сактоо';

  @override
  String get ratingAll => 'Жалпы';

  @override
  String get ratingMen => 'Эркектер';

  @override
  String get ratingWomen => 'Аялдар';

  @override
  String get ratingCompanies => 'Компаниялар';

  @override
  String get activeTab => 'Активдүү';

  @override
  String get closedTab => 'Жабылган';

  @override
  String get closedNote =>
      'Бул жерге толук суммасы чогулган же администратор жапкан чогултуулар автоматтык түрдө түшөт';

  @override
  String get fundClosed => 'Чогултуу жабылды';

  @override
  String get fullyCollected => '100% чогулду. Баарыңызга рахмат!';

  @override
  String get closeFundraiser => 'Чогултууну жабуу';

  @override
  String get notifications => 'Билдирмелер';

  @override
  String get noNotifications => 'Азырынча билдирмелер жок';

  @override
  String get aiThanks => 'ЖИден ыраазычылык сөздөрү';

  @override
  String beshTashtaBalance(int count) {
    return '$count нан';
  }

  @override
  String get beshTashtaRule => '100 сом жардам = 1 нан';

  @override
  String beshTashtaEarned(int count) {
    return '+$count нан';
  }

  @override
  String get spendAtPartners => 'Өнөктөштөрдөн алмаштыруу';

  @override
  String get partners => 'Өнөктөштөр';

  @override
  String get partnersIntro =>
      'Нанды фонддун өнөктөштөрүнөн арзандатууга алмаштырыңыз';

  @override
  String costBt(int count) {
    return '$count нан';
  }

  @override
  String get exchange => 'Алмаштыруу';

  @override
  String get notEnough => 'Нан жетишпейт';

  @override
  String get yourCode => 'Арзандатуу кодуңуз';

  @override
  String get showCashier =>
      'Кодду өнөктөштүн кассирине көрсөтүңүз. Код 24 саат жарактуу.';

  @override
  String youHave(int count) {
    return 'Сизде: $count нан';
  }

  @override
  String get access => 'Мүмкүнчүлүк';

  @override
  String get accessIntro =>
      'Администратордун кабинетин ээси жана ал уруксат берген адамдар гана көрөт';

  @override
  String get roleOwner => 'Ээси';

  @override
  String get roleEditor => 'Өзгөртүү';

  @override
  String get roleViewer => 'Көрүү гана';

  @override
  String get addAdmin => 'Мүмкүнчүлүк берүү';

  @override
  String get removeAccess => 'Мүмкүнчүлүктү алуу';

  @override
  String get viewOnlyBanner =>
      'Сизде «Көрүү гана» укугу бар: эч нерсени өзгөртүүгө болбойт';

  @override
  String get openFundraiser => 'Чогултуу ачуу';

  @override
  String get newFundraiser => 'Жаңы чогултуу';

  @override
  String get title => 'Аталышы же аты';

  @override
  String get goalSom => 'Максат, сом';

  @override
  String get urgentLabel => 'Шашылыш чогултуу';

  @override
  String get publishAndNotify => 'Жарыялап, баарына билдирүү';

  @override
  String get newsTitle => 'Аталышы';

  @override
  String get newsText => 'Жаңылыктын тексти';

  @override
  String get demoOwner => 'Демо: фонддун ээси катары кирүү';

  @override
  String get phoneOrName => 'Аты';

  @override
  String get otherWays => 'Жардамдын башка жолдору';

  @override
  String get giveItems => 'Буюм берүү';

  @override
  String get giveItemsHint => 'Кийим, азык-түлүк, дары жана башкалар';

  @override
  String get giveTime => 'Иш менен жардам';

  @override
  String get giveTimeHint => 'Дарыгер, юрист, репетитор, айдоочу';

  @override
  String get mapTitle => 'Жардам картасы';

  @override
  String get mapHint => 'Муктаждар жана буюм кабыл алуучу жайлар';

  @override
  String get monthlyHelp => 'Ай сайын жардам';

  @override
  String get monthlyHelpHint => 'Фондго ай сайын автоматтык түрдө жардам';

  @override
  String get itemsNeeded => 'Керектүү буюмдар';

  @override
  String get kindClothes => 'Кийим';

  @override
  String get kindShoes => 'Бут кийим';

  @override
  String get kindFood => 'Азык-түлүк';

  @override
  String get kindMedicine => 'Дары-дармек';

  @override
  String get kindSchool => 'Мектепке';

  @override
  String get kindFurniture => 'Эмерек';

  @override
  String get kindTech => 'Техника';

  @override
  String get kindOther => 'Башка';

  @override
  String get whatGive => 'Эмне бересиз?';

  @override
  String get itemDescription => 'Сүрөттөмө: өлчөмү, саны';

  @override
  String get condition => 'Абалы';

  @override
  String get condNew => 'Жаңы';

  @override
  String get condUsed => 'Колдонулган, жакшы абалда';

  @override
  String get delivery => 'Кантип берем';

  @override
  String get dropOff => 'Фонддун пунктуна алып барам';

  @override
  String get pickup => 'Волонтёр келип алсын';

  @override
  String get addItemPhoto => 'Буюмдун сүрөтүн кошуу';

  @override
  String photosAdded(int count) {
    return 'Сүрөт: $count';
  }

  @override
  String forFundraiser(String name) {
    return 'Чогултуу үчүн: $name';
  }

  @override
  String get toFund => 'Фондго (кимге көбүрөөк керек болсо)';

  @override
  String get itemSent =>
      'Рахмат! Фонд буюмду текшерип, сиз менен байланышат. Кабыл алынганда, анын баасы рейтингге жана нанга кошулат.';

  @override
  String get myItems => 'Менин буюмдарым';

  @override
  String get offerPending => 'Текшерүүдө';

  @override
  String get offerAccepted => 'Фонд кабыл алды';

  @override
  String get offerDelivered => 'Муктажга берилди';

  @override
  String get offerRejected => 'Четке кагылды';

  @override
  String get dropPoints => 'Кабыл алуу пункттары';

  @override
  String get skillDoctor => 'Дарыгер';

  @override
  String get skillLawyer => 'Юрист';

  @override
  String get skillTutor => 'Репетитор';

  @override
  String get skillDriver => 'Айдоочу';

  @override
  String get skillOther => 'Башка';

  @override
  String get whatCanYouDo => 'Эмне менен жардам бере аласыз?';

  @override
  String get serviceText => 'Өзүңүз жана тажрыйбаңыз тууралуу кыскача';

  @override
  String get hoursPerMonth => 'Айына саат';

  @override
  String get serviceSent =>
      'Рахмат! Жардамыңыз керек болгондо фонд сиз менен байланышат.';

  @override
  String get monthly => 'Ай сайын';

  @override
  String get monthlyNote =>
      'Сумма айына бир жолу алынат. Кабинеттен токтотсоңуз болот.';

  @override
  String get inHonor => 'Адамдын урматына';

  @override
  String get honoreeName => 'Аты';

  @override
  String get occBirthday => 'Туулган күн';

  @override
  String get occMemory => 'Жаркын эскерүү';

  @override
  String get occThanks => 'Ыраазычылык';

  @override
  String honorDone(String name) {
    return '$name урматына жасалган жардам';
  }

  @override
  String subscriptionActive(String amount) {
    return 'Сиз ай сайын $amount жардам бересиз';
  }

  @override
  String get cancelSubscription => 'Жазылууну токтотуу';

  @override
  String get startSubscription => 'Тариздөө';

  @override
  String get subscriptionStarted => 'Рахмат! Ай сайын жардам тариздөлдү.';

  @override
  String get share => 'Бөлүшүү';

  @override
  String get copyLink => 'Шилтемени көчүрүү';

  @override
  String get linkCopied => 'Шилтеме көчүрүлдү';

  @override
  String shareText(String name, String url) {
    return 'Жардам бериңиз: $name. «Беш Ташта» фондунун чогултуусу: $url';
  }

  @override
  String get fundReport => 'Отчёт: акча кайда кетти';

  @override
  String get noReportYet =>
      'Сатып алгандан кийин фонд сүрөт жана чектер менен отчёт жарыялайт.';

  @override
  String get addReport => 'Чогултуу боюнча отчёт';

  @override
  String get reportText => 'Эмне сатылып алынды же жасалды';

  @override
  String get attachReceiptsPhotos => 'Сүрөт жана чектерди тиркөө';

  @override
  String get publish => 'Жарыялоо';

  @override
  String get chooseFundraiser => 'Чогултууну тандаңыз';

  @override
  String photosAndReceipts(int count) {
    return '$count сүрөт жана чек';
  }

  @override
  String get goodsAndServices => 'Буюмдар жана кызматтар';

  @override
  String get itemsTab => 'Буюмдар';

  @override
  String get servicesTab => 'Кызматтар';

  @override
  String get markDelivered => 'Берилди';

  @override
  String get estimateValue => 'Сом менен баасы (рейтингге кошулат)';

  @override
  String get needyOnMap => 'Муктаждар';

  @override
  String get mapDemoNote =>
      'Прототипте бул схема. Тиркемеде чыныгы карта болот.';

  @override
  String hoursN(int count) {
    return 'Айына $count саат';
  }

  @override
  String get contact => 'Байланышуу';

  @override
  String valueSom(String amount) {
    return 'Баасы: $amount';
  }

  @override
  String get reportProblem => 'Чогултууга даттануу';

  @override
  String get complaintTitle => 'Чогултууда эмне туура эмес?';

  @override
  String get reasonFraud => 'Алдамчылыкка окшош';

  @override
  String get reasonFalse => 'Туура эмес маалымат';

  @override
  String get reasonHelped => 'Адамга буга чейин жардам берилген';

  @override
  String get reasonOther => 'Башка';

  @override
  String get complaintComment => 'Кененирээк (милдеттүү эмес)';

  @override
  String get complaintSent =>
      'Даттануу жөнөтүлдү. Администратор чогултууну текшерет.';

  @override
  String get complaints => 'Даттануулар';

  @override
  String get allGood => 'Баары жайында';

  @override
  String get resolved => 'Текшерилди';

  @override
  String get noComplaints => 'Даттануу жок';

  @override
  String get companyName => 'Компаниянын аталышы';

  @override
  String get inn => 'ИНН (14 сан)';

  @override
  String get contactPerson => 'Байланышуучу адам';

  @override
  String get companyLogo => 'Компаниянын логотиби';

  @override
  String get aboutCompany => 'Компания тууралуу';

  @override
  String get companyHint => 'Компания компаниялардын рейтингине кирет';

  @override
  String innLabel(String inn) {
    return 'ИНН: $inn';
  }

  @override
  String complaintsN(int count) {
    return '$count даттануу';
  }

  @override
  String get complaintsRule =>
      'Даттануу 100дөн ашканда чогултуу администраторго текшерүүгө түшөт. Даттануу 1000ден ашса, чогултуу автоматтык түрдө өчүрүлөт, чогулган акча фондго өтөт.';

  @override
  String get underReview => 'Текшерүүдө';

  @override
  String get removedFundraisers => 'Өчүрүлгөн чогултуулар';

  @override
  String get removeFundraiser => 'Чогултууну өчүрүү';

  @override
  String get removedAuto => 'Автоматтык түрдө өчүрүлдү: 1000ден ашык даттануу';

  @override
  String get removedByAdmin => 'Текшерүүдөн кийин администратор өчүрдү';

  @override
  String movedToFund(String amount) {
    return '$amount фондго өткөрүлдү';
  }

  @override
  String get alreadyComplained => 'Сиз бул чогултууга буга чейин даттангансыз';

  @override
  String get fundraiserRemoved =>
      'Чогултуу өчүрүлдү. Чогулган акча фондго өткөрүлүп, башка муктаждарга жумшалат.';

  @override
  String belowThreshold(int count) {
    return 'Дагы $count чогултууда даттануу бар (100дөн аз)';
  }

  @override
  String get helpedShort => 'жардам берди';

  @override
  String get togetherCollected => 'Биргеликте чогулттук';

  @override
  String get helpFundElqr => 'ELQR аркылуу фондго жардам';

  @override
  String get verifiedByFund => 'Фонд текшерген';

  @override
  String get remainingLabel => 'калды';

  @override
  String get daysLabel => 'күн';

  @override
  String get donate => 'Жардам берүү';

  @override
  String get yourPlace => 'Сиздин орун';

  @override
  String pendingReviewN(int count) {
    return '$count текшерүүнү күтүүдө';
  }

  @override
  String get payDay => 'Жардам жана эскертүү күнү';

  @override
  String dayOfMonth(int day) {
    return 'айдын $day-күнү';
  }

  @override
  String subscriptionDayNote(int day) {
    return 'Ай сайын айдын $day-күнү жардам тууралуу эскертебиз';
  }

  @override
  String get logoutConfirm => 'Аккаунттан чыгасызбы?';

  @override
  String get cancel => 'Жокко чыгаруу';

  @override
  String get searchUserHint => 'Телефон номери же аты';

  @override
  String get alreadyStaff => 'Буга чейин кызматкер';

  @override
  String get noUsersFound =>
      'Колдонуучу табылган жок. Катталган колдонуучуну гана кызматкер кылууга болот.';

  @override
  String get grantAccess => 'Уруксат берүү';

  @override
  String get chooseStaff => 'Колдонуучулардан кызматкерди тандаңыз';

  @override
  String get darkTheme => 'Караңгы тема (түн)';

  @override
  String get darkThemeHint => 'Кечинде ыңгайлуу, көздү сактайт';

  @override
  String get appearance => 'Көрүнүш';

  @override
  String get auction => 'Кайрымдуулук аукциону';

  @override
  String get auctionHint =>
      'Белгилүү адамдардын буюмдары. Бардык акча — кайрымдуулукка';

  @override
  String get auctionActive => 'Соода жүрүп жатат';

  @override
  String get auctionFinished => 'Аяктагандар';

  @override
  String get currentBid => 'Учурдагы баа';

  @override
  String get startPriceLabel => 'Баштапкы баа';

  @override
  String bidsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n баа',
      zero: 'баа жок',
    );
    return '$_temp0';
  }

  @override
  String timeLeftDays(int d, int h) {
    return '$d күн $h саат калды';
  }

  @override
  String timeLeftHours(int h, int m) {
    return '$h саат $m мүн калды';
  }

  @override
  String get auctionEnded => 'Соода аяктады';

  @override
  String fromOwner(String name) {
    return 'Кимден: $name';
  }

  @override
  String get moneyGoesTo => 'Акча кайда кетет';

  @override
  String get toFundGeneral => '«Беш Ташта» фондуна, кимге керек болсо';

  @override
  String get bidHistory => 'Баалардын тарыхы';

  @override
  String get noBidsYet => 'Азырынча эч ким баа койгон жок — биринчи болуңуз!';

  @override
  String get placeBid => 'Баа коюу';

  @override
  String get yourBid => 'Сиздин баа, сом';

  @override
  String minBidNote(String sum, String step) {
    return 'Эң аз $sum сом · кадам $step сом';
  }

  @override
  String get bidPlaced => 'Баа кабыл алынды! Сиз алдыдасыз.';

  @override
  String get bidTooLow => 'Баа эң аздан төмөн';

  @override
  String get signInToBid => 'Баа коюу үчүн кириңиз же катталыңыз';

  @override
  String get youLead => 'Сиз алдыдасыз';

  @override
  String get youWon => 'Сиз уттуңуз! Лотту төлөңүз';

  @override
  String payLot(String sum) {
    return '$sum сомду ELQR аркылуу төлөө';
  }

  @override
  String get lotPaid => 'Төлөндү. Акча кайрымдуулукка берилди';

  @override
  String winnerIs(String name, String sum) {
    return 'Жеңүүчү: $name — $sum сом';
  }

  @override
  String get noWinner => 'Баа коюлган жок';

  @override
  String get finishAuction => 'Сооданы аяктоо';

  @override
  String get finishAuctionConfirm =>
      'Сооданы азыр аяктайсызбы? Акыркы баа утат.';

  @override
  String get newLot => 'Аукционго лот коюу';

  @override
  String get lotTitle => 'Кандай буюм';

  @override
  String get lotOwner => 'Кимдин буюму (белгилүү адам)';

  @override
  String get lotStory => 'Буюмдун тарыхы';

  @override
  String get lotStart => 'Баштапкы баа, сом';

  @override
  String get lotStep => 'Баанын кадамы, сом';

  @override
  String get lotDays => 'Соода канча күн жүрөт';

  @override
  String daysN(int n) {
    return '$n күн';
  }

  @override
  String get auctionRules =>
      'Лотторду фонд гана коёт. Баа коюуга бардык катталган колдонуучулар катыша алат. Соода аяктаганда эң жогорку баа утат. Жеңүүчү ELQR аркылуу төлөйт — акча кайрымдуулукка кетет жана рейтингге, нандарга эсептелет.';

  @override
  String get raisedByAuction => 'Аукциондо чогулду';

  @override
  String get openAuction => 'Лотторду көрүү';

  @override
  String get helpBtn => 'Жардам берүү';

  @override
  String get users => 'Колдонуучулар';

  @override
  String get usersHint => 'Эскертүүлөр жана бөгөттөө';

  @override
  String get warnUser => 'Эскертүү берүү';

  @override
  String warningsCount(int n) {
    return 'Эскертүү: $n/2';
  }

  @override
  String get blockUser => 'Бөгөттөө';

  @override
  String get blockNow => 'Дароо бөгөттөө';

  @override
  String get unblockUser => 'Бөгөттөн чыгаруу';

  @override
  String get blockedLabel => 'Бөгөттөлгөн';

  @override
  String get warnReason => 'Себеби (колдонуучу көрөт)';

  @override
  String warnTitle(String name) {
    return 'Эскертүү: $name';
  }

  @override
  String blockConfirm(String name) {
    return '$name бөгөттөлсүнбү? Ал жардам бере албайт, баа коё албайт, арыз жана даттануу бере албайт.';
  }

  @override
  String get moderationRules =>
      'Адегенде 2 эскертүү, андан кийин — бөгөттөө. Бөгөттөлгөн колдонуучу жардам бере албайт, баа коё албайт, арыз жана даттануу бере албайт. Бөгөттөн чыгарганда эскертүүлөр нөлгө түшөт.';

  @override
  String get youAreBlocked =>
      'Сиздин аккаунтуңуз фонддун администратору тарабынан бөгөттөлгөн';

  @override
  String warnedSnack(int n) {
    return 'Эскертүү жөнөтүлдү ($n/2)';
  }

  @override
  String get reportsByDay => 'Күндөр боюнча отчёттор';

  @override
  String get reportsByDayHint => 'Киреше, чыгаша жана Excelге жүктөө';

  @override
  String get periodToday => 'Бүгүн';

  @override
  String get periodYesterday => 'Кечээ';

  @override
  String get period7 => '7 күн';

  @override
  String get period30 => '30 күн';

  @override
  String get pickDay => 'Күн тандоо';

  @override
  String get pickRange => 'Мезгил';

  @override
  String get allFundraisers => 'Бардык жыйноолор';

  @override
  String get generalFund => 'Жалпы фонд';

  @override
  String get incomeLabel => 'Киреше';

  @override
  String get expenseLabel => 'Чыгаша';

  @override
  String get balanceLabel => 'Калдык';

  @override
  String operationsCount(int n) {
    return '$n операция';
  }

  @override
  String get noOperations => 'Бул күндөрү операция жок';

  @override
  String get exportExcel => 'Excelге жүктөө';

  @override
  String excelSaved(String name) {
    return '$name файлы сакталды';
  }

  @override
  String get addExpense => 'Чыгаша кошуу';

  @override
  String get expenseKind => 'Чыгашанын түрү';

  @override
  String get expenseNote => 'Сүрөттөмө';

  @override
  String get expenseAmount => 'Суммасы, сом';

  @override
  String get expenseDate => 'Күнү';

  @override
  String get expenseFund => 'Жыйноо (эгер чыгаша жыйноо боюнча болсо)';

  @override
  String receiptsN(int n) {
    return 'Чек: $n';
  }

  @override
  String get expenseAdded => 'Чыгаша кошулду';

  @override
  String get expPayout => 'Жыйноо боюнча төлөм';

  @override
  String get expPurchase => 'Сатып алуу';

  @override
  String get expTransport => 'Транспорт жана жеткирүү';

  @override
  String get expRent => 'Ижара';

  @override
  String get expSalary => 'Айлык';

  @override
  String get expBankFee => 'Банктын комиссиясы';

  @override
  String get expOther => 'Башка чыгашалар';

  @override
  String get mElqr => 'ELQR';

  @override
  String get mReceipt => 'Чек менен которуу';

  @override
  String get mItems => 'Буюмдар (баа)';

  @override
  String get mAuction => 'Аукцион';

  @override
  String get mMonthly => 'Ай сайын';

  @override
  String get xDate => 'Күнү';

  @override
  String get xTime => 'Убакыт';

  @override
  String get xFund => 'Жыйноо';

  @override
  String get xWho => 'Кайрымдуу';

  @override
  String get xMethod => 'Ыкма';

  @override
  String get xSum => 'Суммасы, сом';

  @override
  String get xAddedBy => 'Кошкон';

  @override
  String get xCount => 'Операциялар';

  @override
  String get xSheetDays => 'Күндөр боюнча';

  @override
  String get xSheetFunds => 'Жыйноолор боюнча';

  @override
  String get xTotal => 'Жыйынтык';

  @override
  String xPeriod(String from, String to) {
    return 'Мезгил: $from — $to';
  }

  @override
  String get budgetTitle => 'Смета: акча эмнеге жумшалат';

  @override
  String get budgetTotal => 'Смета боюнча жыйынтык';

  @override
  String helpingNow(int n) {
    return 'Азыр $n адам жардам берип жатат';
  }

  @override
  String get anonymousHelp => 'Аноним жардам берүү';

  @override
  String get anonymousHint =>
      'Атыңыз жана суммаңыз тизмелерде жана рейтингде көрсөтүлбөйт';

  @override
  String get lastAmountNote =>
      'Мурунку суммаңыз тандалды — дароо төлөсөңүз болот';

  @override
  String videosN(int n) {
    return '$n видео';
  }

  @override
  String get sortUrgent => 'Шашылыш';

  @override
  String get sortNew => 'Жаңы';

  @override
  String get sortAlmost => 'Дээрлик чогулду';

  @override
  String get commentsTitle => 'Комментарийлер';

  @override
  String get commentHint => 'Колдоо сөзүңүздү жазыңыз…';

  @override
  String get sendComment => 'Жөнөтүү';

  @override
  String get noComments => 'Азырынча комментарий жок. Биринчи жазыңыз!';

  @override
  String get signInToComment => 'Комментарий жазуу үчүн кириңиз';

  @override
  String get deleteComment => 'Өчүрүү';

  @override
  String get aiNameHint =>
      'Атты ИИ ойлоп тапты. Калтырсаңыз болот же өзүңүздүкүн жазыңыз.';

  @override
  String get aiNameAnother => 'ИИден башка ат';

  @override
  String get mCash => 'Накталай';

  @override
  String get payCreating => 'QR түзүлүүдө…';

  @override
  String get payWaiting =>
      'Төлөм күтүлүүдө. QRди каалаган банктын тиркемесинде сканерлеңиз же банктын шилтемесин ачыңыз.';

  @override
  String get payOpenBank => 'Банктын тиркемесинде ачуу';

  @override
  String get payTest => 'Төлөө (тест, банксыз)';

  @override
  String get payExpired => 'QR убактысы бүттү. Жаңысын түзүңүз.';

  @override
  String get payFailed =>
      'Төлөм өткөн жок. Акча кармалган жок — кайра аракет кылыңыз.';

  @override
  String get payCheck => 'Төлөдүм — текшерүү';

  @override
  String get payNotYet => 'Төлөм али келе элек. Бир мүнөт күтүңүз.';

  @override
  String payTimeLeft(int min) {
    return 'QR дагы $min мүнөт иштейт';
  }

  @override
  String vsLastMonthPct(String value) {
    return 'Өткөн айга салыштырмалуу $value';
  }

  @override
  String appStateNeedInfo(String note) {
    return 'Фонд кошумча сурайт: $note';
  }

  @override
  String appStateRejected(String note) {
    return 'Арыз четке кагылды: $note';
  }

  @override
  String get appStateApproved => 'Арыз жактырылды — чогултуу жарыяланды';

  @override
  String codeSms(int n) {
    return 'SMSтеги кодду жазыңыз ($n сан)';
  }

  @override
  String get sending => 'Жөнөтүлүүдө…';

  @override
  String get loadingEvidence => 'Файлдар жүктөлүүдө…';

  @override
  String get noFiles => 'Файл жок';

  @override
  String get retry => 'Кайталоо';

  @override
  String get signInToHelp =>
      'Жардам берүү үчүн телефон номериңиз менен кириңиз';

  @override
  String get sendMoreFiles => 'Файлдарды кошуп жөнөтүү';
}
