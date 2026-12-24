import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_storage.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/stock_operation.dart';

/// Stock and history survive a restart of the app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// A new store over the same storage: what the user gets after a restart.
  Future<StockStore> launch() async {
    final store = StockStore(storage: StockStorage());
    await store.load();
    return store;
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the first launch takes the starting list', () async {
    final store = await launch();

    expect(store.products, hasLength(12));
    expect(store.findBySku('A-100')!.qty, 12);
    expect(store.history, isEmpty);
  });

  test('stock and history are the same after a restart', () async {
    final before = await launch();
    before.receive('B-200', 5);
    before.ship('A-100', 2);
    await pumpEventQueue();

    final after = await launch();

    expect(after.findBySku('B-200')!.qty, 5);
    expect(after.findBySku('A-100')!.qty, 10);
    expect(after.history, hasLength(2));

    final last = after.history.first;
    expect(last.sku, 'A-100');
    expect(last.productName, 'Кружка белая');
    expect(last.operation, StockOperation.ship);
    expect(last.qty, 2);
    expect(last.stockAfter, 10);
    expect(last.time, before.history.first.time);
  });

  test('broken saved data: starts from the starting list', () async {
    SharedPreferences.setMockInitialValues({'stock': '{"products": oops'});

    final store = await launch();

    expect(store.error, isNull);
    expect(store.products, hasLength(12));
  });

  test('reset returns the starting stock, also after a restart', () async {
    final store = await launch();
    store.ship('A-100', 2);
    await pumpEventQueue();

    await store.reset();
    expect(store.findBySku('A-100')!.qty, 12);
    expect(store.history, isEmpty);

    final after = await launch();
    expect(after.findBySku('A-100')!.qty, 12);
    expect(after.history, isEmpty);
  });

  test('history keeps only the latest records', () async {
    final store = await launch();
    for (var i = 0; i < StockStore.maxHistory + 3; i++) {
      store.receive('A-100', 1);
    }

    expect(store.history, hasLength(StockStore.maxHistory));
    expect(store.history.first.stockAfter, 12 + StockStore.maxHistory + 3);
  });

  testWidgets('the reset button asks before resetting', (tester) async {
    final store = (await tester.runAsync(launch))!;
    store.ship('A-100', 2);
    await tester.pumpWidget(StockFlowApp(store: store));
    await tester.tap(find.widgetWithText(NavigationDestination, 'Обзор'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Сбросить данные'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(store.findBySku('A-100')!.qty, 10);

    await tester.tap(find.byTooltip('Сбросить данные'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Сбросить'));
      await tester.pump();
      await pumpEventQueue();
    });
    await tester.pumpAndSettle();
    expect(store.findBySku('A-100')!.qty, 12);
  });

  testWidgets('an operation from another day is shown with its date',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'stock': '{"products": [{"sku": "A-100", "name": "Кружка", "qty": 5}],'
          '"history": [{"sku": "A-100", "productName": "Кружка",'
          '"operation": "receive", "qty": 5, "stockAfter": 5,'
          '"time": "2020-03-07T09:05:00"}]}',
    });
    final store = (await tester.runAsync(launch))!;
    await tester.pumpWidget(StockFlowApp(store: store));
    await tester.tap(find.widgetWithText(NavigationDestination, 'Операции'));
    await tester.pumpAndSettle();

    expect(find.text('Приход · A-100 · 07.03 09:05'), findsOneWidget);
  });
}
