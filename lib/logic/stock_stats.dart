import '../models/stock_movement.dart';
import '../models/stock_operation.dart';

/// How many units came in and went out on one day.
typedef DayTotals = ({DateTime day, int received, int shipped});

/// How many units of one product were shipped.
typedef ShippedProduct = ({String sku, String name, int qty});

/// Totals for the last [days] days, the oldest first and [today] last.
/// Days without operations are there too, with zeros.
List<DayTotals> dailyTotals(
  List<StockMovement> history, {
  required DateTime today,
  int days = 7,
}) {
  return [
    for (var ago = days - 1; ago >= 0; ago--)
      _totalsOf(history, DateTime(today.year, today.month, today.day - ago)),
  ];
}

DayTotals _totalsOf(List<StockMovement> history, DateTime day) {
  var received = 0;
  var shipped = 0;
  for (final m in history) {
    if (_dayOf(m.time) != day) continue;
    switch (m.operation) {
      case StockOperation.receive:
        received += m.qty;
      case StockOperation.ship:
        shipped += m.qty;
    }
  }
  return (day: day, received: received, shipped: shipped);
}

/// Products shipped the most over the same days as [dailyTotals].
List<ShippedProduct> topShipped(
  List<StockMovement> history, {
  required DateTime today,
  int days = 7,
  int limit = 5,
}) {
  final first = DateTime(today.year, today.month, today.day - days + 1);
  final last = _dayOf(today);

  final bySku = <String, ShippedProduct>{};
  for (final m in history) {
    final day = _dayOf(m.time);
    if (m.operation != StockOperation.ship) continue;
    if (day.isBefore(first) || day.isAfter(last)) continue;

    // History goes from new to old, so the first name met is the latest one.
    final known = bySku[m.sku];
    bySku[m.sku] = (
      sku: m.sku,
      name: known?.name ?? m.productName,
      qty: (known?.qty ?? 0) + m.qty,
    );
  }

  final result = bySku.values.toList()..sort((a, b) => b.qty.compareTo(a.qty));
  return result.take(limit).toList();
}

DateTime _dayOf(DateTime time) => DateTime(time.year, time.month, time.day);

/// Step of a chart axis: a round number (1…5, 10…50, 100…), two of which
/// are enough for [max].
int axisStep(int max) {
  var power = 1;
  while (true) {
    for (final digit in const [1, 2, 3, 4, 5]) {
      if (digit * power * 2 >= max) return digit * power;
    }
    power *= 10;
  }
}
