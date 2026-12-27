/// One product in the warehouse: unique SKU, name and how many units are left.
class Product {
  const Product({
    required this.sku,
    required this.name,
    required this.qty,
    this.lowStock = defaultLowStock,
  });

  /// Reads one item of the mock JSON: {"sku": "A-100", "name": "...", "qty": 12}.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      sku: json['sku'] as String,
      name: json['name'] as String,
      qty: json['qty'] as int,
      // The mock list and data saved by older versions do not have it.
      lowStock: json['lowStock'] as int? ?? defaultLowStock,
    );
  }

  final String sku;
  final String name;
  final int qty;

  /// This many units or fewer means the product is running low;
  /// zero turns the warning off.
  final int lowStock;

  static const defaultLowStock = 5;

  bool get isOutOfStock => qty == 0;

  bool get isLowStock => qty > 0 && qty <= lowStock;

  Map<String, dynamic> toJson() =>
      {'sku': sku, 'name': name, 'qty': qty, 'lowStock': lowStock};

  Product copyWith({String? sku, String? name, int? qty, int? lowStock}) {
    return Product(
      sku: sku ?? this.sku,
      name: name ?? this.name,
      qty: qty ?? this.qty,
      lowStock: lowStock ?? this.lowStock,
    );
  }
}
