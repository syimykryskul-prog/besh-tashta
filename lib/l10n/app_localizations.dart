import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ky.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ky'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Беш Ташта'**
  String get appTitle;

  /// No description provided for @welcome.
  ///
  /// In ru, this message translates to:
  /// **'Добро пожаловать!'**
  String get welcome;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @navHome.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get navHome;

  /// No description provided for @navNeedy.
  ///
  /// In ru, this message translates to:
  /// **'Нуждаются'**
  String get navNeedy;

  /// No description provided for @navRating.
  ///
  /// In ru, this message translates to:
  /// **'Рейтинг'**
  String get navRating;

  /// No description provided for @navNews.
  ///
  /// In ru, this message translates to:
  /// **'Новости'**
  String get navNews;

  /// No description provided for @navCabinet.
  ///
  /// In ru, this message translates to:
  /// **'Кабинет'**
  String get navCabinet;

  /// No description provided for @heroTitle.
  ///
  /// In ru, this message translates to:
  /// **'Салам! Бирге жардам берели'**
  String get heroTitle;

  /// No description provided for @heroSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Помогите тем, кому сейчас трудно'**
  String get heroSubtitle;

  /// No description provided for @helpFund.
  ///
  /// In ru, this message translates to:
  /// **'Помочь фонду'**
  String get helpFund;

  /// No description provided for @whomToHelp.
  ///
  /// In ru, this message translates to:
  /// **'Кому помочь'**
  String get whomToHelp;

  /// No description provided for @statDonors.
  ///
  /// In ru, this message translates to:
  /// **'жертвователей'**
  String get statDonors;

  /// No description provided for @statVolunteers.
  ///
  /// In ru, this message translates to:
  /// **'волонтёров'**
  String get statVolunteers;

  /// No description provided for @statNeedy.
  ///
  /// In ru, this message translates to:
  /// **'нуждающихся'**
  String get statNeedy;

  /// No description provided for @urgentFundraisers.
  ///
  /// In ru, this message translates to:
  /// **'Срочные сборы'**
  String get urgentFundraisers;

  /// No description provided for @all.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get all;

  /// No description provided for @topDonorsMonth.
  ///
  /// In ru, this message translates to:
  /// **'Топ жертвователей месяца'**
  String get topDonorsMonth;

  /// No description provided for @fundNews.
  ///
  /// In ru, this message translates to:
  /// **'Новости фонда'**
  String get fundNews;

  /// No description provided for @urgent.
  ///
  /// In ru, this message translates to:
  /// **'Срочно'**
  String get urgent;

  /// No description provided for @collected.
  ///
  /// In ru, this message translates to:
  /// **'собрано'**
  String get collected;

  /// No description provided for @ofGoal.
  ///
  /// In ru, this message translates to:
  /// **'из {goal}'**
  String ofGoal(String goal);

  /// No description provided for @som.
  ///
  /// In ru, this message translates to:
  /// **'{amount} сом'**
  String som(String amount);

  /// No description provided for @needyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нуждаются в помощи'**
  String get needyTitle;

  /// No description provided for @searchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по имени или городу'**
  String get searchHint;

  /// No description provided for @catAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get catAll;

  /// No description provided for @catTreatment.
  ///
  /// In ru, this message translates to:
  /// **'Лечение'**
  String get catTreatment;

  /// No description provided for @catHousing.
  ///
  /// In ru, this message translates to:
  /// **'Жильё'**
  String get catHousing;

  /// No description provided for @catFood.
  ///
  /// In ru, this message translates to:
  /// **'Продукты'**
  String get catFood;

  /// No description provided for @catStudy.
  ///
  /// In ru, this message translates to:
  /// **'Учёба'**
  String get catStudy;

  /// No description provided for @verifiedByAdmin.
  ///
  /// In ru, this message translates to:
  /// **'Все заявки проверены администратором фонда'**
  String get verifiedByAdmin;

  /// No description provided for @applyForHelp.
  ///
  /// In ru, this message translates to:
  /// **'Подать заявку на помощь'**
  String get applyForHelp;

  /// No description provided for @nothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get nothingFound;

  /// No description provided for @fundraiser.
  ///
  /// In ru, this message translates to:
  /// **'Сбор'**
  String get fundraiser;

  /// No description provided for @verifiedDetails.
  ///
  /// In ru, this message translates to:
  /// **'Заявка и реквизиты проверены фондом'**
  String get verifiedDetails;

  /// No description provided for @helpedPeople.
  ///
  /// In ru, this message translates to:
  /// **'Помогли {count} человек'**
  String helpedPeople(int count);

  /// No description provided for @story.
  ///
  /// In ru, this message translates to:
  /// **'История'**
  String get story;

  /// No description provided for @transferDetails.
  ///
  /// In ru, this message translates to:
  /// **'Реквизиты для перевода'**
  String get transferDetails;

  /// No description provided for @fundAccount.
  ///
  /// In ru, this message translates to:
  /// **'Счёт фонда «Беш Ташта», назначение: {name}'**
  String fundAccount(String name);

  /// No description provided for @accountPlaceholder.
  ///
  /// In ru, this message translates to:
  /// **'[номер счёта фонда]'**
  String get accountPlaceholder;

  /// No description provided for @donateElqr.
  ///
  /// In ru, this message translates to:
  /// **'Пожертвовать через ELQR'**
  String get donateElqr;

  /// No description provided for @iTransferred.
  ///
  /// In ru, this message translates to:
  /// **'Я перевёл сам — прислать чек'**
  String get iTransferred;

  /// No description provided for @donationAmount.
  ///
  /// In ru, this message translates to:
  /// **'Сумма пожертвования'**
  String get donationAmount;

  /// No description provided for @elqrHint.
  ///
  /// In ru, this message translates to:
  /// **'Отсканируйте QR в приложении своего банка или нажмите «Оплатить». Сумма сразу попадёт в рейтинг.'**
  String get elqrHint;

  /// No description provided for @pay.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить {amount}'**
  String pay(String amount);

  /// No description provided for @close.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get close;

  /// No description provided for @sendReceipt.
  ///
  /// In ru, this message translates to:
  /// **'Прислать чек'**
  String get sendReceipt;

  /// No description provided for @receiptHint.
  ///
  /// In ru, this message translates to:
  /// **'Администратор проверит чек. После одобрения сумма засчитается в рейтинг.'**
  String get receiptHint;

  /// No description provided for @amountSom.
  ///
  /// In ru, this message translates to:
  /// **'Сумма, сом'**
  String get amountSom;

  /// No description provided for @attachReceipt.
  ///
  /// In ru, this message translates to:
  /// **'Прикрепить скриншот чека'**
  String get attachReceipt;

  /// No description provided for @receiptAttached.
  ///
  /// In ru, this message translates to:
  /// **'Скриншот прикреплён'**
  String get receiptAttached;

  /// No description provided for @sendForReview.
  ///
  /// In ru, this message translates to:
  /// **'Отправить на проверку'**
  String get sendForReview;

  /// No description provided for @thanks.
  ///
  /// In ru, this message translates to:
  /// **'Рахмат! Спасибо!'**
  String get thanks;

  /// No description provided for @thanksHint.
  ///
  /// In ru, this message translates to:
  /// **'Ваше пожертвование появится в кабинете и в рейтинге.'**
  String get thanksHint;

  /// No description provided for @myDonations.
  ///
  /// In ru, this message translates to:
  /// **'Мои пожертвования'**
  String get myDonations;

  /// No description provided for @donors.
  ///
  /// In ru, this message translates to:
  /// **'Жертвователи'**
  String get donors;

  /// No description provided for @volunteers.
  ///
  /// In ru, this message translates to:
  /// **'Волонтёры'**
  String get volunteers;

  /// No description provided for @thisMonth.
  ///
  /// In ru, this message translates to:
  /// **'Этот месяц'**
  String get thisMonth;

  /// No description provided for @allTime.
  ///
  /// In ru, this message translates to:
  /// **'За всё время'**
  String get allTime;

  /// No description provided for @monthNote.
  ///
  /// In ru, this message translates to:
  /// **'Рейтинг месяца начинается заново 1-го числа'**
  String get monthNote;

  /// No description provided for @allTimeNote.
  ///
  /// In ru, this message translates to:
  /// **'Общий рейтинг с момента открытия фонда'**
  String get allTimeNote;

  /// No description provided for @projects.
  ///
  /// In ru, this message translates to:
  /// **'{count} проектов'**
  String projects(int count);

  /// No description provided for @statuses.
  ///
  /// In ru, this message translates to:
  /// **'Статусы'**
  String get statuses;

  /// No description provided for @statusesVisible.
  ///
  /// In ru, this message translates to:
  /// **'Статусы видны всем пользователям'**
  String get statusesVisible;

  /// No description provided for @afterRegistration.
  ///
  /// In ru, this message translates to:
  /// **'после регистрации'**
  String get afterRegistration;

  /// No description provided for @moreThanSom.
  ///
  /// In ru, this message translates to:
  /// **'более {amount} сом'**
  String moreThanSom(String amount);

  /// No description provided for @moreThanProjects.
  ///
  /// In ru, this message translates to:
  /// **'более {count} проектов'**
  String moreThanProjects(int count);

  /// No description provided for @youInRating.
  ///
  /// In ru, this message translates to:
  /// **'Вы в рейтинге месяца'**
  String get youInRating;

  /// No description provided for @statusKrasavchik.
  ///
  /// In ru, this message translates to:
  /// **'Красавчик'**
  String get statusKrasavchik;

  /// No description provided for @statusSeitek.
  ///
  /// In ru, this message translates to:
  /// **'Сейтек'**
  String get statusSeitek;

  /// No description provided for @statusSemetei.
  ///
  /// In ru, this message translates to:
  /// **'Семетей'**
  String get statusSemetei;

  /// No description provided for @statusManas.
  ///
  /// In ru, this message translates to:
  /// **'Манас'**
  String get statusManas;

  /// No description provided for @donorAndVolunteer.
  ///
  /// In ru, this message translates to:
  /// **'жертвователь и волонтёр'**
  String get donorAndVolunteer;

  /// No description provided for @sinceDate.
  ///
  /// In ru, this message translates to:
  /// **'с ноября 2026'**
  String get sinceDate;

  /// No description provided for @somDonated.
  ///
  /// In ru, this message translates to:
  /// **'сом пожертвовано'**
  String get somDonated;

  /// No description provided for @projectsAsVolunteer.
  ///
  /// In ru, this message translates to:
  /// **'проекта волонтёром'**
  String get projectsAsVolunteer;

  /// No description provided for @placeInRating.
  ///
  /// In ru, this message translates to:
  /// **'место в рейтинге'**
  String get placeInRating;

  /// No description provided for @untilStatus.
  ///
  /// In ru, this message translates to:
  /// **'До статуса'**
  String get untilStatus;

  /// No description provided for @donorLeft.
  ///
  /// In ru, this message translates to:
  /// **'Жертвователь: ещё {amount} сом'**
  String donorLeft(String amount);

  /// No description provided for @volunteerLeft.
  ///
  /// In ru, this message translates to:
  /// **'Волонтёр: ещё {count} проектов'**
  String volunteerLeft(int count);

  /// No description provided for @myRoles.
  ///
  /// In ru, this message translates to:
  /// **'Мои роли'**
  String get myRoles;

  /// No description provided for @roleDonor.
  ///
  /// In ru, this message translates to:
  /// **'Жертвователь'**
  String get roleDonor;

  /// No description provided for @roleDonorHint.
  ///
  /// In ru, this message translates to:
  /// **'Помогаю деньгами и вещами'**
  String get roleDonorHint;

  /// No description provided for @roleVolunteer.
  ///
  /// In ru, this message translates to:
  /// **'Волонтёр'**
  String get roleVolunteer;

  /// No description provided for @roleVolunteerHint.
  ///
  /// In ru, this message translates to:
  /// **'Участвую в проектах фонда'**
  String get roleVolunteerHint;

  /// No description provided for @roleNeedy.
  ///
  /// In ru, this message translates to:
  /// **'Нуждающийся'**
  String get roleNeedy;

  /// No description provided for @roleNeedyHint.
  ///
  /// In ru, this message translates to:
  /// **'Нужна помощь: заявка проверяется фондом'**
  String get roleNeedyHint;

  /// No description provided for @stateCounted.
  ///
  /// In ru, this message translates to:
  /// **'Зачтено'**
  String get stateCounted;

  /// No description provided for @statePending.
  ///
  /// In ru, this message translates to:
  /// **'На проверке'**
  String get statePending;

  /// No description provided for @adminCabinet.
  ///
  /// In ru, this message translates to:
  /// **'Кабинет администратора'**
  String get adminCabinet;

  /// No description provided for @adminOnly.
  ///
  /// In ru, this message translates to:
  /// **'Виден только администраторам'**
  String get adminOnly;

  /// No description provided for @admin.
  ///
  /// In ru, this message translates to:
  /// **'Администратор'**
  String get admin;

  /// No description provided for @dashboard.
  ///
  /// In ru, this message translates to:
  /// **'Дашборд'**
  String get dashboard;

  /// No description provided for @review.
  ///
  /// In ru, this message translates to:
  /// **'Проверка · {count}'**
  String review(int count);

  /// No description provided for @collectedThisMonth.
  ///
  /// In ru, this message translates to:
  /// **'Собрано в этом месяце'**
  String get collectedThisMonth;

  /// No description provided for @vsLastMonth.
  ///
  /// In ru, this message translates to:
  /// **'+18% к прошлому месяцу'**
  String get vsLastMonth;

  /// No description provided for @activeFundraisers.
  ///
  /// In ru, this message translates to:
  /// **'Активных сборов'**
  String get activeFundraisers;

  /// No description provided for @closedFundraisers.
  ///
  /// In ru, this message translates to:
  /// **'Закрытых сборов'**
  String get closedFundraisers;

  /// No description provided for @viaElqr.
  ///
  /// In ru, this message translates to:
  /// **'Через ELQR'**
  String get viaElqr;

  /// No description provided for @byReceipts.
  ///
  /// In ru, this message translates to:
  /// **'26% по чекам'**
  String get byReceipts;

  /// No description provided for @newMembers.
  ///
  /// In ru, this message translates to:
  /// **'Новых участников'**
  String get newMembers;

  /// No description provided for @awaitingReview.
  ///
  /// In ru, this message translates to:
  /// **'Ждут проверки'**
  String get awaitingReview;

  /// No description provided for @monthlyChart.
  ///
  /// In ru, this message translates to:
  /// **'Собрано по месяцам'**
  String get monthlyChart;

  /// No description provided for @reports.
  ///
  /// In ru, this message translates to:
  /// **'Отчёты по сборам'**
  String get reports;

  /// No description provided for @open.
  ///
  /// In ru, this message translates to:
  /// **'Идёт сбор'**
  String get open;

  /// No description provided for @closed.
  ///
  /// In ru, this message translates to:
  /// **'Закрыт'**
  String get closed;

  /// No description provided for @need.
  ///
  /// In ru, this message translates to:
  /// **'Нужно'**
  String get need;

  /// No description provided for @paidOut.
  ///
  /// In ru, this message translates to:
  /// **'Передано'**
  String get paidOut;

  /// No description provided for @donorsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} жертвователей'**
  String donorsCount(int count);

  /// No description provided for @adminRule.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не публикуется и не засчитывается без вашего одобрения. Реквизиты нуждающийся может прикрепить только после вашего разрешения.'**
  String get adminRule;

  /// No description provided for @tabRequests.
  ///
  /// In ru, this message translates to:
  /// **'Заявки'**
  String get tabRequests;

  /// No description provided for @tabDetails.
  ///
  /// In ru, this message translates to:
  /// **'Реквизиты'**
  String get tabDetails;

  /// No description provided for @tabReceipts.
  ///
  /// In ru, this message translates to:
  /// **'Чеки'**
  String get tabReceipts;

  /// No description provided for @tabVolunteers.
  ///
  /// In ru, this message translates to:
  /// **'Волонтёры'**
  String get tabVolunteers;

  /// No description provided for @approve.
  ///
  /// In ru, this message translates to:
  /// **'Одобрить'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In ru, this message translates to:
  /// **'Отклонить'**
  String get reject;

  /// No description provided for @approved.
  ///
  /// In ru, this message translates to:
  /// **'Готово: одобрено'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In ru, this message translates to:
  /// **'Отклонено, автор получит причину'**
  String get rejected;

  /// No description provided for @writeNews.
  ///
  /// In ru, this message translates to:
  /// **'Написать новость'**
  String get writeNews;

  /// No description provided for @photoPlaceholder.
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get photoPlaceholder;

  /// No description provided for @prototypeNote.
  ///
  /// In ru, this message translates to:
  /// **'Прототип: данные примерные'**
  String get prototypeNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ky', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ky':
      return AppLocalizationsKy();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
