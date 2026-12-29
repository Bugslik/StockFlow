import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';
import '../models/stock_operation.dart';
import '../theme.dart';
import '../widgets/animated_number.dart';
import '../widgets/chart_grid.dart';
import '../widgets/content_sheet.dart';
import '../widgets/movement_tile.dart';
import '../widgets/status_message.dart';
import '../widgets/stock_line_chart.dart';
import '../widgets/stock_operation_sheet.dart';

/// Opens the history of the product with this [sku] over the current tab.
Future<void> showProductHistory(BuildContext context, String sku) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ProductHistoryScreen(sku: sku)),
    );

/// One product: its stock now, how it was changing and every operation.
class ProductHistoryScreen extends StatelessWidget {
  const ProductHistoryScreen({super.key, required this.sku});

  final String sku;

  @override
  Widget build(BuildContext context) {
    final store = StockScope.of(context);
    final product = store.findBySku(sku);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const StatusMessage(
          icon: Icons.search_off,
          title: 'Товар не найден',
          description: 'Возможно, его удалили.',
        ),
      );
    }

    final movements = store.historyOf(sku);
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: ContentSheet(
        child: ListView.builder(
        itemCount: movements.length + 1,
        itemBuilder: (_, i) => i == 0
            ? _Header(product: product, movements: movements)
            : MovementTile(movement: movements[i - 1], showProduct: false),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: _button(context, StockOperation.receive, Icons.add),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _button(context, StockOperation.ship, Icons.remove),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(BuildContext context, StockOperation operation, IconData icon) {
    return FilledButton.icon(
      onPressed: () => showStockOperationSheet(
        context,
        sku: sku,
        initialOperation: operation,
        fromHistory: true,
      ),
      icon: Icon(icon),
      label: Text(operation.label),
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    );
  }
}

/// Stock now, the line chart and how much came and went in total.
class _Header extends StatelessWidget {
  const _Header({required this.product, required this.movements});

  final Product product;
  final List<StockMovement> movements;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    var received = 0;
    var shipped = 0;
    for (final m in movements) {
      switch (m.operation) {
        case StockOperation.receive:
          received += m.qty;
        case StockOperation.ship:
          shipped += m.qty;
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${product.sku} · сейчас на складе',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedNumber(
                product.qty,
                size: 52,
                unit: ' шт.',
                color: product.isOutOfStock
                    ? colors.error
                    : product.isLowStock
                        ? colors.warning
                        : colors.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (movements.isEmpty)
            Text(
              'Операций с этим товаром ещё не было. Примите или спишите его — '
              'здесь появятся график и журнал.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            )
          else ...[
            StockLineChart(movements: movements),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: LegendValue(
                    label: 'Всего пришло',
                    value: received,
                    color: colors.received,
                  ),
                ),
                Expanded(
                  child: LegendValue(
                    label: 'Всего ушло',
                    value: shipped,
                    color: colors.shipped,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
