import 'package:flutter/material.dart';

import '../models/product.dart';

/// One row of the products table: name and SKU on the left, stock on the right.
/// A product with zero stock gets a red tint, a red stripe and a badge.
class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final empty = product.isOutOfStock;

    return Container(
      decoration: BoxDecoration(
        color: empty ? colors.errorContainer.withValues(alpha: 0.45) : null,
        border: Border(
          left: BorderSide(
            color: empty ? colors.error : Colors.transparent,
            width: 4,
          ),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  product.sku,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${product.qty} шт.',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: empty ? colors.error : colors.onSurface,
                ),
              ),
              if (empty) ...[
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: colors.error,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Нет в наличии',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onError,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
