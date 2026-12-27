import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_storage.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';

/// Every product has its own "running low" threshold.
void main() {
  Product product(int qty, int lowStock, {String sku = 'A'}) =>
      Product(sku: sku, name: 'Товар $sku', qty: qty, lowStock: lowStock);

  test('low means the threshold or fewer, zero turns it off', () {
    expect(product(21, 20).isLowStock, isFalse);
    expect(product(20, 20).isLowStock, isTrue);
    expect(product(1, 0).isLowStock, isFalse);
    // Nothing left is always "ran out", never "low".
    expect(product(0, 20).isLowStock, isFalse);
    expect(product(0, 0).isOutOfStock, isTrue);
  });

  test('restock list: the smallest share of the threshold first', () {
    final store = StockStore(products: [
      product(4, 5, sku: 'most-left'),
      product(10, 50, sku: 'urgent'),
      product(0, 0, sku: 'empty'),
      product(3, 0, sku: 'off'),
      product(9, 5, sku: 'enough'),
    ]);

    expect([for (final p in store.productsToRestock) p.sku],
        ['empty', 'urgent', 'most-left']);
  });

  test('the store keeps the threshold unless told otherwise', () {
    final store = StockStore(products: [product(8, 20)]);

    store.updateProduct('A', sku: 'A', name: 'Новое имя');
    store.receive('A', 1);
    expect(store.findBySku('A')!.lowStock, 20);

    store.updateProduct('A', sku: 'A', name: 'Новое имя', lowStock: 0);
    expect(store.findBySku('A')!.lowStock, 0);
    expect(
      () => store.updateProduct('A', sku: 'A', name: 'Имя', lowStock: -1),
      throwsA(isA<StockException>()),
    );
  });

  test('survives a restart; data of older versions gets 5', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({
      'stock': '{"products": [{"sku": "A", "name": "Кружка", "qty": 7}], '
          '"history": []}',
    });
    final before = StockStore(storage: StockStorage());
    await before.load();
    expect(before.findBySku('A')!.lowStock, 5);
    before.updateProduct('A', sku: 'A', name: 'Кружка', lowStock: 30);
    await pumpEventQueue();

    final after = StockStore(storage: StockStorage());
    await after.load();
    expect(after.findBySku('A')!.lowStock, 30);
  });

  group('form', () {
    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    final field = find.widgetWithText(TextFormField, 'Порог «Мало», шт.');

    testWidgets('a new threshold marks the product at once', (tester) async {
      final store = StockStore(products: [product(12, 5)]);
      await tester.pumpWidget(StockFlowApp(store: store));
      expect(find.text('Мало'), findsNothing);

      await tap(tester, find.text('Товар A'));
      await tap(tester, find.byTooltip('Изменить товар'));
      await tester.enterText(field, '-1');
      await tap(tester, find.text('Сохранить'));
      expect(find.text('Порог не может быть меньше нуля'), findsOneWidget);

      await tester.enterText(field, '20');
      await tap(tester, find.text('Сохранить'));
      expect(find.text('Мало'), findsOneWidget);
      expect(find.text('Мало 1'), findsOneWidget);
    });

    testWidgets('a new product starts with 5, empty means off',
        (tester) async {
      final store = StockStore(products: [product(12, 5)]);
      await tester.pumpWidget(StockFlowApp(store: store));

      await tap(tester, find.text('Добавить'));
      expect(find.widgetWithText(TextFormField, '5'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), 'B');
      await tester.enterText(find.byType(TextFormField).at(1), 'Ручка');
      await tester.enterText(field, '');
      await tap(tester, find.text('Добавить товар'));

      expect(store.findBySku('B')!.lowStock, 0);
    });
  });
}
