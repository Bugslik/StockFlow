import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/widgets/animated_number.dart';
import 'package:stockflow/widgets/nav_bar.dart';

void main() {
  test('digits are grouped by three', () {
    expect(groupDigits(0), '0');
    expect(groupDigits(999), '999');
    expect(groupDigits(1000), '1\u00A0000');
    expect(groupDigits(1250000), '1\u00A0250\u00A0000');
  });

  testWidgets('counts to the new value and stops exactly on it',
      (tester) async {
    Widget number(int value) =>
        MaterialApp(home: AnimatedNumber(value, size: 20));
    await tester.pumpWidget(number(10));
    expect(find.text('10'), findsOneWidget);

    await tester.pumpWidget(number(100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('10'), findsNothing);
    expect(find.text('100'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('100'), findsOneWidget);
  });

  testWidgets('no screen overflows on a small phone with big text and numbers',
      (tester) async {
    // The default test font is twice as wide as the real one.
    await tester.runAsync(() async {
      for (final (family, file) in [
        ('Rubik', 'rubik-medium'),
        ('RobotoCondensed', 'robotocondensed-bold'),
      ]) {
        final font = rootBundle.load('assets/fonts/$file.ttf');
        await (FontLoader(family)..addFont(font)).load();
      }
    });
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 999999999),
      Product(sku: 'B-200', name: 'Очень длинное название товара', qty: 0),
      Product(sku: 'B-201-LONG-ARTICLE-NUMBER', name: 'Футболка', qty: 3),
    ]);
    // Charts with huge numbers too.
    store.ship('A-100', 900000000);
    store.receive('A-100', 900000000);
    await tester.pumpWidget(StockFlowApp(store: store));
    for (final tab in ['Операции', 'Приход/Расход', 'Обзор', 'Товары']) {
      await tester.tap(find.widgetWithText(NavTab, tab));
      await tester.pumpAndSettle();
    }
    // The product card with both buttons and the pencil.
    await tester.tap(find.text('Кружка белая').hitTestable());
    await tester.pumpAndSettle();
    // Its history with the chart.
    await tester.tap(find.byTooltip('История товара'));
    await tester.pumpAndSettle();
    expect(find.text('Всего пришло'), findsOneWidget);
    // An overflow is reported as an exception and fails the test by itself.
  });
}
