import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:besh_tashta/main.dart';

void main() {
  testWidgets('Приложение показывает название и переключает язык',
      (tester) async {
    await tester.pumpWidget(const BeshTashtaApp());
    await tester.pumpAndSettle();

    expect(find.text('Беш Ташта'), findsOneWidget);

    // Переключаемся на кыргызский.
    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Кыргызча'));
    await tester.pumpAndSettle();
    expect(find.text('Кош келиңиз!'), findsOneWidget);

    // И обратно на русский.
    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();
    expect(find.text('Добро пожаловать!'), findsOneWidget);
  });
}
