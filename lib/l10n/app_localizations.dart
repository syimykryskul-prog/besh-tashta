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

  /// No description provided for @welcomeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Бирге жардам берели'**
  String get welcomeTitle;

  /// No description provided for @welcomeText.
  ///
  /// In ru, this message translates to:
  /// **'Фонд «Беш Ташта» соединяет тех, кому нужна помощь, с жертвователями и волонтёрами.'**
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
