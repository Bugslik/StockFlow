import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/widgets/stock_operation_form.dart';

/// Receive and ship from the products list: tap a row, use the sheet,
/// and the list shows the new stock without any reload.
void main() {
  late StockStore store;

  Future<void> openApp(WidgetTester tester) async {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
      Product(sku: 'B-200', name: 'Футболка M', qty: 0),
    ]);
    await tester.pumpWidget(StockFlowApp(store: store));
  }

  Future<void> openSheetFor(WidgetTester tester, String name) async {
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  Finder sheetField() => find.descendant(
        of: find.byType(StockOperationForm),
        matching: find.byType(TextField),
      );

  Future<void> press(WidgetTester tester, String button) async {
    await tester.tap(find.widgetWithText(FilledButton, button));
    await tester.pumpAndSettle();
  }

  testWidgets('tapping a product opens the form for it', (tester) async {
    await openApp(tester);
    await openSheetFor(tester, 'Кружка белая');

    expect(find.byType(StockOperationForm), findsOneWidget);
    expect(find.text('Сейчас на складе: 12 шт.'), findsOneWidget);
  });

  testWidgets('receive updates the list at once and says so', (tester) async {
    await openApp(tester);
    await openSheetFor(tester, 'Кружка белая');

    await tester.enterText(sheetField(), '5');
    await press(tester, 'Принять');

    expect(find.byType(StockOperationForm), findsNothing); // sheet closed
    expect(find.text('17 шт.'), findsOneWidget);
    expect(find.text('Принято 5 шт. · Кружка белая'), findsOneWidget);
  });

  testWidgets('receiving a product that ran out clears the mark',
      (tester) async {
    await openApp(tester);
    expect(find.text('Нет в наличии'), findsOneWidget);

    await openSheetFor(tester, 'Футболка M');
    await tester.enterText(sheetField(), '4');
    await press(tester, 'Принять');

    expect(find.text('4 шт.'), findsOneWidget);
    expect(find.text('Нет в наличии'), findsNothing);
  });

  testWidgets('ship updates the list at once', (tester) async {
    await openApp(tester);
    await openSheetFor(tester, 'Кружка белая');

    await tester.tap(find.text('Расход'));
    await tester.pump();
    await tester.enterText(sheetField(), '12');
    await press(tester, 'Списать');

    expect(store.findBySku('A-100')!.qty, 0);
    expect(find.text('Нет в наличии'), findsNWidgets(2));
    expect(find.text('Списано 12 шт. · Кружка белая'), findsOneWidget);
  });

  testWidgets('shipping too much keeps the sheet open with the reason',
      (tester) async {
    await openApp(tester);
    await openSheetFor(tester, 'Кружка белая');

    await tester.tap(find.text('Расход'));
    await tester.pump();
    await tester.enterText(sheetField(), '13');
    await press(tester, 'Списать');

    expect(find.byType(StockOperationForm), findsOneWidget);
    expect(
      find.text('Нельзя списать 13 шт. — на складе только 12 шт.'),
      findsOneWidget,
    );
    expect(store.findBySku('A-100')!.qty, 12);
  });
}
