import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';

void main() {
  Future<void> openApp(WidgetTester tester) {
    final store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
      Product(sku: 'B-200', name: 'Футболка M', qty: 0),
    ]);
    return tester.pumpWidget(StockFlowApp(store: store));
  }

  testWidgets('shows SKU, name and stock of every product', (tester) async {
    await openApp(tester);

    expect(find.text('Кружка белая'), findsOneWidget);
    expect(find.text('A-100'), findsOneWidget);
    expect(find.text('12 шт.'), findsOneWidget);
    expect(find.text('Футболка M'), findsOneWidget);
    expect(find.text('0 шт.'), findsOneWidget);
  });

  testWidgets('only the zero-stock product is marked', (tester) async {
    await openApp(tester);

    expect(find.text('Нет в наличии'), findsOneWidget);
    expect(find.text('Нет в наличии: 1'), findsOneWidget);
  });

  testWidgets('search filters by name and by SKU', (tester) async {
    await openApp(tester);
    final search = find.byType(TextField);

    await tester.enterText(search, 'футб');
    await tester.pump();
    expect(find.text('Футболка M'), findsOneWidget);
    expect(find.text('Кружка белая'), findsNothing);

    await tester.enterText(search, 'a-100');
    await tester.pump();
    expect(find.text('Кружка белая'), findsOneWidget);
    expect(find.text('Футболка M'), findsNothing);
  });

  testWidgets('says so when nothing is found', (tester) async {
    await openApp(tester);

    await tester.enterText(find.byType(TextField), 'ноутбук');
    await tester.pump();

    expect(find.text('Ничего не найдено'), findsOneWidget);
  });
}
