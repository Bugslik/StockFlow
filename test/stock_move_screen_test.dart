import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/widgets/nav_bar.dart';
import 'package:stockflow/widgets/stock_operation_form.dart';

/// Tab "Приход/Расход": choose the operation, find the product, apply.
void main() {
  late StockStore store;

  Future<void> openTab(WidgetTester tester) async {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
      Product(sku: 'B-200', name: 'Футболка M', qty: 0),
    ]);
    await tester.pumpWidget(StockFlowApp(store: store));
    await tester.tap(find.widgetWithText(NavTab, 'Приход/Расход'));
    await tester.pumpAndSettle();
  }

  /// Finders limited to the visible tab (the others stay in the tree).
  Finder visible(Finder f) => f.hitTestable();

  Finder sheetField() => find.descendant(
        of: find.byType(StockOperationForm),
        matching: find.byType(TextField),
      );

  testWidgets('search narrows the list', (tester) async {
    await openTab(tester);

    await tester.enterText(visible(find.byType(TextField)), 'футб');
    await tester.pump();

    expect(visible(find.text('Футболка M')), findsOneWidget);
    expect(visible(find.text('Кружка белая')), findsNothing);
  });

  testWidgets('chosen operation is already set in the form', (tester) async {
    await openTab(tester);

    await tester.tap(visible(find.text('Расход')));
    await tester.pump();
    await tester.tap(visible(find.text('Кружка белая')));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Списать'), findsOneWidget);

    await tester.enterText(sheetField(), '2');
    await tester.tap(find.widgetWithText(FilledButton, 'Списать'));
    await tester.pumpAndSettle();

    expect(store.findBySku('A-100')!.qty, 10);
    expect(find.text('Списано 2 шт. · Кружка белая'), findsOneWidget);
  });

  testWidgets('change shows on the products tab too', (tester) async {
    await openTab(tester);

    await tester.tap(visible(find.text('Футболка M')));
    await tester.pumpAndSettle();
    await tester.enterText(sheetField(), '6');
    await tester.tap(find.widgetWithText(FilledButton, 'Принять'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(NavTab, 'Товары'));
    await tester.pumpAndSettle();
    expect(visible(find.text('6 шт.')), findsOneWidget);
  });
}
