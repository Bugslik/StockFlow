import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../models/stock_movement.dart';
import '../models/stock_operation.dart';
import '../theme.dart';
import '../widgets/status_message.dart';

/// Tab 2: latest stock movements (what was received or shipped, and when).
class OperationsScreen extends StatelessWidget {
  const OperationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = StockScope.of(context).history;

    return Scaffold(
      appBar: AppBar(title: const Text('Операции')),
      body: history.isEmpty
          ? const StatusMessage(
              icon: Icons.history,
              title: 'Пока нет операций',
              description: 'Примите или спишите товар — '
                  'операция появится здесь.',
            )
          : ListView.separated(
              itemCount: history.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) => _MovementTile(movement: history[i]),
            ),
    );
  }
}

/// One line of the history: icon, product, time, "+5 шт." and stock after.
class _MovementTile extends StatelessWidget {
  const _MovementTile({required this.movement});

  final StockMovement movement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isReceive = movement.operation == StockOperation.receive;
    final color =
        isReceive ? theme.colorScheme.received : theme.colorScheme.shipped;
    final sign = isReceive ? '+' : '−';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(isReceive ? Icons.add : Icons.remove, color: color),
      ),
      title: Text(movement.productName),
      subtitle: Text(
        '${movement.operation.label} · ${movement.sku} · ${_time(movement.time)}',
      ),
      // Shrinks a little when the font on the phone is large.
      trailing: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$sign${movement.qty} шт.',
              style: TextStyle(
                fontFamily: condensedFont,
                fontSize: 20,
                fontWeight: FontWeight.w700,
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

  /// "09:05" for today, "24.12 09:05" for other days.
  static String _time(DateTime t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    if (DateUtils.isSameDay(t, DateTime.now())) return '$hh:$mm';

    final day = t.day.toString().padLeft(2, '0');
    final month = t.month.toString().padLeft(2, '0');
    return '$day.$month $hh:$mm';
  }
}
