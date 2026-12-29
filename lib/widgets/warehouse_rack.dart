import 'package:flutter/material.dart';

import '../logic/stock_level.dart';
import '../models/product.dart';
import '../theme.dart';

/// The warehouse as a rack: a slot for every product with boxes in it.
/// One row of boxes is left when the product is running low, none when it is
/// out. Tapping a slot opens the product.
class WarehouseRack extends StatelessWidget {
  const WarehouseRack({
    super.key,
    required this.products,
    required this.onTap,
  });

  final List<Product> products;
  final ValueChanged<Product> onTap;

  static const _perShelf = 6;
  static const _maxSlots = 24;

  @override
  Widget build(BuildContext context) {
    final shown = _shown();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var start = 0; start < shown.length; start += _perShelf)
          Padding(
            padding: EdgeInsets.only(top: start == 0 ? 0 : 14),
            child: Row(
              children: [
                for (var i = start; i < start + _perShelf; i++)
                  Expanded(
                    child: i < shown.length
                        ? _Slot(product: shown[i], onTap: () => onTap(shown[i]))
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
        if (shown.length < products.length)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'Показаны ${shown.length} из ${products.length}, '
              'сначала те, что заканчиваются',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onPanelMuted,
                  ),
            ),
          ),
      ],
    );
  }

  /// Every product keeps its place on the rack. If there are too many,
  /// the emptiest ones are shown.
  List<Product> _shown() {
    if (products.length <= _maxSlots) return products;
    final sorted = [...products]..sort((a, b) {
        final order = boxesFor(a).compareTo(boxesFor(b));
        return order != 0 ? order : a.qty.compareTo(b.qty);
      });
    return sorted.sublist(0, _maxSlots);
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final boxes = boxesFor(product);
    final color = product.isLowStock ? colors.panelLow : colors.panelAccent;

    return Semantics(
      button: true,
      label: '${product.name}: ${product.qty} шт.',
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: '${product.name}: ${product.qty} шт.',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Column(
            children: [
              const SizedBox(height: 4),
              for (var row = maxBoxes ~/ 2 - 1; row >= 0; row--)
                Padding(
                  padding: const EdgeInsets.fromLTRB(5, 0, 5, 2),
                  child: Row(
                    children: [
                      _box(colors, row * 2 < boxes ? color : null, row),
                      const SizedBox(width: 2),
                      _box(colors, row * 2 + 1 < boxes ? color : null, row),
                    ],
                  ),
                ),
              // The beam: together they make one shelf.
              Container(
                height: 3,
                color: product.isOutOfStock
                    ? colors.panelEmpty
                    : colors.onPanelMuted.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(
                  product.sku,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: condensedFont,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: product.isOutOfStock
                        ? colors.panelEmpty
                        : colors.onPanelMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A place for one box; [color] is null if it is empty.
  Widget _box(ColorScheme colors, Color? color, int row) {
    return Expanded(
      child: AnimatedContainer(
        // The lower rows fill first.
        duration: Duration(milliseconds: 250 + row * 100),
        curve: Curves.easeOutCubic,
        height: 10,
        decoration: BoxDecoration(
          color: color ?? colors.onPanel.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(2.5),
        ),
      ),
    );
  }
}
