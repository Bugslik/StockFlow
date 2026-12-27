import 'package:flutter/material.dart';

import '../logic/stock_stats.dart';
import '../models/stock_movement.dart';
import '../theme.dart';
import 'animated_number.dart';

/// The last seven days: units in and out per day, and the most shipped products.
class WeekCharts extends StatelessWidget {
  const WeekCharts({super.key, required this.history});

  final List<StockMovement> history;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateTime.now();
    final days = dailyTotals(history, today: today);
    final top = topShipped(history, today: today);
    final isEmpty = days.every((d) => d.received == 0 && d.shipped == 0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('За неделю', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (isEmpty)
            Text(
              'За последние 7 дней операций не было. Примите или спишите '
              'товар — здесь появятся графики.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else
            _DaysChart(days: days),
          if (top.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Больше всего списали', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            for (final product in top)
              _ShippedRow(product: product, max: top.first.qty),
          ],
        ],
      ),
    );
  }
}

/// Two columns per day, received and shipped. The numbers above are for the
/// whole week, or for one day while it is tapped or under the mouse.
class _DaysChart extends StatefulWidget {
  const _DaysChart({required this.days});

  final List<DayTotals> days;

  @override
  State<_DaysChart> createState() => _DaysChartState();
}

class _DaysChartState extends State<_DaysChart> {
  static const _plotHeight = 132.0;

  DateTime? _tapped;
  DateTime? _hovered;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final days = widget.days;

    var max = 1;
    var received = 0;
    var shipped = 0;
    for (final d in days) {
      if (d.received > max) max = d.received;
      if (d.shipped > max) max = d.shipped;
      received += d.received;
      shipped += d.shipped;
    }
    final step = axisStep(max);

    final active = _hovered ?? _tapped;
    var caption = 'Всего за 7 дней';
    for (final d in days) {
      if (d.day != active) continue;
      caption = _fullDate(d.day);
      received = d.received;
      shipped = d.shipped;
    }

    final labelStyle = Theme.of(context)
        .textTheme
        .labelSmall!
        .copyWith(color: colors.onSurfaceVariant);
    // Axis labels are centered on the grid lines, also with a large font.
    final labelHeight = MediaQuery.textScalerOf(context).scale(16);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          caption,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: _LegendValue(
                label: 'Пришло',
                value: received,
                color: colors.received,
              ),
            ),
            Expanded(
              child: _LegendValue(
                label: 'Ушло',
                value: shipped,
                color: colors.shipped,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: _plotHeight + labelHeight,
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
                      top: labelHeight / 2 + _plotHeight * line - 0.5,
                      child: Container(height: 1, color: colors.outlineVariant),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final d in days)
                        Expanded(
                          child: _DayColumns(
                            totals: d,
                            max: step * 2,
                            plotHeight: _plotHeight,
                            topPadding: labelHeight / 2,
                            isToday: d.day == days.last.day,
                            isActive: d.day == active,
                            onTap: () => setState(() =>
                                _tapped = _tapped == d.day ? null : d.day),
                            onHover: (inside) => setState(
                                () => _hovered = inside ? d.day : null),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One day of the chart; the whole height is the tap target, not just the bars.
class _DayColumns extends StatelessWidget {
  const _DayColumns({
    required this.totals,
    required this.max,
    required this.plotHeight,
    required this.topPadding,
    required this.isToday,
    required this.isActive,
    required this.onTap,
    required this.onHover,
  });

  final DayTotals totals;
  final int max;
  final double plotHeight;
  final double topPadding;
  final bool isToday;
  final bool isActive;
  final VoidCallback onTap;
  final ValueChanged<bool> onHover;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: isActive,
      label: '${_fullDate(totals.day)}: пришло ${totals.received} шт., '
          'ушло ${totals.shipped} шт.',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        onHover: onHover,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.only(top: topPadding, bottom: 4),
          decoration: BoxDecoration(
            color: isActive ? colors.onSurface.withValues(alpha: 0.07) : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              SizedBox(
                height: plotHeight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _bar(context, totals.received, colors.received),
                    const SizedBox(width: 2),
                    _bar(context, totals.shipped, colors.shipped),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _weekdays[totals.day.weekday - 1],
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: isToday || isActive
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, int value, Color color) {
    // Even one unit next to thousands stays visible.
    final height =
        value == 0 ? 0.0 : (plotHeight * value / max).clamp(3.0, plotHeight);

    return AnimatedContainer(
      duration: chartDuration(context),
      curve: Curves.easeOutCubic,
      width: 12,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
  }
}

/// A square of the series color, its name and the number: a legend with values.
class _LegendValue extends StatelessWidget {
  const _LegendValue({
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
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ],
    );
  }
}

/// Name, number and a bar whose length is compared to the leader.
class _ShippedRow extends StatelessWidget {
  const _ShippedRow({required this.product, required this.max});

  final ShippedProduct product;
  final int max;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              AnimatedNumber(
                product.qty,
                size: 18,
                unit: ' шт.',
                color: colors.onSurface,
              ),
            ],
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) => Align(
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: chartDuration(context),
                curve: Curves.easeOutCubic,
                width: (constraints.maxWidth * product.qty / max)
                    .clamp(3.0, constraints.maxWidth),
                height: 8,
                decoration: BoxDecoration(
                  color: colors.shipped,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _weekdays = ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс'];
const _months = [
  'января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', //
  'августа', 'сентября', 'октября', 'ноября', 'декабря',
];

/// "чт, 25 декабря"
String _fullDate(DateTime day) =>
    '${_weekdays[day.weekday - 1]}, ${day.day} ${_months[day.month - 1]}';

/// 500 -> "500", 20000 -> "20 тыс.", 5000000 -> "5 млн".
String axisLabel(int value) {
  if (value >= 1000000) return '${groupDigits(value ~/ 1000000)} млн';
  if (value >= 10000) return '${value ~/ 1000} тыс.';
  return groupDigits(value);
}
