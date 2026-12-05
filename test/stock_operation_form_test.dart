import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/data/stock_scope.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/logic/quantity_input.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/widgets/stock_operation_form.dart';

void main() {
  late StockStore store;
  late List<String> doneMessages;

  Future<void> openForm(WidgetTester tester) async {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
    ]);
    doneMessages = [];
    await tester.pumpWidget(
      StockScope(
        store: store,
        child: MaterialApp(
          home: Scaffold(
            body: StockOperationForm(sku: 'A-100', onDone: doneMessages.add),
          ),
        ),
      ),
    );
  }

  int stock() => store.findBySku('A-100')!.qty;
  Finder field() => find.byType(TextField);

  Future<void> press(WidgetTester tester, String button) async {
    await tester.tap(find.widgetWithText(FilledButton, button));
    await tester.pump();
  }

  Future<void> chooseShip(WidgetTester tester) async {
    await tester.tap(find.text('Расход'));
    await tester.pump();
  }

  testWidgets('shows the product and its stock', (tester) async {
    await openForm(tester);

    expect(find.text('Кружка белая'), findsOneWidget);
    expect(find.text('Сейчас на складе: 12 шт.'), findsOneWidget);
  });

  testWidgets('receive adds to the stock and reports it', (tester) async {
    await openForm(tester);

    await tester.enterText(field(), '5');
    await tester.pump();
    expect(find.text('После операции: 17 шт.'), findsOneWidget);

    await press(tester, 'Принять');
    expect(stock(), 17);
    expect(doneMessages, ['Принято 5 шт. · Кружка белая']);
    expect(find.text('Сейчас на складе: 17 шт.'), findsOneWidget);
  });

  testWidgets('ship takes from the stock', (tester) async {
    await openForm(tester);
    await chooseShip(tester);

    await tester.enterText(field(), '3');
    await press(tester, 'Списать');

    expect(stock(), 9);
    expect(doneMessages, ['Списано 3 шт. · Кружка белая']);
  });

  testWidgets('cannot ship more than there is', (tester) async {
    await openForm(tester);
    await chooseShip(tester);

    await tester.enterText(field(), '20');
    await tester.pump();
    expect(
      find.text('Нельзя списать 20 шт. — на складе только 12 шт.'),
      findsOneWidget,
    );

    await press(tester, 'Списать');
    expect(stock(), 12);
    expect(doneMessages, isEmpty);
  });

  testWidgets('wrong input is explained and changes nothing', (tester) async {
    await openForm(tester);

    for (final (text, message) in [
      ('0', QuantityErrors.notPositive),
      ('-3', QuantityErrors.notPositive),
      ('2.5', QuantityErrors.notWhole),
      ('abc', QuantityErrors.notNumber),
    ]) {
      await tester.enterText(field(), text);
      await press(tester, 'Принять');
      expect(find.text(message), findsOneWidget, reason: '"$text"');
    }
    expect(stock(), 12);
    expect(doneMessages, isEmpty);
  });

  testWidgets('empty field: no error until the button is pressed',
      (tester) async {
    await openForm(tester);
    expect(find.text(QuantityErrors.empty), findsNothing);

    await press(tester, 'Принять');
    expect(find.text(QuantityErrors.empty), findsOneWidget);
  });

  testWidgets('− and + change the quantity, never below 1', (tester) async {
    await openForm(tester);
    String typed() => tester.widget<TextField>(field()).controller!.text;

    await tester.tap(find.byTooltip('Больше'));
    await tester.tap(find.byTooltip('Больше'));
    await tester.pump();
    expect(typed(), '2');

    await tester.tap(find.byTooltip('Меньше'));
    await tester.tap(find.byTooltip('Меньше'));
    await tester.pump();
    expect(typed(), '1');
  });
}
