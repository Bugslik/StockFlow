import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';

void main() {
  testWidgets('Bottom bar switches between the four tabs', (tester) async {
    await tester.pumpWidget(const StockFlowApp());

    // Starts on the products tab.
    expect(find.text('Список товаров'), findsOneWidget);

    // (tab label, its index, text only that tab shows)
    const tabs = [
      ('Операции', 1, 'Последние операции'),
      ('Приход/Расход', 2, 'Приёмка и списание'),
      ('Обзор', 3, 'Склад одним взглядом'),
      ('Товары', 0, 'Список товаров'),
    ];

    for (final (label, index, content) in tabs) {
      await tester.tap(find.widgetWithText(NavigationDestination, label));
      await tester.pumpAndSettle();

      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, index, reason: 'tab $label');
      // hitTestable: hidden tabs of the IndexedStack don't count.
      expect(find.text(content).hitTestable(), findsOneWidget);
    }
  });
}
