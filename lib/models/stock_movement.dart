import 'stock_operation.dart';

/// One record of the history: what was received or shipped, how much, when.
class StockMovement {
  const StockMovement({
    required this.sku,
    required this.productName,
    required this.operation,
    required this.qty,
    required this.stockAfter,
    required this.time,
  });

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      sku: json['sku'] as String,
      productName: json['productName'] as String,
      operation: StockOperation.values.byName(json['operation'] as String),
      qty: json['qty'] as int,
      stockAfter: json['stockAfter'] as int,
      time: DateTime.parse(json['time'] as String),
    );
  }

  final String sku;
  final String productName;
  final StockOperation operation;
  final int qty;

  /// Stock of the product right after this operation.
  final int stockAfter;

  final DateTime time;

  /// Stock of the product right before this operation.
  int get stockBefore => switch (operation) {
        StockOperation.receive => stockAfter - qty,
        StockOperation.ship => stockAfter + qty,
      };

  /// The same record under another SKU.
  StockMovement withSku(String sku) => StockMovement(
        sku: sku,
        productName: productName,
        operation: operation,
        qty: qty,
        stockAfter: stockAfter,
        time: time,
      );

  Map<String, dynamic> toJson() => {
        'sku': sku,
        'productName': productName,
        'operation': operation.name,
        'qty': qty,
        'stockAfter': stockAfter,
        'time': time.toIso8601String(),
      };
}
