import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/logic/product_list.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/widgets/product_tile.dart';

/// Filter and order of the list on the tab "Товары".
void main() {
  const products = [
    Product(sku: 'C', name: 'Ящик', qty: 6),
    Product(sku: 'B', name: 'ёлка', qty: 0),
    Product(sku: 'A', name: 'Кружка', qty: 5),
    Product(sku: 'E', name: 'Жилет', qty: 120),
    Product(sku: 'D', name: 'Дрель', qty: 0),
  ];
  String skus(List<Product> list) => [for (final p in list) p.sku].join();

  test('filters by stock level', () {
    expect(skus(StockFilter.all.apply(products)), 'CBAED');
    expect(skus(StockFilter.low.apply(products)), 'A');
    expect(skus(StockFilter.outOfStock.apply(products)), 'BD');
  });

  test('sorts a copy; equal stock goes by name, "ё" next to "е"', () {
    expect(skus(ProductSort.initial.apply(products)), 'CBAED');
    expect(skus(ProductSort.name.apply(products)), 'DBEAC');
    expect(skus(ProductSort.smallestFirst.apply(products)), 'DBACE');
    expect(skus(ProductSort.biggestFirst.apply(products)), 'ECADB');
    expect(skus(products), 'CBAED');
  });

  group('screen', () {
    Future<void> openApp(WidgetTester tester, [List<Product>? list]) async {
      tester.view.physicalSize = const Size(600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = StockStore(products: list ?? products);
      await tester.pumpWidget(StockFlowApp(store: store));
    }

    String shown(WidgetTester tester) => skus([
          for (final tile in tester.widgetList<ProductTile>(
            find.byType(ProductTile).hitTestable(),
          ))
            tile.product,
        ]);

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('a chip filters, "Все" brings everything back',
        (tester) async {
      await openApp(tester);

      await tap(tester, find.text('Закончились 2'));
      expect(shown(tester), 'BD');
      await tap(tester, find.text('Мало 1'));
      expect(shown(tester), 'A');
      await tap(tester, find.text('Все 5'));
      expect(shown(tester), 'CBAED');
    });

    testWidgets('filter, order and search work together', (tester) async {
      await openApp(tester);

      await tap(tester, find.byTooltip('Сортировка'));
      await tap(tester, find.text('По названию').last);
      expect(shown(tester), 'DBEAC');
      await tap(tester, find.text('Закончились 2'));
      expect(shown(tester), 'DB');

      await tester.enterText(find.byType(TextField), 'ёлк');
      await tester.pumpAndSettle();
      expect(shown(tester), 'B');
      expect(find.text('Все 1'), findsOneWidget);

      await tap(tester, find.text('Мало 0'));
      expect(find.text('Заканчивающихся товаров среди найденных нет.'),
          findsOneWidget);
    });

    testWidgets('a received product leaves "Закончились"', (tester) async {
      await openApp(tester, const [
        Product(sku: 'B', name: 'Ёлка', qty: 0),
        Product(sku: 'C', name: 'Ящик', qty: 6),
      ]);
      await tap(tester, find.text('Закончились 1'));

      await tap(tester, find.text('Ёлка'));
      await tester.enterText(find.byType(TextField).hitTestable(), '10');
      await tester.pump();
      await tap(tester, find.widgetWithText(FilledButton, 'Принять'));

      expect(find.text('Закончились 0'), findsOneWidget);
      expect(find.text('Закончившихся товаров нет.'), findsOneWidget);
    });
  });
}
