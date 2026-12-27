import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../models/stock_operation.dart';
import '../screens/pick_product_screen.dart';
import '../screens/scanner_screen.dart';
import 'product_form_sheet.dart';
import 'stock_operation_sheet.dart';

enum _UnknownCode { create, link }

/// Scans a barcode and opens the receive / ship form of its product.
/// A code nobody has yet can be given to a new or an existing product.
Future<void> scanProduct(
  BuildContext context, {
  StockOperation initialOperation = StockOperation.receive,
}) async {
  final store = StockScope.of(context);

  final code = await showScanner(context);
  if (code == null || !context.mounted) return;

  var product = store.findByCode(code);
  if (product == null) {
    final choice = await _askAboutUnknown(
      context,
      code,
      canLink: store.products.any((p) => p.barcode.isEmpty),
    );
    if (choice == null || !context.mounted) return;
    if (choice == _UnknownCode.create) {
      return showAddProductSheet(context, barcode: code);
    }

    product = await pickProductWithoutBarcode(context);
    if (product == null || !context.mounted) return;
    store.updateProduct(
      product.sku,
      sku: product.sku,
      name: product.name,
      barcode: code,
    );
  }

  return showStockOperationSheet(
    context,
    sku: product.sku,
    initialOperation: initialOperation,
  );
}

Future<_UnknownCode?> _askAboutUnknown(
  BuildContext context,
  String code, {
  required bool canLink,
}) {
  final theme = Theme.of(context);

  return showModalBottomSheet<_UnknownCode>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Незнакомый код', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(code, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Ни у одного товара такого нет. Запомните его, и в следующий раз '
            'товар откроется сразу.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          if (canLink) ...[
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(sheetContext).pop(_UnknownCode.link),
              icon: const Icon(Icons.link),
              label: const Text('Привязать к товару'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(sheetContext).pop(_UnknownCode.create),
            icon: const Icon(Icons.add),
            label: const Text('Создать новый товар'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    ),
  );
}
