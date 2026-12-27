import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_storage.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';

/// Changing and deleting a product: the store rules and the form.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StockStore store;

  setUp(() {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
      Product(sku: 'B-200', name: 'Футболка M', qty: 0),
    ]);
  });

  Matcher refusesWith(String message) => throwsA(
      isA<StockException>().having((e) => e.message, 'message', message));

  group('store', () {
    test('changes SKU and name, keeps the stock and the place', () {
      store.updateProduct('A-100', sku: ' A-111 ', name: ' Кружка синяя ');

      final changed = store.products.first;
      expect(changed.sku, 'A-111');
      expect(changed.name, 'Кружка синяя');
      expect(changed.qty, 12);
      expect(store.findBySku('A-100'), isNull);
    });

    test('a product may keep its own SKU or change its case', () {
      store.updateProduct('A-100', sku: 'A-100', name: 'Кружка синяя');
      store.updateProduct('A-100', sku: 'a-100', name: 'Кружка синяя');

      expect(store.products.first.sku, 'a-100');
    });

    test('refuses a SKU of another product, empty fields, unknown product', () {
      expect(() => store.updateProduct('A-100', sku: 'b-200', name: 'X'),
          refusesWith('Артикул B-200 уже занят: Футболка M'));
      expect(() => store.updateProduct('A-100', sku: 'A-100', name: ' '),
          refusesWith('Введите название'));
      expect(() => store.updateProduct('Z-1', sku: 'Z-1', name: 'X'),
          refusesWith('Товар с артикулом Z-1 не найден'));
      expect(store.products.first.name, 'Кружка белая');
    });

    test('deleting removes the product but not its history', () {
      store.ship('A-100', 2);
      store.deleteProduct('A-100');

      expect(store.products.single.sku, 'B-200');
      expect(store.history.single.productName, 'Кружка белая');
      expect(() => store.deleteProduct('A-100'),
          refusesWith('Товар с артикулом A-100 не найден'));
    });

    test('changes and deletions survive a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final before = StockStore(storage: StockStorage());
      await before.load();
      before.updateProduct('A-100', sku: 'A-111', name: 'Кружка синяя');
      before.deleteProduct('B-200');
      await pumpEventQueue();

      final after = StockStore(storage: StockStorage());
      await after.load();
      expect(after.findBySku('A-111')!.name, 'Кружка синяя');
      expect(after.findBySku('B-200'), isNull);
      expect(after.products, hasLength(11));
    });
  });

  group('form', () {
    Future<void> open(WidgetTester tester, String name) async {
      await tester.pumpWidget(StockFlowApp(store: store));
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Изменить товар'));
      await tester.pumpAndSettle();
    }

    testWidgets('starts with current values and saves new ones',
        (tester) async {
      await open(tester, 'Кружка белая');
      expect(find.widgetWithText(TextFormField, 'A-100'), findsOneWidget);
      // The stock is changed only by receive and ship.
      expect(find.byType(TextFormField), findsNWidgets(4));
      expect(find.textContaining('Сколько сейчас на складе'), findsNothing);

      await tester.enterText(find.byType(TextFormField).at(1), 'Кружка синяя');
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();

      expect(find.text('Изменить товар'), findsNothing);
      expect(find.text('Кружка синяя'), findsOneWidget);
      expect(find.text('Кружка белая'), findsNothing);
      expect(find.text('Изменения сохранены · Кружка синяя'), findsOneWidget);
    });

    testWidgets('does not save a taken SKU', (tester) async {
      await open(tester, 'Кружка белая');
      await tester.enterText(find.byType(TextFormField).at(0), 'B-200');
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();

      expect(find.text('Артикул B-200 уже занят: Футболка M'), findsOneWidget);
      expect(store.products.first.sku, 'A-100');
    });

    testWidgets('asks before deleting and warns about the stock',
        (tester) async {
      await open(tester, 'Кружка белая');

      await tester.tap(find.text('Удалить товар'));
      await tester.pumpAndSettle();
      expect(find.textContaining('на складе ещё 12 шт.'), findsOneWidget);
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(store.products, hasLength(2));

      await tester.tap(find.text('Удалить товар'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(store.products.single.sku, 'B-200');
      expect(find.text('Кружка белая'), findsNothing);
      expect(find.text('Удалён товар · Кружка белая'), findsOneWidget);
    });
  });
}
