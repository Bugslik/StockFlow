import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../data/stock_store.dart';
import '../models/product.dart';
import '../models/stock_operation.dart';
import '../theme.dart';
import '../widgets/animated_number.dart';
import '../widgets/product_tile.dart';
import '../widgets/status_message.dart';
import '../widgets/stock_operation_sheet.dart';
import '../widgets/theme_menu.dart';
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
      children: [
        _Totals(products: store.products),
        WeekCharts(history: store.history),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Нужно пополнить',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const Divider(height: 1),
        if (toRestock.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Всех товаров достаточно.'),
          ),
        for (final product in toRestock) ...[
          ProductTile(
            product: product,
            onTap: () => showStockOperationSheet(
              context,
              sku: product.sku,
              initialOperation: StockOperation.receive,
            ),
          ),
          const Divider(height: 1),
        ],
      ],
    );
  }
}

/// Everything in the warehouse on one panel, and how the products are doing.
class _Totals extends StatelessWidget {
  const _Totals({required this.products});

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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.brightness == Brightness.light
                  ? brandColor
                  : colors.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _Total(
                    label: 'Штук на складе',
                    value: units,
                    size: 64,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                _Total(
                  label: 'Позиций',
                  value: products.length,
                  size: 32,
                  color: Colors.white,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _ShareBar(parts: [
            (enough, colors.primary),
            (low, colors.amber),
            (outOfStock, colors.error),
          ]),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Total(
                  label: 'В норме',
                  value: enough,
                  color: colors.primary,
                ),
              ),
              Expanded(
                child: _Total(
                  label: 'Заканчивается',
                  value: low,
                  color: colors.warning,
                ),
              ),
              Expanded(
                child: _Total(
                  label: 'Закончилось',
                  value: outOfStock,
                  color: colors.error,
                ),
              ),
            ],
          ),
        ],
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
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

/// A bar split in proportion: how many products are fine, low and out.
class _ShareBar extends StatelessWidget {
  const _ShareBar({required this.parts});

  final List<(int count, Color color)> parts;

  @override
  Widget build(BuildContext context) {
    final total = parts.fold(0, (sum, part) => sum + part.$1);

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 12,
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: LayoutBuilder(
          builder: (_, constraints) => Row(
            children: [
              for (final (count, color) in parts)
                AnimatedContainer(
                  duration: chartDuration(context),
                  curve: Curves.easeOutCubic,
                  width: total == 0 ? 0 : constraints.maxWidth * count / total,
                  color: color,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
