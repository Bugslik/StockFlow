import 'package:flutter/material.dart';

import '../logic/stock_level.dart';
import '../models/product.dart';
import '../theme.dart';

/// A thin row of boxes under the number in the list: how full the shelf is.
class StockGauge extends StatelessWidget {
  const StockGauge(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final boxes = boxesFor(product);
    final color = product.isLowStock ? colors.amber : colors.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < maxBoxes; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 7,
            height: 7,
            margin: EdgeInsets.only(left: i == 0 ? 0 : 2),
            decoration: BoxDecoration(
              color: i < boxes
                  ? color
                  : product.isOutOfStock
                      ? colors.error.withValues(alpha: 0.25)
                      : colors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}
