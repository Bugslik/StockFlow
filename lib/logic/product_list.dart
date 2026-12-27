import '../models/product.dart';

/// Which products to show in the list.
enum StockFilter {
  all('Все'),
  low('Мало'),
  outOfStock('Закончились');

  const StockFilter(this.label);

  final String label;

  bool matches(Product product) => switch (this) {
        all => true,
        low => product.isLowStock,
        outOfStock => product.isOutOfStock,
      };

  List<Product> apply(List<Product> products) =>
      products.where(matches).toList();
}

/// In which order to show them.
enum ProductSort {
  /// As they are stored: recently added products are on top.
  initial('По умолчанию'),
  name('По названию'),
  smallestFirst('Сначала мало'),
  biggestFirst('Сначала много');

  const ProductSort(this.label);

  final String label;

  /// A sorted copy. Products with equal stock go by name.
  List<Product> apply(List<Product> products) {
    final result = [...products];
    switch (this) {
      case initial:
        break;
      case name:
        result.sort(_byName);
      case smallestFirst:
        result.sort((a, b) => _or(a.qty.compareTo(b.qty), a, b));
      case biggestFirst:
        result.sort((a, b) => _or(b.qty.compareTo(a.qty), a, b));
    }
    return result;
  }

  static int _or(int order, Product a, Product b) =>
      order != 0 ? order : _byName(a, b);

  static int _byName(Product a, Product b) {
    final order = _nameKey(a).compareTo(_nameKey(b));
    return order != 0 ? order : a.sku.compareTo(b.sku);
  }

  /// "ё" has its own code after "я", so without this "Ёлка" would be last.
  static String _nameKey(Product p) =>
      p.name.toLowerCase().replaceAll('ё', 'е');
}
