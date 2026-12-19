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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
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
  /// **'Каждый сом — чья-то надежда'**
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
  /// **'благотворителей'**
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
  /// **'Топ благотворителей месяца'**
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
  /// **'Прикрепить чек'**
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
  /// **'Благотворители'**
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
  /// **'благотворитель и волонтёр'**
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
  /// **'Благотворитель: ещё {amount} сом'**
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
  /// **'Благотворитель'**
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
  /// **'{count} благотворителей'**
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

  /// No description provided for @welcomeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Каждый сом — чья-то надежда'**
  String get welcomeTitle;

  /// No description provided for @welcomeText.
  ///
  /// In ru, this message translates to:
  /// **'Фонд «Беш Ташта» соединяет тех, кому нужна помощь, с благотворителями и волонтёрами.'**
  String get welcomeText;

  /// No description provided for @signInPhone.
  ///
  /// In ru, this message translates to:
  /// **'Войти по номеру телефона'**
  String get signInPhone;

  /// No description provided for @browseAsGuest.
  ///
  /// In ru, this message translates to:
  /// **'Смотреть без входа'**
  String get browseAsGuest;

  /// No description provided for @phoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ваш номер телефона'**
  String get phoneTitle;

  /// No description provided for @phoneHint.
  ///
  /// In ru, this message translates to:
  /// **'Мы отправим SMS с кодом подтверждения'**
  String get phoneHint;

  /// No description provided for @phoneLabel.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get phoneLabel;

  /// No description provided for @getCode.
  ///
  /// In ru, this message translates to:
  /// **'Получить код'**
  String get getCode;

  /// No description provided for @codeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Код из SMS'**
  String get codeTitle;

  /// No description provided for @codeSent.
  ///
  /// In ru, this message translates to:
  /// **'Код отправлен на {phone}'**
  String codeSent(String phone);

  /// No description provided for @codeDemo.
  ///
  /// In ru, this message translates to:
  /// **'В прототипе подойдёт любой код из 4 цифр'**
  String get codeDemo;

  /// No description provided for @confirm.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get confirm;

  /// No description provided for @resendCode.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код ещё раз'**
  String get resendCode;

  /// No description provided for @profileTitle.
  ///
  /// In ru, this message translates to:
  /// **'Расскажите о себе'**
  String get profileTitle;

  /// No description provided for @fullName.
  ///
  /// In ru, this message translates to:
  /// **'Имя и фамилия'**
  String get fullName;

  /// No description provided for @city.
  ///
  /// In ru, this message translates to:
  /// **'Город или село'**
  String get city;

  /// No description provided for @whoAreYou.
  ///
  /// In ru, this message translates to:
  /// **'Кем вы хотите быть в фонде? Можно выбрать несколько'**
  String get whoAreYou;

  /// No description provided for @showNameInRating.
  ///
  /// In ru, this message translates to:
  /// **'Показывать моё имя в рейтинге (иначе «Аноним»)'**
  String get showNameInRating;

  /// No description provided for @agreeRules.
  ///
  /// In ru, this message translates to:
  /// **'Я согласен с правилами фонда и обработкой данных'**
  String get agreeRules;

  /// No description provided for @finish.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get finish;

  /// No description provided for @next.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get next;

  /// No description provided for @applicationTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заявка на помощь'**
  String get applicationTitle;

  /// No description provided for @applicationIntro.
  ///
  /// In ru, this message translates to:
  /// **'Администратор проверит заявку и документы. Только после одобрения она появится в приложении.'**
  String get applicationIntro;

  /// No description provided for @forWhom.
  ///
  /// In ru, this message translates to:
  /// **'Кому нужна помощь'**
  String get forWhom;

  /// No description provided for @forMe.
  ///
  /// In ru, this message translates to:
  /// **'Мне'**
  String get forMe;

  /// No description provided for @forRelative.
  ///
  /// In ru, this message translates to:
  /// **'Родственнику или знакомому'**
  String get forRelative;

  /// No description provided for @needyName.
  ///
  /// In ru, this message translates to:
  /// **'Имя нуждающегося'**
  String get needyName;

  /// No description provided for @age.
  ///
  /// In ru, this message translates to:
  /// **'Возраст'**
  String get age;

  /// No description provided for @category.
  ///
  /// In ru, this message translates to:
  /// **'На что нужна помощь'**
  String get category;

  /// No description provided for @amountNeeded.
  ///
  /// In ru, this message translates to:
  /// **'Нужная сумма, сом'**
  String get amountNeeded;

  /// No description provided for @storyLabel.
  ///
  /// In ru, this message translates to:
  /// **'История: что случилось и как помогут деньги'**
  String get storyLabel;

  /// No description provided for @storyMin.
  ///
  /// In ru, this message translates to:
  /// **'Не меньше 100 знаков: {count}/100'**
  String storyMin(int count);

  /// No description provided for @evidence.
  ///
  /// In ru, this message translates to:
  /// **'Доказательства'**
  String get evidence;

  /// No description provided for @evidenceHint.
  ///
  /// In ru, this message translates to:
  /// **'Без фото, видео и документов заявку не примут. Лица детей в приложении будут размыты по вашему желанию.'**
  String get evidenceHint;

  /// No description provided for @evPhotos.
  ///
  /// In ru, this message translates to:
  /// **'Фото нуждающегося и ситуации'**
  String get evPhotos;

  /// No description provided for @evPhotosHint.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 3 фото: человек, жильё, проблема'**
  String get evPhotosHint;

  /// No description provided for @evVideo.
  ///
  /// In ru, this message translates to:
  /// **'Видеообращение'**
  String get evVideo;

  /// No description provided for @evVideoHint.
  ///
  /// In ru, this message translates to:
  /// **'До 2 минут: кто вы и что случилось'**
  String get evVideoHint;

  /// No description provided for @evDocs.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждающие документы'**
  String get evDocs;

  /// No description provided for @evDocsHint.
  ///
  /// In ru, this message translates to:
  /// **'Справка из больницы, акт о пожаре, счёт за лечение и т.п.'**
  String get evDocsHint;

  /// No description provided for @evId.
  ///
  /// In ru, this message translates to:
  /// **'Паспорт или свидетельство о рождении'**
  String get evId;

  /// No description provided for @evIdHint.
  ///
  /// In ru, this message translates to:
  /// **'Видит только администратор, никому не показывается'**
  String get evIdHint;

  /// No description provided for @required.
  ///
  /// In ru, this message translates to:
  /// **'обязательно'**
  String get required;

  /// No description provided for @add.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get add;

  /// No description provided for @addedCount.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено: {count}'**
  String addedCount(int count);

  /// No description provided for @demoFiles.
  ///
  /// In ru, this message translates to:
  /// **'В прототипе файлы имитируются'**
  String get demoFiles;

  /// No description provided for @submitApplication.
  ///
  /// In ru, this message translates to:
  /// **'Отправить заявку'**
  String get submitApplication;

  /// No description provided for @fillRequired.
  ///
  /// In ru, this message translates to:
  /// **'Заполните обязательные пункты'**
  String get fillRequired;

  /// No description provided for @applicationSent.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отправлена'**
  String get applicationSent;

  /// No description provided for @applicationSentHint.
  ///
  /// In ru, this message translates to:
  /// **'Обычно проверка занимает 1–3 дня. Мы напишем вам в приложении. Администратор может попросить дополнительные фото или документы.'**
  String get applicationSentHint;

  /// No description provided for @stepSent.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отправлена'**
  String get stepSent;

  /// No description provided for @stepReview.
  ///
  /// In ru, this message translates to:
  /// **'Проверка администратором'**
  String get stepReview;

  /// No description provided for @stepApproved.
  ///
  /// In ru, this message translates to:
  /// **'Заявка одобрена и опубликована'**
  String get stepApproved;

  /// No description provided for @stepDetails.
  ///
  /// In ru, this message translates to:
  /// **'Разрешение прикрепить реквизиты'**
  String get stepDetails;

  /// No description provided for @toHome.
  ///
  /// In ru, this message translates to:
  /// **'На главную'**
  String get toHome;

  /// No description provided for @myApplication.
  ///
  /// In ru, this message translates to:
  /// **'Моя заявка'**
  String get myApplication;

  /// No description provided for @attachments.
  ///
  /// In ru, this message translates to:
  /// **'{photos} фото · {videos} видео · {docs} док.'**
  String attachments(int photos, int videos, int docs);

  /// No description provided for @viewEvidence.
  ///
  /// In ru, this message translates to:
  /// **'Смотреть доказательства'**
  String get viewEvidence;

  /// No description provided for @requestMore.
  ///
  /// In ru, this message translates to:
  /// **'Запросить ещё'**
  String get requestMore;

  /// No description provided for @requestedMore.
  ///
  /// In ru, this message translates to:
  /// **'Запрошены доп. материалы'**
  String get requestedMore;

  /// No description provided for @requestMoreHint.
  ///
  /// In ru, this message translates to:
  /// **'Что нужно добавить?'**
  String get requestMoreHint;

  /// No description provided for @send.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get send;

  /// No description provided for @logout.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logout;

  /// No description provided for @signInToApply.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы подать заявку, войдите по номеру телефона'**
  String get signInToApply;

  /// No description provided for @statusKrasavitsa.
  ///
  /// In ru, this message translates to:
  /// **'Красавица'**
  String get statusKrasavitsa;

  /// No description provided for @gender.
  ///
  /// In ru, this message translates to:
  /// **'Пол'**
  String get gender;

  /// No description provided for @male.
  ///
  /// In ru, this message translates to:
  /// **'Мужчина'**
  String get male;

  /// No description provided for @female.
  ///
  /// In ru, this message translates to:
  /// **'Женщина'**
  String get female;

  /// No description provided for @company.
  ///
  /// In ru, this message translates to:
  /// **'Компания'**
  String get company;

  /// No description provided for @addPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Добавить фото'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Сменить фото'**
  String get changePhoto;

  /// No description provided for @aboutMe.
  ///
  /// In ru, this message translates to:
  /// **'О себе'**
  String get aboutMe;

  /// No description provided for @aboutHint.
  ///
  /// In ru, this message translates to:
  /// **'Пара слов о себе: чем занимаетесь, почему помогаете'**
  String get aboutHint;

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать профиль'**
  String get editProfile;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @ratingAll.
  ///
  /// In ru, this message translates to:
  /// **'Общий'**
  String get ratingAll;

  /// No description provided for @ratingMen.
  ///
  /// In ru, this message translates to:
  /// **'Мужчины'**
  String get ratingMen;

  /// No description provided for @ratingWomen.
  ///
  /// In ru, this message translates to:
  /// **'Женщины'**
  String get ratingWomen;

  /// No description provided for @ratingCompanies.
  ///
  /// In ru, this message translates to:
  /// **'Компании'**
  String get ratingCompanies;

  /// No description provided for @activeTab.
  ///
  /// In ru, this message translates to:
  /// **'Активные'**
  String get activeTab;

  /// No description provided for @closedTab.
  ///
  /// In ru, this message translates to:
  /// **'Закрытые'**
  String get closedTab;

  /// No description provided for @closedNote.
  ///
  /// In ru, this message translates to:
  /// **'Сюда автоматически попадают сборы, где собрана вся сумма или которые закрыл администратор'**
  String get closedNote;

  /// No description provided for @fundClosed.
  ///
  /// In ru, this message translates to:
  /// **'Сбор закрыт'**
  String get fundClosed;

  /// No description provided for @fullyCollected.
  ///
  /// In ru, this message translates to:
  /// **'Собрано 100%. Спасибо всем!'**
  String get fullyCollected;

  /// No description provided for @closeFundraiser.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть сбор'**
  String get closeFundraiser;

  /// No description provided for @notifications.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет уведомлений'**
  String get noNotifications;

  /// No description provided for @aiThanks.
  ///
  /// In ru, this message translates to:
  /// **'Слова благодарности от ИИ'**
  String get aiThanks;

  /// No description provided for @beshTashtaBalance.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} лепёшка} few{{count} лепёшки} other{{count} лепёшек}}'**
  String beshTashtaBalance(int count);

  /// No description provided for @beshTashtaRule.
  ///
  /// In ru, this message translates to:
  /// **'100 сом пожертвований = 1 лепёшка'**
  String get beshTashtaRule;

  /// No description provided for @beshTashtaEarned.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{+{count} лепёшка} few{+{count} лепёшки} other{+{count} лепёшек}}'**
  String beshTashtaEarned(int count);

  /// No description provided for @spendAtPartners.
  ///
  /// In ru, this message translates to:
  /// **'Обменять у партнёров'**
  String get spendAtPartners;

  /// No description provided for @partners.
  ///
  /// In ru, this message translates to:
  /// **'Партнёры'**
  String get partners;

  /// No description provided for @partnersIntro.
  ///
  /// In ru, this message translates to:
  /// **'Обменивайте лепёшки на скидки у партнёров фонда'**
  String get partnersIntro;

  /// No description provided for @costBt.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} лепёшка} few{{count} лепёшки} other{{count} лепёшек}}'**
  String costBt(int count);

  /// No description provided for @exchange.
  ///
  /// In ru, this message translates to:
  /// **'Обменять'**
  String get exchange;

  /// No description provided for @notEnough.
  ///
  /// In ru, this message translates to:
  /// **'Не хватает лепёшек'**
  String get notEnough;

  /// No description provided for @yourCode.
  ///
  /// In ru, this message translates to:
  /// **'Ваш код скидки'**
  String get yourCode;

  /// No description provided for @showCashier.
  ///
  /// In ru, this message translates to:
  /// **'Покажите код кассиру партнёра. Код действует 24 часа.'**
  String get showCashier;

  /// No description provided for @youHave.
  ///
  /// In ru, this message translates to:
  /// **'У вас: {count, plural, one{{count} лепёшка} few{{count} лепёшки} other{{count} лепёшек}}'**
  String youHave(int count);

  /// No description provided for @access.
  ///
  /// In ru, this message translates to:
  /// **'Доступ'**
  String get access;

  /// No description provided for @accessIntro.
  ///
  /// In ru, this message translates to:
  /// **'Кабинет администратора видят только владелец и те, кому он дал доступ'**
  String get accessIntro;

  /// No description provided for @roleOwner.
  ///
  /// In ru, this message translates to:
  /// **'Владелец'**
  String get roleOwner;

  /// No description provided for @roleEditor.
  ///
  /// In ru, this message translates to:
  /// **'Изменение'**
  String get roleEditor;

  /// No description provided for @roleViewer.
  ///
  /// In ru, this message translates to:
  /// **'Только просмотр'**
  String get roleViewer;

  /// No description provided for @addAdmin.
  ///
  /// In ru, this message translates to:
  /// **'Дать доступ'**
  String get addAdmin;

  /// No description provided for @removeAccess.
  ///
  /// In ru, this message translates to:
  /// **'Забрать доступ'**
  String get removeAccess;

  /// No description provided for @viewOnlyBanner.
  ///
  /// In ru, this message translates to:
  /// **'У вас права «Только просмотр»: изменять ничего нельзя'**
  String get viewOnlyBanner;

  /// No description provided for @openFundraiser.
  ///
  /// In ru, this message translates to:
  /// **'Открыть сбор'**
  String get openFundraiser;

  /// No description provided for @newFundraiser.
  ///
  /// In ru, this message translates to:
  /// **'Новый сбор'**
  String get newFundraiser;

  /// No description provided for @title.
  ///
  /// In ru, this message translates to:
  /// **'Название или имя'**
  String get title;

  /// No description provided for @goalSom.
  ///
  /// In ru, this message translates to:
  /// **'Цель, сом'**
  String get goalSom;

  /// No description provided for @urgentLabel.
  ///
  /// In ru, this message translates to:
  /// **'Срочный сбор'**
  String get urgentLabel;

  /// No description provided for @publishAndNotify.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать и уведомить всех'**
  String get publishAndNotify;

  /// No description provided for @newsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заголовок'**
  String get newsTitle;

  /// No description provided for @newsText.
  ///
  /// In ru, this message translates to:
  /// **'Текст новости'**
  String get newsText;

  /// No description provided for @demoOwner.
  ///
  /// In ru, this message translates to:
  /// **'Демо: войти как владелец фонда'**
  String get demoOwner;

  /// No description provided for @phoneOrName.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get phoneOrName;

  /// No description provided for @otherWays.
  ///
  /// In ru, this message translates to:
  /// **'Другие способы помочь'**
  String get otherWays;

  /// No description provided for @giveItems.
  ///
  /// In ru, this message translates to:
  /// **'Отдать вещи'**
  String get giveItems;

  /// No description provided for @giveItemsHint.
  ///
  /// In ru, this message translates to:
  /// **'Одежда, продукты, лекарства и другое'**
  String get giveItemsHint;

  /// No description provided for @giveTime.
  ///
  /// In ru, this message translates to:
  /// **'Помочь делом'**
  String get giveTime;

  /// No description provided for @giveTimeHint.
  ///
  /// In ru, this message translates to:
  /// **'Врач, юрист, репетитор, водитель'**
  String get giveTimeHint;

  /// No description provided for @mapTitle.
  ///
  /// In ru, this message translates to:
  /// **'Карта помощи'**
  String get mapTitle;

  /// No description provided for @mapHint.
  ///
  /// In ru, this message translates to:
  /// **'Нуждающиеся и пункты приёма вещей'**
  String get mapHint;

  /// No description provided for @monthlyHelp.
  ///
  /// In ru, this message translates to:
  /// **'Ежемесячная помощь'**
  String get monthlyHelp;

  /// No description provided for @monthlyHelpHint.
  ///
  /// In ru, this message translates to:
  /// **'Автоматическое пожертвование фонду раз в месяц'**
  String get monthlyHelpHint;

  /// No description provided for @itemsNeeded.
  ///
  /// In ru, this message translates to:
  /// **'Нужны вещи'**
  String get itemsNeeded;

  /// No description provided for @kindClothes.
  ///
  /// In ru, this message translates to:
  /// **'Одежда'**
  String get kindClothes;

  /// No description provided for @kindShoes.
  ///
  /// In ru, this message translates to:
  /// **'Обувь'**
  String get kindShoes;

  /// No description provided for @kindFood.
  ///
  /// In ru, this message translates to:
  /// **'Продукты'**
  String get kindFood;

  /// No description provided for @kindMedicine.
  ///
  /// In ru, this message translates to:
  /// **'Лекарства'**
  String get kindMedicine;

  /// No description provided for @kindSchool.
  ///
  /// In ru, this message translates to:
  /// **'Для школы'**
  String get kindSchool;

  /// No description provided for @kindFurniture.
  ///
  /// In ru, this message translates to:
  /// **'Мебель'**
  String get kindFurniture;

  /// No description provided for @kindTech.
  ///
  /// In ru, this message translates to:
  /// **'Техника'**
  String get kindTech;

  /// No description provided for @kindOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get kindOther;

  /// No description provided for @whatGive.
  ///
  /// In ru, this message translates to:
  /// **'Что вы отдаёте?'**
  String get whatGive;

  /// No description provided for @itemDescription.
  ///
  /// In ru, this message translates to:
  /// **'Описание: размер, количество'**
  String get itemDescription;

  /// No description provided for @condition.
  ///
  /// In ru, this message translates to:
  /// **'Состояние'**
  String get condition;

  /// No description provided for @condNew.
  ///
  /// In ru, this message translates to:
  /// **'Новое'**
  String get condNew;

  /// No description provided for @condUsed.
  ///
  /// In ru, this message translates to:
  /// **'Б/у, в хорошем состоянии'**
  String get condUsed;

  /// No description provided for @delivery.
  ///
  /// In ru, this message translates to:
  /// **'Как передать'**
  String get delivery;

  /// No description provided for @dropOff.
  ///
  /// In ru, this message translates to:
  /// **'Привезу в пункт фонда'**
  String get dropOff;

  /// No description provided for @pickup.
  ///
  /// In ru, this message translates to:
  /// **'Пусть заберёт волонтёр'**
  String get pickup;

  /// No description provided for @addItemPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Добавить фото вещи'**
  String get addItemPhoto;

  /// No description provided for @photosAdded.
  ///
  /// In ru, this message translates to:
  /// **'Фото: {count}'**
  String photosAdded(int count);

  /// No description provided for @forFundraiser.
  ///
  /// In ru, this message translates to:
  /// **'Для сбора: {name}'**
  String forFundraiser(String name);

  /// No description provided for @toFund.
  ///
  /// In ru, this message translates to:
  /// **'Фонду (кому нужнее)'**
  String get toFund;

  /// No description provided for @itemSent.
  ///
  /// In ru, this message translates to:
  /// **'Спасибо! Фонд проверит вещь и свяжется с вами. Когда её примут, стоимость засчитается в рейтинг и в лепёшки.'**
  String get itemSent;

  /// No description provided for @myItems.
  ///
  /// In ru, this message translates to:
  /// **'Мои вещи'**
  String get myItems;

  /// No description provided for @offerPending.
  ///
  /// In ru, this message translates to:
  /// **'На проверке'**
  String get offerPending;

  /// No description provided for @offerAccepted.
  ///
  /// In ru, this message translates to:
  /// **'Принято фондом'**
  String get offerAccepted;

  /// No description provided for @offerDelivered.
  ///
  /// In ru, this message translates to:
  /// **'Передано нуждающемуся'**
  String get offerDelivered;

  /// No description provided for @offerRejected.
  ///
  /// In ru, this message translates to:
  /// **'Отклонено'**
  String get offerRejected;

  /// No description provided for @dropPoints.
  ///
  /// In ru, this message translates to:
  /// **'Пункты приёма'**
  String get dropPoints;

  /// No description provided for @skillDoctor.
  ///
  /// In ru, this message translates to:
  /// **'Врач'**
  String get skillDoctor;

  /// No description provided for @skillLawyer.
  ///
  /// In ru, this message translates to:
  /// **'Юрист'**
  String get skillLawyer;

  /// No description provided for @skillTutor.
  ///
  /// In ru, this message translates to:
  /// **'Репетитор'**
  String get skillTutor;

  /// No description provided for @skillDriver.
  ///
  /// In ru, this message translates to:
  /// **'Водитель'**
  String get skillDriver;

  /// No description provided for @skillOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get skillOther;

  /// No description provided for @whatCanYouDo.
  ///
  /// In ru, this message translates to:
  /// **'Чем вы можете помочь?'**
  String get whatCanYouDo;

  /// No description provided for @serviceText.
  ///
  /// In ru, this message translates to:
  /// **'Коротко о себе и опыте'**
  String get serviceText;

  /// No description provided for @hoursPerMonth.
  ///
  /// In ru, this message translates to:
  /// **'Часов в месяц'**
  String get hoursPerMonth;

  /// No description provided for @serviceSent.
  ///
  /// In ru, this message translates to:
  /// **'Спасибо! Фонд свяжется с вами, когда понадобится ваша помощь.'**
  String get serviceSent;

  /// No description provided for @monthly.
  ///
  /// In ru, this message translates to:
  /// **'Каждый месяц'**
  String get monthly;

  /// No description provided for @monthlyNote.
  ///
  /// In ru, this message translates to:
  /// **'Сумма списывается раз в месяц. Отменить можно в кабинете.'**
  String get monthlyNote;

  /// No description provided for @inHonor.
  ///
  /// In ru, this message translates to:
  /// **'В честь человека'**
  String get inHonor;

  /// No description provided for @honoreeName.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get honoreeName;

  /// No description provided for @occBirthday.
  ///
  /// In ru, this message translates to:
  /// **'День рождения'**
  String get occBirthday;

  /// No description provided for @occMemory.
  ///
  /// In ru, this message translates to:
  /// **'Светлая память'**
  String get occMemory;

  /// No description provided for @occThanks.
  ///
  /// In ru, this message translates to:
  /// **'Благодарность'**
  String get occThanks;

  /// No description provided for @honorDone.
  ///
  /// In ru, this message translates to:
  /// **'Пожертвование сделано в честь: {name}'**
  String honorDone(String name);

  /// No description provided for @subscriptionActive.
  ///
  /// In ru, this message translates to:
  /// **'Вы помогаете {amount} каждый месяц'**
  String subscriptionActive(String amount);

  /// No description provided for @cancelSubscription.
  ///
  /// In ru, this message translates to:
  /// **'Отменить подписку'**
  String get cancelSubscription;

  /// No description provided for @startSubscription.
  ///
  /// In ru, this message translates to:
  /// **'Оформить'**
  String get startSubscription;

  /// No description provided for @subscriptionStarted.
  ///
  /// In ru, this message translates to:
  /// **'Спасибо! Ежемесячная помощь оформлена.'**
  String get subscriptionStarted;

  /// No description provided for @share.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться'**
  String get share;

  /// No description provided for @copyLink.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать ссылку'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In ru, this message translates to:
  /// **'Ссылка скопирована'**
  String get linkCopied;

  /// No description provided for @shareText.
  ///
  /// In ru, this message translates to:
  /// **'Помогите: {name}. Сбор фонда «Беш Ташта»: {url}'**
  String shareText(String name, String url);

  /// No description provided for @fundReport.
  ///
  /// In ru, this message translates to:
  /// **'Отчёт: куда ушли деньги'**
  String get fundReport;

  /// No description provided for @noReportYet.
  ///
  /// In ru, this message translates to:
  /// **'После покупки фонд опубликует отчёт с фото и чеками.'**
  String get noReportYet;

  /// No description provided for @addReport.
  ///
  /// In ru, this message translates to:
  /// **'Отчёт по сбору'**
  String get addReport;

  /// No description provided for @reportText.
  ///
  /// In ru, this message translates to:
  /// **'Что купили или сделали'**
  String get reportText;

  /// No description provided for @attachReceiptsPhotos.
  ///
  /// In ru, this message translates to:
  /// **'Прикрепить фото и чеки'**
  String get attachReceiptsPhotos;

  /// No description provided for @publish.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать'**
  String get publish;

  /// No description provided for @chooseFundraiser.
  ///
  /// In ru, this message translates to:
  /// **'Выберите сбор'**
  String get chooseFundraiser;

  /// No description provided for @photosAndReceipts.
  ///
  /// In ru, this message translates to:
  /// **'{count} фото и чеков'**
  String photosAndReceipts(int count);

  /// No description provided for @goodsAndServices.
  ///
  /// In ru, this message translates to:
  /// **'Вещи и услуги'**
  String get goodsAndServices;

  /// No description provided for @itemsTab.
  ///
  /// In ru, this message translates to:
  /// **'Вещи'**
  String get itemsTab;

  /// No description provided for @servicesTab.
  ///
  /// In ru, this message translates to:
  /// **'Услуги'**
  String get servicesTab;

  /// No description provided for @markDelivered.
  ///
  /// In ru, this message translates to:
  /// **'Передано'**
  String get markDelivered;

  /// No description provided for @estimateValue.
  ///
  /// In ru, this message translates to:
  /// **'Оценка в сомах (засчитается в рейтинг)'**
  String get estimateValue;

  /// No description provided for @needyOnMap.
  ///
  /// In ru, this message translates to:
  /// **'Нуждающиеся'**
  String get needyOnMap;

  /// No description provided for @mapDemoNote.
  ///
  /// In ru, this message translates to:
  /// **'В прототипе это схема. В приложении будет настоящая карта.'**
  String get mapDemoNote;

  /// No description provided for @hoursN.
  ///
  /// In ru, this message translates to:
  /// **'{count} ч в месяц'**
  String hoursN(int count);

  /// No description provided for @contact.
  ///
  /// In ru, this message translates to:
  /// **'Связаться'**
  String get contact;

  /// No description provided for @valueSom.
  ///
  /// In ru, this message translates to:
  /// **'Оценка: {amount}'**
  String valueSom(String amount);

  /// No description provided for @reportProblem.
  ///
  /// In ru, this message translates to:
  /// **'Пожаловаться на сбор'**
  String get reportProblem;

  /// No description provided for @complaintTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что не так со сбором?'**
  String get complaintTitle;

  /// No description provided for @reasonFraud.
  ///
  /// In ru, this message translates to:
  /// **'Похоже на мошенничество'**
  String get reasonFraud;

  /// No description provided for @reasonFalse.
  ///
  /// In ru, this message translates to:
  /// **'Неверная информация'**
  String get reasonFalse;

  /// No description provided for @reasonHelped.
  ///
  /// In ru, this message translates to:
  /// **'Человеку уже помогли'**
  String get reasonHelped;

  /// No description provided for @reasonOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get reasonOther;

  /// No description provided for @complaintComment.
  ///
  /// In ru, this message translates to:
  /// **'Подробнее (необязательно)'**
  String get complaintComment;

  /// No description provided for @complaintSent.
  ///
  /// In ru, this message translates to:
  /// **'Жалоба отправлена. Администратор проверит сбор.'**
  String get complaintSent;

  /// No description provided for @complaints.
  ///
  /// In ru, this message translates to:
  /// **'Жалобы'**
  String get complaints;

  /// No description provided for @allGood.
  ///
  /// In ru, this message translates to:
  /// **'Всё в порядке'**
  String get allGood;

  /// No description provided for @resolved.
  ///
  /// In ru, this message translates to:
  /// **'Проверено'**
  String get resolved;

  /// No description provided for @noComplaints.
  ///
  /// In ru, this message translates to:
  /// **'Жалоб нет'**
  String get noComplaints;

  /// No description provided for @companyName.
  ///
  /// In ru, this message translates to:
  /// **'Название компании'**
  String get companyName;

  /// No description provided for @inn.
  ///
  /// In ru, this message translates to:
  /// **'ИНН (14 цифр)'**
  String get inn;

  /// No description provided for @contactPerson.
  ///
  /// In ru, this message translates to:
  /// **'Контактное лицо'**
  String get contactPerson;

  /// No description provided for @companyLogo.
  ///
  /// In ru, this message translates to:
  /// **'Логотип компании'**
  String get companyLogo;

  /// No description provided for @aboutCompany.
  ///
  /// In ru, this message translates to:
  /// **'О компании'**
  String get aboutCompany;

  /// No description provided for @companyHint.
  ///
  /// In ru, this message translates to:
  /// **'Компания попадёт в рейтинг компаний'**
  String get companyHint;

  /// No description provided for @innLabel.
  ///
  /// In ru, this message translates to:
  /// **'ИНН: {inn}'**
  String innLabel(String inn);

  /// No description provided for @complaintsN.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} жалоба} few{{count} жалобы} other{{count} жалоб}}'**
  String complaintsN(int count);

  /// No description provided for @complaintsRule.
  ///
  /// In ru, this message translates to:
  /// **'Сбор попадает на проверку администратору, когда жалоб больше 100. Если жалоб больше 1000, сбор удаляется автоматически, а собранные деньги переходят в фонд.'**
  String get complaintsRule;

  /// No description provided for @underReview.
  ///
  /// In ru, this message translates to:
  /// **'На проверке'**
  String get underReview;

  /// No description provided for @removedFundraisers.
  ///
  /// In ru, this message translates to:
  /// **'Удалённые сборы'**
  String get removedFundraisers;

  /// No description provided for @removeFundraiser.
  ///
  /// In ru, this message translates to:
  /// **'Удалить сбор'**
  String get removeFundraiser;

  /// No description provided for @removedAuto.
  ///
  /// In ru, this message translates to:
  /// **'Удалён автоматически: больше 1000 жалоб'**
  String get removedAuto;

  /// No description provided for @removedByAdmin.
  ///
  /// In ru, this message translates to:
  /// **'Удалён администратором после проверки'**
  String get removedByAdmin;

  /// No description provided for @movedToFund.
  ///
  /// In ru, this message translates to:
  /// **'{amount} передано в фонд'**
  String movedToFund(String amount);

  /// No description provided for @alreadyComplained.
  ///
  /// In ru, this message translates to:
  /// **'Вы уже пожаловались на этот сбор'**
  String get alreadyComplained;

  /// No description provided for @fundraiserRemoved.
  ///
  /// In ru, this message translates to:
  /// **'Сбор удалён. Собранные деньги переданы в фонд и пойдут другим нуждающимся.'**
  String get fundraiserRemoved;

  /// No description provided for @belowThreshold.
  ///
  /// In ru, this message translates to:
  /// **'Ещё {count} сборов с жалобами (меньше 100)'**
  String belowThreshold(int count);

  /// No description provided for @helpedShort.
  ///
  /// In ru, this message translates to:
  /// **'помогли'**
  String get helpedShort;

  /// No description provided for @togetherCollected.
  ///
  /// In ru, this message translates to:
  /// **'Вместе мы уже собрали'**
  String get togetherCollected;

  /// No description provided for @helpFundElqr.
  ///
  /// In ru, this message translates to:
  /// **'Помочь фонду через ELQR'**
  String get helpFundElqr;

  /// No description provided for @verifiedByFund.
  ///
  /// In ru, this message translates to:
  /// **'Проверено фондом'**
  String get verifiedByFund;

  /// No description provided for @remainingLabel.
  ///
  /// In ru, this message translates to:
  /// **'осталось'**
  String get remainingLabel;

  /// No description provided for @daysLabel.
  ///
  /// In ru, this message translates to:
  /// **'дней'**
  String get daysLabel;

  /// No description provided for @donate.
  ///
  /// In ru, this message translates to:
  /// **'Пожертвовать'**
  String get donate;

  /// No description provided for @yourPlace.
  ///
  /// In ru, this message translates to:
  /// **'Ваше место'**
  String get yourPlace;

  /// No description provided for @pendingReviewN.
  ///
  /// In ru, this message translates to:
  /// **'{count} ждут проверки'**
  String pendingReviewN(int count);

  /// No description provided for @payDay.
  ///
  /// In ru, this message translates to:
  /// **'День пожертвования и напоминания'**
  String get payDay;

  /// No description provided for @dayOfMonth.
  ///
  /// In ru, this message translates to:
  /// **'{day}-го числа'**
  String dayOfMonth(int day);

  /// No description provided for @subscriptionDayNote.
  ///
  /// In ru, this message translates to:
  /// **'Каждый месяц {day}-го числа напомним вам о пожертвовании'**
  String subscriptionDayNote(int day);

  /// No description provided for @logoutConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get logoutConfirm;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @searchUserHint.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона или имя'**
  String get searchUserHint;

  /// No description provided for @alreadyStaff.
  ///
  /// In ru, this message translates to:
  /// **'Уже сотрудник'**
  String get alreadyStaff;

  /// No description provided for @noUsersFound.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь не найден. Сотрудником можно сделать только зарегистрированного пользователя.'**
  String get noUsersFound;

  /// No description provided for @grantAccess.
  ///
  /// In ru, this message translates to:
  /// **'Дать доступ'**
  String get grantAccess;

  /// No description provided for @chooseStaff.
  ///
  /// In ru, this message translates to:
  /// **'Выберите сотрудника из пользователей'**
  String get chooseStaff;

  /// No description provided for @darkTheme.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная тема (ночь)'**
  String get darkTheme;

  /// No description provided for @darkThemeHint.
  ///
  /// In ru, this message translates to:
  /// **'Удобно вечером и бережёт глаза'**
  String get darkThemeHint;

  /// No description provided for @appearance.
  ///
  /// In ru, this message translates to:
  /// **'Оформление'**
  String get appearance;

  /// No description provided for @auction.
  ///
  /// In ru, this message translates to:
  /// **'Аукцион добра'**
  String get auction;

  /// No description provided for @auctionHint.
  ///
  /// In ru, this message translates to:
  /// **'Вещи известных людей. Все деньги — на благотворительность'**
  String get auctionHint;

  /// No description provided for @auctionActive.
  ///
  /// In ru, this message translates to:
  /// **'Идут торги'**
  String get auctionActive;

  /// No description provided for @auctionFinished.
  ///
  /// In ru, this message translates to:
  /// **'Завершённые'**
  String get auctionFinished;

  /// No description provided for @currentBid.
  ///
  /// In ru, this message translates to:
  /// **'Текущая ставка'**
  String get currentBid;

  /// No description provided for @startPriceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Стартовая цена'**
  String get startPriceLabel;

  /// No description provided for @bidsCount.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, =0{нет ставок} one{{n} ставка} few{{n} ставки} other{{n} ставок}}'**
  String bidsCount(int n);

  /// No description provided for @timeLeftDays.
  ///
  /// In ru, this message translates to:
  /// **'осталось {d} д {h} ч'**
  String timeLeftDays(int d, int h);

  /// No description provided for @timeLeftHours.
  ///
  /// In ru, this message translates to:
  /// **'осталось {h} ч {m} мин'**
  String timeLeftHours(int h, int m);

  /// No description provided for @auctionEnded.
  ///
  /// In ru, this message translates to:
  /// **'Торги завершены'**
  String get auctionEnded;

  /// No description provided for @fromOwner.
  ///
  /// In ru, this message translates to:
  /// **'От: {name}'**
  String fromOwner(String name);

  /// No description provided for @moneyGoesTo.
  ///
  /// In ru, this message translates to:
  /// **'Куда пойдут деньги'**
  String get moneyGoesTo;

  /// No description provided for @toFundGeneral.
  ///
  /// In ru, this message translates to:
  /// **'В фонд «Беш Ташта», кому нужнее'**
  String get toFundGeneral;

  /// No description provided for @bidHistory.
  ///
  /// In ru, this message translates to:
  /// **'История ставок'**
  String get bidHistory;

  /// No description provided for @noBidsYet.
  ///
  /// In ru, this message translates to:
  /// **'Ставок пока нет — станьте первым!'**
  String get noBidsYet;

  /// No description provided for @placeBid.
  ///
  /// In ru, this message translates to:
  /// **'Сделать ставку'**
  String get placeBid;

  /// No description provided for @yourBid.
  ///
  /// In ru, this message translates to:
  /// **'Ваша ставка, сом'**
  String get yourBid;

  /// No description provided for @minBidNote.
  ///
  /// In ru, this message translates to:
  /// **'Минимум {sum} сом · шаг {step} сом'**
  String minBidNote(String sum, String step);

  /// No description provided for @bidPlaced.
  ///
  /// In ru, this message translates to:
  /// **'Ставка принята! Вы лидируете.'**
  String get bidPlaced;

  /// No description provided for @bidTooLow.
  ///
  /// In ru, this message translates to:
  /// **'Ставка меньше минимальной'**
  String get bidTooLow;

  /// No description provided for @signInToBid.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы делать ставки, войдите или зарегистрируйтесь'**
  String get signInToBid;

  /// No description provided for @youLead.
  ///
  /// In ru, this message translates to:
  /// **'Вы лидируете'**
  String get youLead;

  /// No description provided for @youWon.
  ///
  /// In ru, this message translates to:
  /// **'Вы выиграли! Оплатите лот'**
  String get youWon;

  /// No description provided for @payLot.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить {sum} сом через ELQR'**
  String payLot(String sum);

  /// No description provided for @lotPaid.
  ///
  /// In ru, this message translates to:
  /// **'Оплачено. Деньги переданы на благотворительность'**
  String get lotPaid;

  /// No description provided for @winnerIs.
  ///
  /// In ru, this message translates to:
  /// **'Победитель: {name} — {sum} сом'**
  String winnerIs(String name, String sum);

  /// No description provided for @noWinner.
  ///
  /// In ru, this message translates to:
  /// **'Ставок не было'**
  String get noWinner;

  /// No description provided for @finishAuction.
  ///
  /// In ru, this message translates to:
  /// **'Завершить торги'**
  String get finishAuction;

  /// No description provided for @finishAuctionConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Завершить торги сейчас? Победит последняя ставка.'**
  String get finishAuctionConfirm;

  /// No description provided for @newLot.
  ///
  /// In ru, this message translates to:
  /// **'Выставить лот на аукцион'**
  String get newLot;

  /// No description provided for @lotTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что за вещь'**
  String get lotTitle;

  /// No description provided for @lotOwner.
  ///
  /// In ru, this message translates to:
  /// **'Чья вещь (известный человек)'**
  String get lotOwner;

  /// No description provided for @lotStory.
  ///
  /// In ru, this message translates to:
  /// **'История вещи'**
  String get lotStory;

  /// No description provided for @lotStart.
  ///
  /// In ru, this message translates to:
  /// **'Стартовая цена, сом'**
  String get lotStart;

  /// No description provided for @lotStep.
  ///
  /// In ru, this message translates to:
  /// **'Шаг ставки, сом'**
  String get lotStep;

  /// No description provided for @lotDays.
  ///
  /// In ru, this message translates to:
  /// **'Сколько дней идут торги'**
  String get lotDays;

  /// No description provided for @daysN.
  ///
  /// In ru, this message translates to:
  /// **'{n} дн.'**
  String daysN(int n);

  /// No description provided for @auctionRules.
  ///
  /// In ru, this message translates to:
  /// **'Лоты выставляет только фонд. Ставки могут делать все зарегистрированные пользователи. Побеждает самая высокая ставка в момент окончания. Победитель оплачивает через ELQR — деньги идут на благотворительность и засчитываются в рейтинг и лепёшки.'**
  String get auctionRules;

  /// No description provided for @raisedByAuction.
  ///
  /// In ru, this message translates to:
  /// **'Собрано на аукционе'**
  String get raisedByAuction;

  /// No description provided for @openAuction.
  ///
  /// In ru, this message translates to:
  /// **'Смотреть лоты'**
  String get openAuction;

  /// No description provided for @helpBtn.
  ///
  /// In ru, this message translates to:
  /// **'Помочь'**
  String get helpBtn;

  /// No description provided for @users.
  ///
  /// In ru, this message translates to:
  /// **'Пользователи'**
  String get users;

  /// No description provided for @usersHint.
  ///
  /// In ru, this message translates to:
  /// **'Предупреждения и блокировка'**
  String get usersHint;

  /// No description provided for @warnUser.
  ///
  /// In ru, this message translates to:
  /// **'Предупредить'**
  String get warnUser;

  /// No description provided for @warningsCount.
  ///
  /// In ru, this message translates to:
  /// **'Предупреждений: {n} из 2'**
  String warningsCount(int n);

  /// No description provided for @blockUser.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать'**
  String get blockUser;

  /// No description provided for @blockNow.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать сразу'**
  String get blockNow;

  /// No description provided for @unblockUser.
  ///
  /// In ru, this message translates to:
  /// **'Разблокировать'**
  String get unblockUser;

  /// No description provided for @blockedLabel.
  ///
  /// In ru, this message translates to:
  /// **'Заблокирован'**
  String get blockedLabel;

  /// No description provided for @warnReason.
  ///
  /// In ru, this message translates to:
  /// **'Причина (пользователь увидит её)'**
  String get warnReason;

  /// No description provided for @warnTitle.
  ///
  /// In ru, this message translates to:
  /// **'Предупреждение: {name}'**
  String warnTitle(String name);

  /// No description provided for @blockConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать {name}? Он не сможет помогать, делать ставки, подавать заявки и жалобы.'**
  String blockConfirm(String name);

  /// No description provided for @moderationRules.
  ///
  /// In ru, this message translates to:
  /// **'Сначала 2 предупреждения, после них — блокировка. Заблокированный пользователь не может помогать, делать ставки, подавать заявки и жалобы. Разблокировка обнуляет предупреждения.'**
  String get moderationRules;

  /// No description provided for @youAreBlocked.
  ///
  /// In ru, this message translates to:
  /// **'Ваш аккаунт заблокирован администратором фонда'**
  String get youAreBlocked;

  /// No description provided for @warnedSnack.
  ///
  /// In ru, this message translates to:
  /// **'Предупреждение отправлено ({n} из 2)'**
  String warnedSnack(int n);

  /// No description provided for @reportsByDay.
  ///
  /// In ru, this message translates to:
  /// **'Отчёты по дням'**
  String get reportsByDay;

  /// No description provided for @reportsByDayHint.
  ///
  /// In ru, this message translates to:
  /// **'Приход, расход и выгрузка в Excel'**
  String get reportsByDayHint;

  /// No description provided for @periodToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get periodToday;

  /// No description provided for @periodYesterday.
  ///
  /// In ru, this message translates to:
  /// **'Вчера'**
  String get periodYesterday;

  /// No description provided for @period7.
  ///
  /// In ru, this message translates to:
  /// **'7 дней'**
  String get period7;

  /// No description provided for @period30.
  ///
  /// In ru, this message translates to:
  /// **'30 дней'**
  String get period30;

  /// No description provided for @pickDay.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать день'**
  String get pickDay;

  /// No description provided for @pickRange.
  ///
  /// In ru, this message translates to:
  /// **'Период'**
  String get pickRange;

  /// No description provided for @allFundraisers.
  ///
  /// In ru, this message translates to:
  /// **'Все сборы'**
  String get allFundraisers;

  /// No description provided for @generalFund.
  ///
  /// In ru, this message translates to:
  /// **'Общий фонд'**
  String get generalFund;

  /// No description provided for @incomeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Приход'**
  String get incomeLabel;

  /// No description provided for @expenseLabel.
  ///
  /// In ru, this message translates to:
  /// **'Расход'**
  String get expenseLabel;

  /// No description provided for @balanceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Остаток'**
  String get balanceLabel;

  /// No description provided for @operationsCount.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{{n} операция} few{{n} операции} other{{n} операций}}'**
  String operationsCount(int n);

  /// No description provided for @noOperations.
  ///
  /// In ru, this message translates to:
  /// **'За эти дни операций нет'**
  String get noOperations;

  /// No description provided for @exportExcel.
  ///
  /// In ru, this message translates to:
  /// **'Выгрузить в Excel'**
  String get exportExcel;

  /// No description provided for @excelSaved.
  ///
  /// In ru, this message translates to:
  /// **'Файл {name} сохранён'**
  String excelSaved(String name);

  /// No description provided for @addExpense.
  ///
  /// In ru, this message translates to:
  /// **'Добавить расход'**
  String get addExpense;

  /// No description provided for @expenseKind.
  ///
  /// In ru, this message translates to:
  /// **'Вид расхода'**
  String get expenseKind;

  /// No description provided for @expenseNote.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get expenseNote;

  /// No description provided for @expenseAmount.
  ///
  /// In ru, this message translates to:
  /// **'Сумма, сом'**
  String get expenseAmount;

  /// No description provided for @expenseDate.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get expenseDate;

  /// No description provided for @expenseFund.
  ///
  /// In ru, this message translates to:
  /// **'Сбор (если расход по сбору)'**
  String get expenseFund;

  /// No description provided for @receiptsN.
  ///
  /// In ru, this message translates to:
  /// **'Чеков: {n}'**
  String receiptsN(int n);

  /// No description provided for @expenseAdded.
  ///
  /// In ru, this message translates to:
  /// **'Расход добавлен'**
  String get expenseAdded;

  /// No description provided for @expPayout.
  ///
  /// In ru, this message translates to:
  /// **'Выплата по сбору'**
  String get expPayout;

  /// No description provided for @expPurchase.
  ///
  /// In ru, this message translates to:
  /// **'Покупка'**
  String get expPurchase;

  /// No description provided for @expTransport.
  ///
  /// In ru, this message translates to:
  /// **'Транспорт и доставка'**
  String get expTransport;

  /// No description provided for @expRent.
  ///
  /// In ru, this message translates to:
  /// **'Аренда'**
  String get expRent;

  /// No description provided for @expSalary.
  ///
  /// In ru, this message translates to:
  /// **'Зарплата'**
  String get expSalary;

  /// No description provided for @expBankFee.
  ///
  /// In ru, this message translates to:
  /// **'Комиссия банка'**
  String get expBankFee;

  /// No description provided for @expOther.
  ///
  /// In ru, this message translates to:
  /// **'Прочие расходы'**
  String get expOther;

  /// No description provided for @mElqr.
  ///
  /// In ru, this message translates to:
  /// **'ELQR'**
  String get mElqr;

  /// No description provided for @mReceipt.
  ///
  /// In ru, this message translates to:
  /// **'Перевод с чеком'**
  String get mReceipt;

  /// No description provided for @mItems.
  ///
  /// In ru, this message translates to:
  /// **'Вещи (оценка)'**
  String get mItems;

  /// No description provided for @mAuction.
  ///
  /// In ru, this message translates to:
  /// **'Аукцион'**
  String get mAuction;

  /// No description provided for @mMonthly.
  ///
  /// In ru, this message translates to:
  /// **'Ежемесячно'**
  String get mMonthly;

  /// No description provided for @xDate.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get xDate;

  /// No description provided for @xTime.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get xTime;

  /// No description provided for @xFund.
  ///
  /// In ru, this message translates to:
  /// **'Сбор'**
  String get xFund;

  /// No description provided for @xWho.
  ///
  /// In ru, this message translates to:
  /// **'Благотворитель'**
  String get xWho;

  /// No description provided for @xMethod.
  ///
  /// In ru, this message translates to:
  /// **'Способ'**
  String get xMethod;

  /// No description provided for @xSum.
  ///
  /// In ru, this message translates to:
  /// **'Сумма, сом'**
  String get xSum;

  /// No description provided for @xAddedBy.
  ///
  /// In ru, this message translates to:
  /// **'Добавил'**
  String get xAddedBy;

  /// No description provided for @xCount.
  ///
  /// In ru, this message translates to:
  /// **'Операций'**
  String get xCount;

  /// No description provided for @xSheetDays.
  ///
  /// In ru, this message translates to:
  /// **'По дням'**
  String get xSheetDays;

  /// No description provided for @xSheetFunds.
  ///
  /// In ru, this message translates to:
  /// **'По сборам'**
  String get xSheetFunds;

  /// No description provided for @xTotal.
  ///
  /// In ru, this message translates to:
  /// **'Итого'**
  String get xTotal;

  /// No description provided for @xPeriod.
  ///
  /// In ru, this message translates to:
  /// **'Период: {from} — {to}'**
  String xPeriod(String from, String to);

  /// No description provided for @budgetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Смета: на что пойдут деньги'**
  String get budgetTitle;

  /// No description provided for @budgetTotal.
  ///
  /// In ru, this message translates to:
  /// **'Итого по смете'**
  String get budgetTotal;

  /// No description provided for @helpingNow.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{Сейчас помогает {n} человек} few{Сейчас помогают {n} человека} other{Сейчас помогают {n} человек}}'**
  String helpingNow(int n);

  /// No description provided for @anonymousHelp.
  ///
  /// In ru, this message translates to:
  /// **'Помочь анонимно'**
  String get anonymousHelp;

  /// No description provided for @anonymousHint.
  ///
  /// In ru, this message translates to:
  /// **'Ваше имя и сумму не покажут в списках и рейтинге'**
  String get anonymousHint;

  /// No description provided for @lastAmountNote.
  ///
  /// In ru, this message translates to:
  /// **'Выбрана ваша прошлая сумма — можно сразу оплатить'**
  String get lastAmountNote;

  /// No description provided for @videosN.
  ///
  /// In ru, this message translates to:
  /// **'{n} видео'**
  String videosN(int n);

  /// No description provided for @sortUrgent.
  ///
  /// In ru, this message translates to:
  /// **'Срочные'**
  String get sortUrgent;

  /// No description provided for @sortNew.
  ///
  /// In ru, this message translates to:
  /// **'Новые'**
  String get sortNew;

  /// No description provided for @sortAlmost.
  ///
  /// In ru, this message translates to:
  /// **'Почти собраны'**
  String get sortAlmost;

  /// No description provided for @commentsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Комментарии'**
  String get commentsTitle;

  /// No description provided for @commentHint.
  ///
  /// In ru, this message translates to:
  /// **'Напишите слова поддержки…'**
  String get commentHint;

  /// No description provided for @sendComment.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get sendComment;

  /// No description provided for @noComments.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет комментариев. Напишите первым!'**
  String get noComments;

  /// No description provided for @signInToComment.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы писать комментарии, войдите'**
  String get signInToComment;

  /// No description provided for @deleteComment.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get deleteComment;

  /// No description provided for @aiNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Имя придумал ИИ. Можно оставить его или написать своё.'**
  String get aiNameHint;

  /// No description provided for @aiNameAnother.
  ///
  /// In ru, this message translates to:
  /// **'Другое имя от ИИ'**
  String get aiNameAnother;

  /// No description provided for @mCash.
  ///
  /// In ru, this message translates to:
  /// **'Наличные'**
  String get mCash;

  /// No description provided for @payCreating.
  ///
  /// In ru, this message translates to:
  /// **'Создаём QR…'**
  String get payCreating;

  /// No description provided for @payWaiting.
  ///
  /// In ru, this message translates to:
  /// **'Ждём оплату. Отсканируйте QR в приложении любого банка или откройте ссылку банка.'**
  String get payWaiting;

  /// No description provided for @payOpenBank.
  ///
  /// In ru, this message translates to:
  /// **'Открыть в приложении банка'**
  String get payOpenBank;

  /// No description provided for @payTest.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить (тест, без банка)'**
  String get payTest;

  /// No description provided for @payExpired.
  ///
  /// In ru, this message translates to:
  /// **'Время QR вышло. Создайте новый.'**
  String get payExpired;

  /// No description provided for @payFailed.
  ///
  /// In ru, this message translates to:
  /// **'Оплата не прошла. Деньги не списаны — попробуйте ещё раз.'**
  String get payFailed;

  /// No description provided for @payCheck.
  ///
  /// In ru, this message translates to:
  /// **'Я оплатил — проверить'**
  String get payCheck;

  /// No description provided for @payNotYet.
  ///
  /// In ru, this message translates to:
  /// **'Оплата ещё не пришла. Подождите минуту.'**
  String get payNotYet;

  /// No description provided for @payTimeLeft.
  ///
  /// In ru, this message translates to:
  /// **'QR действует ещё {min} мин'**
  String payTimeLeft(int min);

  /// No description provided for @vsLastMonthPct.
  ///
  /// In ru, this message translates to:
  /// **'{value} к прошлому месяцу'**
  String vsLastMonthPct(String value);

  /// No description provided for @appStateNeedInfo.
  ///
  /// In ru, this message translates to:
  /// **'Фонд просит дослать: {note}'**
  String appStateNeedInfo(String note);

  /// No description provided for @appStateRejected.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отклонена: {note}'**
  String appStateRejected(String note);

  /// No description provided for @appStateApproved.
  ///
  /// In ru, this message translates to:
  /// **'Заявка одобрена — сбор опубликован'**
  String get appStateApproved;

  /// No description provided for @codeSms.
  ///
  /// In ru, this message translates to:
  /// **'Введите код из SMS ({n} цифр)'**
  String codeSms(int n);

  /// No description provided for @sending.
  ///
  /// In ru, this message translates to:
  /// **'Отправляем…'**
  String get sending;

  /// No description provided for @loadingEvidence.
  ///
  /// In ru, this message translates to:
  /// **'Загружаем файлы…'**
  String get loadingEvidence;

  /// No description provided for @noFiles.
  ///
  /// In ru, this message translates to:
  /// **'Файлов нет'**
  String get noFiles;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @signInToHelp.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы помочь, войдите по номеру телефона'**
  String get signInToHelp;

  /// No description provided for @sendMoreFiles.
  ///
  /// In ru, this message translates to:
  /// **'Дослать файлы'**
  String get sendMoreFiles;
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
