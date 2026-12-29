import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../widgets/content_sheet.dart';
import '../widgets/movement_tile.dart';
import '../widgets/status_message.dart';
import 'product_history_screen.dart';

/// Tab 2: latest stock movements (what was received or shipped, and when).
/// Tapping one opens the history of its product.
class OperationsScreen extends StatelessWidget {
  const OperationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StockScope.of(context);
    final history = store.history;

    return Scaffold(
      appBar: AppBar(title: const Text('Операции')),
      body: ContentSheet(
        child: history.isEmpty
          ? const StatusMessage(
              icon: Icons.history,
              title: 'Пока нет операций',
              description: 'Примите или спишите товар — '
                  'операция появится здесь.',
            )
          : ListView.builder(
              padding: EdgeInsets.only(
                top: 10,
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: history.length,
              itemBuilder: (_, i) => MovementTile(
                movement: history[i],
                // A deleted product has nothing to open.
                onTap: store.findBySku(history[i].sku) == null
                    ? null
                    : () => showProductHistory(context, history[i].sku),
              ),
            ),
      ),
    );
  }
}
