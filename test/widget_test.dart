import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:besh_tashta/data/models.dart';
import 'package:besh_tashta/main.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  appLocale.value = const Locale('ru');
  await tester.pumpWidget(const BeshTashtaApp());
  await tester.pumpAndSettle();
}

void main() {
  _smoke('ru');
  _smoke('ky');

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
    expect(find.text('Беш Ташта'), findsWidgets);
    expect(find.text('Срочные сборы'), findsOneWidget);
    expect(find.text('жертвователей'), findsOneWidget);
  });

  testWidgets('Переход по вкладкам и смена языка на кыргызский', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.text('Кабинет').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Кыргызча'), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Кыргызча'));
    await tester.pumpAndSettle();
    expect(find.text('Башкы'), findsOneWidget);
    expect(find.text('Жаңылыктар'), findsOneWidget);
  });

  testWidgets('Карточка сбора: оплата через ELQR и «Рахмат»', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.text('Нуждаются').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Айбек, 7 лет').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Пожертвовать через ELQR'), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Пожертвовать через ELQR'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Оплатить 1 000 сом'));
    await tester.pumpAndSettle();
    expect(find.text('Рахмат! Спасибо!'), findsOneWidget);
  });

  testWidgets('Админ: одобрение заявки', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.text('Кабинет').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Кабинет администратора'), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Кабинет администратора'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Проверка · 9'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Одобрить').first);
    await tester.pumpAndSettle();
    expect(find.text('Готово: одобрено'), findsOneWidget);
    expect(find.text('Проверка · 8'), findsOneWidget);
  });
}

void _smoke(String lang) {
  testWidgets('Все экраны открываются без ошибок ($lang, узкий экран)',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2220); // 360×740
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    appLocale.value = Locale(lang);
    await tester.pumpWidget(const BeshTashtaApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'home');
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byType(NavigationDestination).at(i));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'tab $i');
    }
    // Админ (листаем вниз до кнопки).
    await tester.scrollUntilVisible(
        find.byIcon(Icons.admin_panel_settings), 300,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.byIcon(Icons.admin_panel_settings));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

