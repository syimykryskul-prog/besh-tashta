import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:besh_tashta/data/models.dart';
import 'package:besh_tashta/data/ai_thanks.dart';
import 'package:besh_tashta/data/session.dart';
import 'package:besh_tashta/data/store.dart';
import 'package:besh_tashta/screens/help_screens.dart';
import 'package:besh_tashta/screens/needy_detail_screen.dart';
import 'package:besh_tashta/main.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  appLocale.value = const Locale('ru');
  appDark.value = false;
  AppShell.lastTab = 0;
  Session.reset();
  Session.demoOwner();
  await tester.pumpWidget(const BeshTashtaApp(skipWelcome: true));
  await tester.pumpAndSettle();
}

void main() {
  _smoke('ru');
  _smoke('ky');
  _itemsFlow();
  _kyThanksAndComplaint();

  test('Статусы жертвователей и волонтёров по порогам', () {
    expect(donorStatus(0), Status.krasavchik);
    expect(donorStatus(50001), Status.seitek);
    expect(donorStatus(200001), Status.semetei);
    expect(donorStatus(1000001), Status.manas);
    expect(volunteerStatus(10), Status.krasavchik);
    expect(volunteerStatus(11), Status.seitek);
    expect(volunteerStatus(51), Status.semetei);
    expect(volunteerStatus(201), Status.manas);
  });

  testWidgets('Главная показывает счётчики и срочные сборы', (tester) async {
    await _pumpApp(tester);
    expect(find.text('БЕШ ТАШТА'), findsWidgets);
    expect(find.text('Срочные сборы'), findsOneWidget);
    expect(find.text('благотворителей'), findsOneWidget);
  });

  testWidgets('Переход по вкладкам и смена языка на кыргызский', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byKey(const Key('nav_4')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Кыргызча'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Кыргызча'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Кыргызча'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Башкы'), findsOneWidget);
    expect(find.byTooltip('Кабарлар'), findsOneWidget);
  });

  testWidgets('Карточка сбора: оплата через ELQR и «Рахмат»', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byKey(const Key('nav_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Айбек, 7 лет').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Пожертвовать через ELQR'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Пожертвовать через ELQR'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Оплатить 1 000 сом'));
    await tester.pumpAndSettle();
    expect(find.text('Рахмат! Спасибо!'), findsOneWidget);
  });

  testWidgets('Кнопка «Выйти» с подтверждением возвращает на экран входа', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    appLocale.value = const Locale('ru');
    appDark.value = false;
    AppShell.lastTab = 0;
    Session.reset();
    Session.demoOwner();
    Session.started.value = true;
    await tester.pumpWidget(const BeshTashtaApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav_4')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logoutTop')));
    await tester.pumpAndSettle();
    expect(find.text('Выйти из аккаунта?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('logoutYes')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('nav_4')), findsNothing);
  });

  testWidgets('Админ выбирает сотрудника из пользователей по номеру', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byKey(const Key('nav_4')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Кабинет администратора'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Кабинет администратора'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Доступ'));
    await tester.pumpAndSettle();
    final before = Store.admins.value.length;
    final add = find.widgetWithText(OutlinedButton, 'Дать доступ');
    await tester.scrollUntilVisible(
      add,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(add);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('staffSearch')), '0700111');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('user_996700111222')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('grantAccess')));
    await tester.tap(find.byKey(const Key('grantAccess')));
    await tester.pumpAndSettle();
    expect(Store.admins.value.length, before + 1);
    expect(Store.admins.value.any((a) => a.name.startsWith('Нурлан')), isTrue);
  });

  test('Ежемесячная помощь: напоминание в выбранный день', () {
    Store.reset();
    final n = Store.notifications.value.length;
    Store.subscribe(1000, 15, now: DateTime(2026, 12, 10));
    expect(Store.notifications.value.length, n);
    Store.remindIfDue(DateTime(2027, 1, 15));
    expect(Store.notifications.value.length, n + 1);
    expect(
      Store.notifications.value.first.titleFor('ky'),
      'Бүгүн ай сайынкы жардамыңыздын күнү',
    );
  });

  testWidgets('Тёмная тема включается в кабинете', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byKey(const Key('nav_4')));
    await tester.pumpAndSettle();
    final sw = find.byKey(const Key('darkSwitch'));
    await tester.scrollUntilVisible(
      sw,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(sw);
    await tester.pumpAndSettle();
    await tester.tap(sw);
    await tester.pumpAndSettle();
    expect(appDark.value, isTrue);
    expect(
      Theme.of(tester.element(find.byKey(const Key('nav_0')))).brightness,
      Brightness.dark,
    );
    for (final i in [0, 1, 2, 3]) {
      await tester.tap(find.byKey(Key('nav_$i')));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
    appDark.value = false;
  });

  testWidgets('Админ: одобрение заявки', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byKey(const Key('nav_4')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Кабинет администратора'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Кабинет администратора'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Проверка · 9'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Одобрить').first);
    await tester.pumpAndSettle();
    expect(find.text('Готово: одобрено'), findsOneWidget);
    expect(find.text('Проверка · 8'), findsOneWidget);
  });

  testWidgets(
    'Регистрация нуждающегося → заявка с доказательствами → админ видит',
    (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      appLocale.value = const Locale('ru');
      Session.reset();
      await tester.pumpWidget(const BeshTashtaApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Войти по номеру телефона'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('phone')), '700123456');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Получить код'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('code')), '1234');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Подтвердить'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('name')), 'Айгуль Т.');
      await tester.ensureVisible(find.text('Нуждающийся'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Нуждающийся'));
      await tester.ensureVisible(find.byKey(const Key('agree')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('agree')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Далее'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Далее'));
      await tester.pumpAndSettle();
      expect(find.text('Заявка на помощь'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('appCity')), 'Талас');
      await tester.enterText(find.byKey(const Key('appAmount')), '150000');
      await tester.enterText(find.byKey(const Key('appStory')), 'А' * 120);
      await tester.pumpAndSettle();
      final list = find
          .descendant(
            of: find.byKey(const Key('appList')),
            matching: find.byType(Scrollable),
          )
          .first;
      for (final k in ['photos', 'photos', 'photos', 'video', 'docs', 'id']) {
        final f = find.byKey(Key('add_$k'));
        await tester.scrollUntilVisible(f, 150, scrollable: list);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }
      await tester.scrollUntilVisible(
        find.text('Отправить заявку'),
        150,
        scrollable: list,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Отправить заявку'));
      await tester.pumpAndSettle();
      expect(find.text('Заявка отправлена'), findsWidgets);
      expect(Session.application.value?.photos, 3);

      // Админ видит новую заявку первой (входим как владелец).
      Session.demoOwner();
      await tester.pumpAndSettle();
      await tester.tap(find.text('На главную'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('nav_4')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Кабинет администратора'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Кабинет администратора'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Проверка · 10'));
      await tester.pumpAndSettle();
      expect(find.text('Айгуль Т.'), findsOneWidget);
      expect(find.text('3 фото · 1 видео · 2 док.'), findsOneWidget);
    },
  );
}

void _kyThanksAndComplaint() {
  testWidgets('Кыргызский язык: благодарность на кыргызском; жалоба', (
    tester,
  ) async {
    await _pumpApp(tester);
    Store.donate('saira', 1000, 'Спасибо', 'Рахмат, ыраазыбыз');
    expect(Store.notifications.value.first.textFor('ky'), 'Рахмат, ыраазыбыз');
    expect(Store.notifications.value.first.textFor('ru'), 'Спасибо');
    final (ru, ky) = AiThanks.generateBoth(
      amount: 1000,
      target: 'Тест',
      beshTashta: 10,
    );
    expect(ru == ky, isFalse);

    Navigator.of(
      tester.element(find.byType(Scaffold).last),
    ).push(MaterialPageRoute(builder: (_) => const NeedyDetailScreen('aibek')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('complain')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('complain')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sendComplaint')));
    await tester.pumpAndSettle();
    expect(Store.complaints.value.first.fundraiserId, 'aibek');
    expect(
      Store.fundraisers.value.firstWhere((f) => f.id == 'aibek').complaints,
      3,
    );
    // Повторно жаловаться нельзя.
    expect(
      Store.addComplaint(
        const Complaint(
          id: 'x',
          fundraiserId: 'aibek',
          reason: ComplaintReason.other,
          comment: '',
          from: 'Тест',
        ),
      ),
      isFalse,
    );
  });

  test('Больше 1000 жалоб — сбор удаляется, деньги уходят в фонд', () {
    Session.reset();
    final f = Store.fundraisers.value.firstWhere((f) => f.id == 'toktogulovy');
    Store.fundraisers.value = [
      for (final x in Store.fundraisers.value)
        if (x.id == f.id) x.copyWith(complaints: 1000) else x,
    ];
    Store.addComplaint(
      Complaint(
        id: 'y',
        fundraiserId: f.id,
        reason: ComplaintReason.fraud,
        comment: '',
        from: 'Тест',
      ),
    );
    expect(Store.fundraisers.value.any((x) => x.id == f.id), isFalse);
    expect(Store.removed.value.first.removedAuto, isTrue);
    expect(Store.movedToFund.value, f.collected);
  });
}

void _itemsFlow() {
  testWidgets('Вещь: отправка, админ принимает, оценка идёт в рейтинг', (
    tester,
  ) async {
    await _pumpApp(tester);
    Navigator.of(tester.element(find.byType(Scaffold).last)).push(
      MaterialPageRoute(
        builder: (_) => const ItemDonationScreen(fundraiserId: 'saira'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('itemDesc')), 'Тёплое одеяло');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('sendItem')),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('itemList')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sendItem')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Закрыть'));
    await tester.pumpAndSettle();
    final mine = Store.itemOffers.value.first;
    expect(mine.mine, isTrue);
    expect(mine.kind, ItemKind.food);

    final before = Store.donated.value;
    Navigator.of(tester.element(find.byType(Scaffold).last))
        .push(MaterialPageRoute(builder: (_) => const AdminGoodsScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('accept_${mine.id}')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('valueField')), '2500');
    await tester.tap(find.text('Одобрить').last);
    await tester.pumpAndSettle();
    expect(Store.donated.value, before + 2500);
    expect(find.text('Принято фондом'), findsWidgets);
  });
}

void _smoke(String lang) {
  testWidgets('Все экраны открываются без ошибок ($lang, узкий экран)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2220); // 360×740
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    appLocale.value = Locale(lang);
    Session.reset();
    Session.demoOwner();
    await tester.pumpWidget(const BeshTashtaApp(skipWelcome: true));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'home');
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(Key('nav_$i')));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'tab $i');
    }
    // Админ (листаем вниз до кнопки).
    await tester.scrollUntilVisible(
      find.byIcon(Icons.admin_panel_settings),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byIcon(Icons.admin_panel_settings));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Новые экраны: вещи, помощь делом, карта, отчёты, закрытый сбор.
    final screens = <String, Widget>{
      'items': const ItemDonationScreen(fundraiserId: 'toktogulovy'),
      'service': const ServiceOfferScreen(),
      'map': const HelpMapScreen(),
      'goods': const AdminGoodsScreen(),
      'report': const NewReportScreen(),
      'complaints': const ComplaintsScreen(),
      'closed': const NeedyDetailScreen('naryn'),
      'open': const NeedyDetailScreen('saira'),
    };
    for (final e in screens.entries) {
      Navigator.of(tester.element(find.byType(Scaffold).last))
          .push(MaterialPageRoute(builder: (_) => e.value));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: e.key);
      Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pumpAndSettle();
    }
  });
}
