import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme.dart';
import 'animated_number.dart';

/// One row of the products table: name and SKU on the left, stock on the right.
/// Zero stock gets a red tint, a red stripe and a badge; low stock is amber.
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
    final colors = Theme.of(context).colorScheme;
    final empty = product.isOutOfStock;
    final low = product.isLowStock;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      decoration: BoxDecoration(
        color: empty ? colors.emptyRow : colors.emptyRow.withValues(alpha: 0),
        border: Border(
          left: BorderSide(
            color: colors.error.withValues(alpha: empty ? 1 : 0),
            width: 4,
          ),
        ),
      ),
      // Transparent Material above the tint, so the tap ripple is visible.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      _SkuTag(product.sku),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Millions of units shrink instead of pushing out the name.
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AnimatedNumber(
                          product.qty,
                          size: 26,
                          unit: ' шт.',
                          color: empty
                              ? colors.error
                              : low
                                  ? colors.warning
                                  : colors.onSurface,
                        ),
                      ),
                    ),
                    if (empty)
                      _Badge(
                        'Нет в наличии',
                        color: colors.onError,
                        background: colors.error,
                      ),
                    if (low)
                      _Badge(
                        'Мало',
                        color: colors.warning,
                        background: colors.warningContainer,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// SKU that looks like a label on a shelf.
class _SkuTag extends StatelessWidget {
  const _SkuTag(this.sku);

  final String sku;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(4),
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

class _Badge extends StatelessWidget {
  const _Badge(this.text, {required this.color, required this.background});

  final String text;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}
