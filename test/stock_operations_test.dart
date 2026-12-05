import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';

void main() {
  late StockStore store;

  setUp(() {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
      Product(sku: 'B-200', name: 'Футболка M', qty: 0),
    ]);
  });

  int qtyOf(String sku) => store.findBySku(sku)!.qty;

  /// Message of the StockException that [action] throws.
  String errorOf(void Function() action) {
    try {
      action();
    } on StockException catch (e) {
      return e.message;
    }
    fail('Expected a StockException');
  }

  group('receive', () {
    test('adds to the stock', () {
      store.receive('A-100', 5);
      expect(qtyOf('A-100'), 17);
    });

    test('works for a product that ran out', () {
      store.receive('B-200', 3);
      expect(qtyOf('B-200'), 3);
    });
  });

  group('ship', () {
    test('takes from the stock', () {
      store.ship('A-100', 3);
      expect(qtyOf('A-100'), 9);
    });

    test('can take everything down to zero', () {
      store.ship('A-100', 12);
      expect(qtyOf('A-100'), 0);
    });

    test('refuses to go below zero and keeps the stock', () {
      expect(
        errorOf(() => store.ship('A-100', 13)),
        'Нельзя списать 13 шт. — на складе только 12 шт.',
      );
      expect(qtyOf('A-100'), 12);
    });

    test('refuses when the product ran out', () {
      expect(
        errorOf(() => store.ship('B-200', 1)),
        'Нельзя списать 1 шт. — на складе только 0 шт.',
      );
    });
  });

  group('both operations', () {
    test('reject zero and negative quantity', () {
      const message = 'Количество должно быть больше нуля';
      expect(errorOf(() => store.receive('A-100', 0)), message);
      expect(errorOf(() => store.receive('A-100', -5)), message);
      expect(errorOf(() => store.ship('A-100', 0)), message);
      expect(errorOf(() => store.ship('A-100', -1)), message);
      expect(qtyOf('A-100'), 12);
    });

    test('reject an unknown SKU', () {
      const message = 'Товар с артикулом Z-999 не найден';
      expect(errorOf(() => store.receive('Z-999', 1)), message);
      expect(errorOf(() => store.ship('Z-999', 1)), message);
    });

    test('tell listeners, so screens update at once', () {
      var calls = 0;
      store.addListener(() => calls++);

      store.receive('A-100', 1);
      store.ship('A-100', 1);

      expect(calls, 2);
    });

    test('a refused operation does not notify', () {
      var calls = 0;
      store.addListener(() => calls++);

      expect(() => store.ship('A-100', 100), throwsA(isA<StockException>()));

      expect(calls, 0);
    });
  });
}
