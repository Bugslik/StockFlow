import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../logic/stock_stats.dart';
import '../models/stock_movement.dart';
import '../models/stock_operation.dart';
import 'chart_grid.dart';
import 'movement_tile.dart';

/// How the stock of one product changed: a line with a step at every
/// operation. Tap it or drag along it to see the operation nearest to
/// the finger.
class StockLineChart extends StatefulWidget {
  const StockLineChart({super.key, required this.movements});

  /// Operations with the product, newest first; at least one.
  final List<StockMovement> movements;

  @override
  State<StockLineChart> createState() => _StockLineChartState();
}

class _StockLineChartState extends State<StockLineChart> {
  static const _plotHeight = 132.0;

  StockMovement? _selected;

  @override
  void didUpdateWidget(StockLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    // After a new operation the caption is about the present again.
    if (widget.movements.first != oldWidget.movements.first) _selected = null;
  }

  void _select(double dx, _Scale scale) {
    final nearest = scale.nearest(dx);
    if (nearest != _selected) setState(() => _selected = nearest);
  }

  void _clear() => setState(() => _selected = null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final movements = widget.movements;
    final selected = _selected;

    var max = _stockBefore(movements.last);
    for (final m in movements) {
      max = math.max(max, m.stockAfter);
    }
    final step = axisStep(max);
    final captionStyle = theme.textTheme.bodyMedium
        ?.copyWith(color: colors.onSurfaceVariant);
    final axisStyle = theme.textTheme.labelSmall
        ?.copyWith(color: colors.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          selected == null
              ? 'Проведите по графику, чтобы увидеть операции'
              : '${movementTime(selected.time)} · ${signedQty(selected)} · '
                  'остаток ${selected.stockAfter}',
          style: selected == null
              ? captionStyle
              : captionStyle?.copyWith(color: colors.onSurface),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: 'График остатка: было ${_stockBefore(movements.last)} шт., '
              'сейчас ${movements.first.stockAfter} шт.',
          child: ChartGrid(
            step: step,
            plotHeight: _plotHeight,
            builder: (topPadding) => LayoutBuilder(
              builder: (context, constraints) {
                final scale = _Scale(
                  movements: movements,
                  now: DateTime.now(),
                  width: constraints.maxWidth,
                );
                return MouseRegion(
                  onHover: (event) => _select(event.localPosition.dx, scale),
                  onExit: (_) => _clear(),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) => _select(d.localPosition.dx, scale),
                    onHorizontalDragUpdate: (d) =>
                        _select(d.localPosition.dx, scale),
                    child: CustomPaint(
                      size: Size(
                        constraints.maxWidth,
                        topPadding * 2 + _plotHeight,
                      ),
                      painter: _LinePainter(
                        scale: scale,
                        max: step * 2,
                        topPadding: topPadding,
                        plotHeight: _plotHeight,
                        selected: selected,
                        line: colors.primary,
                        surface: colors.surface,
                        cursor: colors.outline,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(movementTime(movements.last.time), style: axisStyle),
            Text('сейчас', style: axisStyle),
          ],
        ),
      ],
    );
  }
}

/// Stock right before this operation.
int _stockBefore(StockMovement m) => switch (m.operation) {
      StockOperation.receive => m.stockAfter - m.qty,
      StockOperation.ship => m.stockAfter + m.qty,
    };

/// Turns the time of an operation into a horizontal position: the first
/// operation is near the left edge, the present is near the right one.
class _Scale {
  _Scale({required this.movements, required this.now, required this.width});

  final List<StockMovement> movements;
  final DateTime now;
  final double width;

  /// Room for the line before the first operation and for the last dot.
  static const _left = 10.0;
  static const _right = 8.0;

  double get end => width - _right;

  double x(StockMovement m) {
    final start = movements.last.time;
    // At least a minute, so that a fresh operation does not divide by zero.
    final range = math.max(
      now.difference(start).inMilliseconds,
      Duration.millisecondsPerMinute,
    );
    final part = m.time.difference(start).inMilliseconds / range;
    return _left + (end - _left) * part.clamp(0.0, 1.0);
  }

  StockMovement nearest(double dx) {
    var best = movements.first;
    for (final m in movements) {
      if ((x(m) - dx).abs() < (x(best) - dx).abs()) best = m;
    }
    return best;
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.scale,
    required this.max,
    required this.topPadding,
    required this.plotHeight,
    required this.selected,
    required this.line,
    required this.surface,
    required this.cursor,
  });

  final _Scale scale;
  final int max;
  final double topPadding;
  final double plotHeight;
  final StockMovement? selected;
  final Color line;
  final Color surface;
  final Color cursor;

  double _y(int stock) => topPadding + plotHeight * (1 - stock / max);

  @override
  void paint(Canvas canvas, Size size) {
    final movements = scale.movements;
    final bottom = _y(0);

    var y = _y(_stockBefore(movements.last));
    final path = Path()..moveTo(0, y);
    for (final m in movements.reversed) {
      final x = scale.x(m);
      path.lineTo(x, y);
      y = _y(m.stockAfter);
      path.lineTo(x, y);
    }
    path.lineTo(scale.end, y);

    final area = Path.from(path)
      ..lineTo(scale.end, bottom)
      ..lineTo(0, bottom)
      ..close();
    canvas.drawPath(area, Paint()..color = line.withValues(alpha: 0.1));
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final m = selected;
    if (m == null) {
      _dot(canvas, Offset(scale.end, y));
    } else {
      final x = scale.x(m);
      canvas.drawLine(
        Offset(x, topPadding),
        Offset(x, bottom),
        Paint()..color = cursor,
      );
      _dot(canvas, Offset(x, _y(m.stockAfter)));
    }
  }

  /// A dot with a ring of the background color, so it stands out on the line.
  void _dot(Canvas canvas, Offset center) {
    canvas.drawCircle(center, 7, Paint()..color = surface);
    canvas.drawCircle(center, 5, Paint()..color = line);
  }

  // The present moves on, so the line is a little different every time.
  @override
  bool shouldRepaint(_LinePainter oldDelegate) => true;
}
