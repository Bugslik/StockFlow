import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../data/stock_store.dart';
import '../models/product.dart';
import '../models/stock_operation.dart';
import '../theme.dart';
import '../widgets/animated_number.dart';
import '../widgets/content_sheet.dart';
import '../widgets/product_tile.dart';
import '../widgets/status_message.dart';
import '../widgets/stock_operation_sheet.dart';
import '../widgets/theme_menu.dart';
import '../widgets/warehouse_rack.dart';
import '../widgets/week_charts.dart';

/// Tab 4: warehouse at a glance — totals, the last week in charts
/// and what needs restocking.
class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Обзор склада'),
        actions: [
          const ThemeMenu(),
          IconButton(
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Сбросить данные',
            onPressed: () => _confirmReset(context),
          ),
        ],
      ),
      body: _buildBody(context, StockScope.of(context)),
    );
  }

  /// Resetting cannot be undone, so ask first.
  Future<void> _confirmReset(BuildContext context) async {
    final store = StockScope.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Сбросить данные?'),
        content: const Text(
          'Остатки вернутся к начальным, журнал операций очистится. '
          'Отменить это нельзя.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Сбросить'),
          ),
        ],
      ),
    );

    if (confirmed == true) await store.reset();
  }

  Widget _buildBody(BuildContext context, StockStore store) {
    if (store.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (store.error != null) {
      return StatusMessage(
        icon: Icons.error_outline,
        title: 'Ошибка',
        description: store.error!,
      );
    }

    final toRestock = store.productsToRestock;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        12,
        4,
        12,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        _Warehouse(products: store.products),
        const SizedBox(height: 12),
        ContentSheet.group(child: WeekCharts(history: store.history)),
        const SizedBox(height: 12),
        ContentSheet.group(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  'Нужно пополнить',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (toRestock.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text('Всех товаров достаточно.'),
                ),
              for (final product in toRestock)
                ProductTile(
                  product: product,
                  onTap: () => showStockOperationSheet(
                    context,
                    sku: product.sku,
                    initialOperation: StockOperation.receive,
                  ),
                ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }
}

/// Everything in the warehouse on one panel: totals, the rack with a slot for
/// every product and how many of them are fine, low and out.
class _Warehouse extends StatelessWidget {
  const _Warehouse({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    var units = 0;
    for (final p in products) {
      units += p.qty;
    }
    final outOfStock = products.where((p) => p.isOutOfStock).length;
    final low = products.where((p) => p.isLowStock).length;
    final enough = products.length - outOfStock - low;

    return Material(
      color: colors.panel,
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _Total(
                    label: 'Штук на складе',
                    value: units,
                    size: 52,
                    color: colors.onPanel,
                  ),
                ),
                const SizedBox(width: 16),
                _Total(
                  label: 'Позиций',
                  value: products.length,
                  color: colors.onPanel,
                ),
              ],
            ),
            const SizedBox(height: 20),
            WarehouseRack(
              products: products,
              onTap: (product) =>
                  showStockOperationSheet(context, sku: product.sku),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                for (final (label, value, color) in [
                  ('В норме', enough, colors.panelAccent),
                  ('Заканчивается', low, colors.panelLow),
                  ('Закончилось', outOfStock, colors.panelEmpty),
                ])
                  Flexible(
                    child: _Total(label: label, value: value, color: color),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A number with a caption under it.
class _Total extends StatelessWidget {
  const _Total({
    required this.label,
    required this.value,
    required this.color,
    this.size = 28,
  });

  final String label;
  final int value;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Shrinks instead of overflowing when there are millions of units.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: AnimatedNumber(value, size: size, color: color),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onPanelMuted),
        ),
      ],
    );
  }
}
