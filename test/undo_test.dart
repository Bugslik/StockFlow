import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_storage.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';

/// Cancelling an operation right after it was made.
void main() {
  late StockStore store;
  int stock(String sku) => store.findBySku(sku)!.qty;

  setUp(() {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
      Product(sku: 'B-200', name: 'Футболка M', qty: 0),
    ]);
  });

  group('store', () {
    test('returns the stock and removes the record', () {
      store.receive('A-100', 5);
      store.ship('A-100', 17);

      store.undo(store.history.first);
      expect(stock('A-100'), 17);
      store.undo(store.history.first);
      expect(stock('A-100'), 12);
      expect(store.history, isEmpty);
    });

    test('operations with other products do not get in the way', () {
      store.receive('A-100', 5);
      final movement = store.history.first;
      store.receive('B-200', 3);

      store.undo(movement);

      expect(stock('A-100'), 12);
      expect(stock('B-200'), 3);
      expect(store.history.single.sku, 'B-200');
    });

    test('refuses if it is not the latest one, was undone or deleted', () {
      store.receive('A-100', 5);
      final first = store.history.first;
      store.ship('A-100', 16);
      final second = store.history.first;

      // Without this check the stock would become 12 with "−16" in the log.
      expect(() => store.undo(first), throwsA(isA<StockException>()));
      expect(stock('A-100'), 1);

      store.undo(second);
      expect(() => store.undo(second), throwsA(isA<StockException>()));
      expect(stock('A-100'), 17);

      store.deleteProduct('A-100');
      expect(() => store.undo(first), throwsA(isA<StockException>()));
    });

    test('the undone operation does not come back after a restart', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      store = StockStore(storage: StockStorage());
      await store.load();
      store.receive('B-200', 5);
      store.undo(store.history.first);
      await pumpEventQueue();

      store = StockStore(storage: StockStorage());
      await store.load();
      expect(stock('B-200'), 0);
      expect(store.history, isEmpty);
    });
  });

  group('button', () {
    Future<void> receiveFive(WidgetTester tester) async {
      await tester.pumpWidget(StockFlowApp(store: store));
      await tester.tap(find.text('Футболка M'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).hitTestable(), '5');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Принять'));
      await tester.pumpAndSettle();
      expect(stock('B-200'), 5);
    }

    testWidgets('cancels the operation and says so', (tester) async {
      await receiveFive(tester);

      await tester.tap(find.text('Отменить'));
      await tester.pumpAndSettle();

      expect(stock('B-200'), 0);
      expect(find.text('Нет в наличии'), findsOneWidget);
      expect(find.text('Операция отменена · Футболка M, остаток 0 шт.'),
          findsOneWidget);
      expect(find.text('Отменить'), findsNothing);
    });

    testWidgets('disappears by itself', (tester) async {
      await receiveFive(tester);
      expect(find.text('Отменить'), findsOneWidget);

      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();

      expect(find.text('Отменить'), findsNothing);
      expect(stock('B-200'), 5);
    });

    testWidgets('explains if it is too late', (tester) async {
      await receiveFive(tester);
      store.ship('B-200', 1);

      await tester.tap(find.text('Отменить'));
      await tester.pumpAndSettle();

      expect(find.text('Эту операцию уже нельзя отменить'), findsOneWidget);
      expect(stock('B-200'), 4);
    });
  });
}
