import 'package:flutter/material.dart';

import 'animated_number.dart';

/// Axis with three round numbers (0, [step], two steps) and the grid lines.
/// The chart itself goes on top: [builder] gets the distance from its top edge
/// to the upper grid line; the lower one is [plotHeight] below it.
class ChartGrid extends StatelessWidget {
  const ChartGrid({
    super.key,
    required this.step,
    required this.plotHeight,
    required this.builder,
  });

  final int step;
  final double plotHeight;
  final Widget Function(double topPadding) builder;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context)
        .textTheme
        .labelSmall!
        .copyWith(color: colors.onSurfaceVariant);
    // Labels are centered on the grid lines, also with a large font.
    final labelHeight = MediaQuery.textScalerOf(context).scale(16);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: plotHeight + labelHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final value in [step * 2, step, 0])
                SizedBox(
                  height: labelHeight,
                  child: Center(
                    child: Text(axisLabel(value), style: labelStyle),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Stack(
            children: [
              for (final line in [0.0, 0.5, 1.0])
                Positioned(
                  left: 0,
                  right: 0,
                  top: labelHeight / 2 + plotHeight * line - 0.5,
                  child: Container(height: 1, color: colors.outlineVariant),
                ),
              builder(labelHeight / 2),
            ],
          ),
        ),
      ],
    );
  }
}

/// A square of the series color, its name and the number: a legend with values.
class LegendValue extends StatelessWidget {
  const LegendValue({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: AnimatedNumber(
            value,
            size: 28,
            unit: ' шт.',
            color: colors.onSurface,
          ),
        ),
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 500 -> "500", 20000 -> "20 тыс.", 5000000 -> "5 млн".
String axisLabel(int value) {
  if (value >= 1000000) return '${groupDigits(value ~/ 1000000)} млн';
  if (value >= 10000) return '${value ~/ 1000} тыс.';
  return groupDigits(value);
}
