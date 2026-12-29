import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme.dart';
import 'animated_number.dart';
import 'stock_gauge.dart';

/// One row of the products list: name and SKU on the left, stock on the right.
/// Zero stock is on a red background; low stock is amber.
class ProductTile extends StatelessWidget {
  /// Keyed by SKU: when the list is filtered, a row never "counts" from the
  /// stock of one product to the stock of another.
  ProductTile({required this.product, this.onTap})
      : super(key: ValueKey(product.sku));

  final Product product;

  /// Called when the row is tapped (opens receive / ship).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final empty = product.isOutOfStock;
    final low = product.isLowStock;
    final statusColor = empty ? colors.error : colors.warning;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: empty ? colors.emptyRow : colors.emptyRow.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(18),
        ),
        // Transparent Material above the tint, so the tap ripple is visible.
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SkuTag(product.sku),
                            if (empty || low)
                              Text(
                                empty ? 'Нет в наличии' : 'Мало',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: statusColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Millions of units shrink, not push out the name.
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedNumber(
                            product.qty,
                            size: 23,
                            unit: ' шт.',
                            color: empty || low ? statusColor : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      StockGauge(product),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// SKU that looks like a label on a shelf.
class SkuTag extends StatelessWidget {
  const SkuTag(this.sku, {super.key});

  final String sku;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        sku,
        style: TextStyle(
          fontFamily: condensedFont,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
