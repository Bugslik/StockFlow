import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../data/stock_store.dart';
import '../models/product.dart';
import '../models/stock_operation.dart';
import '../widgets/product_tile.dart';
import '../widgets/status_message.dart';
import '../widgets/stock_operation_sheet.dart';
import '../widgets/theme_menu.dart';

/// Tab 4: warehouse at a glance — totals and what needs restocking.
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
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Нужно пополнить',
            style: Theme.of(context).textTheme.titleMedium,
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

/// Four numbers on top of the screen, two in a row.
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              _TotalCard(label: 'Позиций', value: products.length),
              const SizedBox(width: 12),
              _TotalCard(label: 'Штук на складе', value: units),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _TotalCard(
                label: 'Закончилось',
                value: outOfStock,
                color: outOfStock > 0 ? colors.error : null,
              ),
              const SizedBox(width: 12),
              _TotalCard(label: 'Заканчивается', value: low),
            ],
          ),
        ],
      ),
    );
  }
}

/// A big number with a caption under it.
class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.label, required this.value, this.color});

  final String label;
  final int value;

  /// Color of the number; the usual text color if not set.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$value',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
