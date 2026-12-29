import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/widgets/nav_bar.dart';

/// Tab "Обзор": totals and the list of products to restock.
void main() {
  late StockStore store;

  Future<void> openTab(WidgetTester tester) async {
    await tester.pumpWidget(StockFlowApp(store: store));
    await tester.tap(find.widgetWithText(NavTab, 'Обзор'));
    await tester.pumpAndSettle();
  }

  /// The number on the card with this [label].
  String valueOf(WidgetTester tester, String label) {
    final card = find.ancestor(
      of: find.text(label),
      matching: find.byType(Column),
    );
    final texts = find.descendant(of: card.first, matching: find.byType(Text));
    return tester.widget<Text>(texts.first).textSpan!.toPlainText();
  }

  setUp(() {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
      Product(sku: 'B-202', name: 'Футболка XL', qty: 5),
      Product(sku: 'B-203', name: 'Футболка S', qty: 6),
      Product(sku: 'B-200', name: 'Футболка M', qty: 0),
    ]);
  });

  test('restock list: 5 units or fewer, the smallest stock first', () {
    final skus = [for (final p in store.productsToRestock) p.sku];

    expect(skus, ['B-200', 'B-202']);
  });

  testWidgets('shows the totals', (tester) async {
    await openTab(tester);

    expect(valueOf(tester, 'Позиций'), '4');
    expect(valueOf(tester, 'Штук на складе'), '23');
    expect(valueOf(tester, 'В норме'), '2');
    expect(valueOf(tester, 'Заканчивается'), '1');
    expect(valueOf(tester, 'Закончилось'), '1');
  });

  testWidgets('receiving from the list updates totals and removes the product',
      (tester) async {
    await openTab(tester);

    await tester.tap(find.text('Футболка M'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).hitTestable(), '10');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Принять'));
    await tester.pumpAndSettle();

    expect(valueOf(tester, 'Штук на складе'), '33');
    expect(valueOf(tester, 'Закончилось'), '0');
    expect(find.text('Футболка M'), findsNothing);
  });

  testWidgets('says so when nothing needs restocking', (tester) async {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
    ]);
    await openTab(tester);

    expect(find.text('Всех товаров достаточно.'), findsOneWidget);
  });
}
