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

  final String sku;
  final String productName;
  final StockOperation operation;
  final int qty;

  /// Stock of the product right after this operation.
  final int stockAfter;

  final DateTime time;
}
