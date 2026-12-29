import 'package:flutter/material.dart';

import '../models/stock_movement.dart';
import '../models/stock_operation.dart';
import '../theme.dart';

/// One line of the history: icon, product, time, "+5 шт." and stock after.
class MovementTile extends StatelessWidget {
  const MovementTile({
    super.key,
    required this.movement,
    this.showProduct = true,
    this.onTap,
  });

  final StockMovement movement;

  /// False on the screen of one product: its name is already in the title.
  final bool showProduct;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isReceive = movement.operation == StockOperation.receive;
    final color =
        isReceive ? theme.colorScheme.received : theme.colorScheme.shipped;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(14),
        ),
        // Into the warehouse and out of it.
        child: Icon(
          isReceive ? Icons.south_west : Icons.north_east,
          color: color,
        ),
      ),
      titleTextStyle: theme.textTheme.titleMedium
          ?.copyWith(color: theme.colorScheme.onSurface),
      title: Text(
        showProduct ? movement.productName : movement.operation.label,
      ),
      subtitle: Text(
        showProduct
            ? '${movement.operation.label} · ${movement.sku} · '
                '${movementTime(movement.time)}'
            : movementTime(movement.time),
      ),
      // Shrinks a little when the font on the phone is large.
      trailing: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              signedQty(movement),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
            Text(
              'остаток ${movement.stockAfter}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// "+5 шт." or "−5 шт."
String signedQty(StockMovement m) =>
    '${m.operation == StockOperation.receive ? '+' : '−'}${m.qty} шт.';

/// "09:05" for today, "24.12 09:05" for other days.
String movementTime(DateTime t) {
  final hh = t.hour.toString().padLeft(2, '0');
  final mm = t.minute.toString().padLeft(2, '0');
  if (DateUtils.isSameDay(t, DateTime.now())) return '$hh:$mm';

  final day = t.day.toString().padLeft(2, '0');
  final month = t.month.toString().padLeft(2, '0');
  return '$day.$month $hh:$mm';
}
