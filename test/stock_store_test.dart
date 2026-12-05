import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';

void main() {
  final store = StockStore(products: const [
    Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
    Product(sku: 'B-200', name: 'Футболка M', qty: 0),
    Product(sku: 'B-201', name: 'Футболка L', qty: 7),
  ]);

  List<String> skus(List<Product> list) => [for (final p in list) p.sku];

  test('empty search returns every product', () {
    expect(skus(store.search('')), ['A-100', 'B-200', 'B-201']);
    expect(skus(store.search('   ')), ['A-100', 'B-200', 'B-201']);
  });

  test('search by SKU ignores case', () {
    expect(skus(store.search('b-20')), ['B-200', 'B-201']);
  });

  test('search by part of the name ignores case', () {
    expect(skus(store.search('ФУТБОЛ')), ['B-200', 'B-201']);
    expect(skus(store.search('кружка')), ['A-100']);
  });

  test('no match gives an empty list', () {
    expect(store.search('ноутбук'), isEmpty);
  });

  test('mock JSON item is parsed', () {
    final p = Product.fromJson(
        {'sku': 'B-200', 'name': 'Футболка M', 'qty': 0});
    expect(p.sku, 'B-200');
    expect(p.name, 'Футболка M');
    expect(p.isOutOfStock, isTrue);
  });
}
