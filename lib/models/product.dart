/// One product in the warehouse: unique SKU, name and how many units are left.
class Product {
  const Product({required this.sku, required this.name, required this.qty});

  /// Reads one item of the mock JSON: {"sku": "A-100", "name": "...", "qty": 12}.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      sku: json['sku'] as String,
      name: json['name'] as String,
      qty: json['qty'] as int,
    );
  }

  final String sku;
  final String name;
  final int qty;

  bool get isOutOfStock => qty == 0;

  Product copyWith({int? qty}) {
    return Product(sku: sku, name: name, qty: qty ?? this.qty);
  }
}
