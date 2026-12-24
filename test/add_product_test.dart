import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_storage.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/models/stock_operation.dart';

/// Adding a new product: the store rules and the form.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StockStore store;

  setUp(() {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
    ]);
  });

  Matcher refusesWith(String message) => throwsA(
      isA<StockException>().having((e) => e.message, 'message', message));

  group('store', () {
    test('a new product goes to the top, spaces around are cut', () {
      store.addProduct(sku: ' A-101 ', name: ' Кружка чёрная ', qty: 4);

      final added = store.products.first;
      expect(added.sku, 'A-101');
      expect(added.name, 'Кружка чёрная');
      expect(added.qty, 4);
    });

    test('starting stock is a receive in the history, zero is not', () {
      store.addProduct(sku: 'A-101', name: 'Без остатка');
      expect(store.history, isEmpty);

      store.addProduct(sku: 'A-102', name: 'С остатком', qty: 4);
      final record = store.history.single;
      expect(record.sku, 'A-102');
      expect(record.operation, StockOperation.receive);
      expect(record.qty, 4);
      expect(record.stockAfter, 4);
    });

    test('refuses a taken SKU in any case, empty fields, negative stock', () {
      expect(() => store.addProduct(sku: 'a-100', name: 'Другая'),
          refusesWith('Артикул A-100 уже занят: Кружка белая'));
      expect(() => store.addProduct(sku: ' ', name: 'Другая'),
          refusesWith('Введите артикул'));
      expect(() => store.addProduct(sku: 'A-101', name: ' '),
          refusesWith('Введите название'));
      expect(() => store.addProduct(sku: 'A-101', name: 'Другая', qty: -1),
          refusesWith('Остаток не может быть меньше нуля'));
      expect(store.products, hasLength(1));
      expect(store.history, isEmpty);
    });

    test('an added product is still there after a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final before = StockStore(storage: StockStorage());
      await before.load();
      before.addProduct(sku: 'Z-1', name: 'Новый', qty: 3);
      await pumpEventQueue();

      final after = StockStore(storage: StockStorage());
      await after.load();
      expect(after.findBySku('Z-1')!.qty, 3);
      expect(after.products, hasLength(13));
    });
  });

  group('form', () {
    Future<void> open(WidgetTester tester) async {
      await tester.pumpWidget(StockFlowApp(store: store));
      await tester.tap(find.text('Добавить'));
      await tester.pumpAndSettle();
    }

    Future<void> fill(
        WidgetTester tester, String sku, String name, String qty) async {
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), sku);
      await tester.enterText(fields.at(1), name);
      await tester.enterText(fields.at(2), qty);
      await tester.tap(find.text('Добавить товар'));
      await tester.pumpAndSettle();
    }

    testWidgets('adds the product, closes and shows it in the table',
        (tester) async {
      await open(tester);
      await fill(tester, 'A-101', 'Кружка чёрная', '4');

      expect(find.text('Новый товар'), findsNothing);
      expect(find.text('Кружка чёрная'), findsOneWidget);
      expect(find.text('4 шт.'), findsOneWidget);
      expect(find.text('Добавлен товар · Кружка чёрная'), findsOneWidget);
    });

    testWidgets('empty stock means zero', (tester) async {
      await open(tester);
      await fill(tester, 'A-101', 'Кружка чёрная', '');

      expect(store.findBySku('A-101')!.qty, 0);
    });

    testWidgets('explains mistakes and adds nothing', (tester) async {
      await open(tester);
      await fill(tester, '', '', '2,5');
      expect(find.text('Введите артикул'), findsOneWidget);
      expect(find.text('Введите название'), findsOneWidget);
      expect(find.text('Количество должно быть целым числом'), findsOneWidget);

      await fill(tester, 'a-100', 'Другая', '-3');
      expect(find.text('Артикул A-100 уже занят: Кружка белая'),
          findsOneWidget);
      expect(find.text('Остаток не может быть меньше нуля'), findsOneWidget);
      expect(store.products, hasLength(1));
    });
  });
}
