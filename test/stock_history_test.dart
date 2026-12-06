import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/models/stock_operation.dart';

void main() {
  late StockStore store;

  setUp(() {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
    ]);
  });

  test('history is empty at start', () {
    expect(store.history, isEmpty);
  });

  test('each operation is recorded, newest first', () {
    store.receive('A-100', 5);
    store.ship('A-100', 3);

    expect(store.history, hasLength(2));

    final last = store.history.first;
    expect(last.operation, StockOperation.ship);
    expect(last.sku, 'A-100');
    expect(last.productName, 'Кружка белая');
    expect(last.qty, 3);
    expect(last.stockAfter, 14);

    final first = store.history.last;
    expect(first.operation, StockOperation.receive);
    expect(first.qty, 5);
    expect(first.stockAfter, 17);
  });

  test('the time of the operation is saved', () {
    final before = DateTime.now();
    store.receive('A-100', 1);
    final after = DateTime.now();

    final time = store.history.first.time;
    expect(time.isBefore(before), isFalse);
    expect(time.isAfter(after), isFalse);
  });

  test('a refused operation is not recorded', () {
    expect(() => store.ship('A-100', 100), throwsA(isA<StockException>()));
    expect(() => store.receive('A-100', 0), throwsA(isA<StockException>()));

    expect(store.history, isEmpty);
  });
}
