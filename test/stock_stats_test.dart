import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/logic/stock_stats.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/models/stock_movement.dart';
import 'package:stockflow/models/stock_operation.dart';
import 'package:stockflow/widgets/chart_grid.dart';
import 'package:stockflow/widgets/nav_bar.dart';
import 'package:stockflow/widgets/week_charts.dart';

/// Numbers behind the charts on the tab "Обзор", and the charts themselves.
void main() {
  // 2 March 2026: the week goes back into February.
  final today = DateTime(2026, 3, 2, 15, 30);

  StockMovement move(
    StockOperation operation,
    int qty,
    DateTime time, {
    String sku = 'A-100',
    String name = 'Кружка',
  }) =>
      StockMovement(
        sku: sku,
        productName: name,
        operation: operation,
        qty: qty,
        stockAfter: 0,
        time: time,
      );

  const receive = StockOperation.receive;
  const ship = StockOperation.ship;

  group('dailyTotals', () {
    test('seven days in a row, today last, empty days are zeros', () {
      final days = dailyTotals([], today: today);

      expect(days, hasLength(7));
      expect(days.first.day, DateTime(2026, 2, 24));
      expect(days.last.day, DateTime(2026, 3, 2));
      expect(days.every((d) => d.received == 0 && d.shipped == 0), isTrue);
    });

    test('sums each day apart, ignores older ones', () {
      final days = dailyTotals([
        move(receive, 5, DateTime(2026, 3, 2, 14)),
        move(ship, 2, DateTime(2026, 3, 2, 0, 0)),
        move(receive, 1, DateTime(2026, 3, 1, 23, 59)),
        move(receive, 3, DateTime(2026, 2, 24, 0, 0)),
        move(ship, 100, DateTime(2026, 2, 23, 23, 59)),
        move(receive, 4, DateTime(2026, 3, 2, 9)),
      ], today: today);

      expect((days[6].received, days[6].shipped), (9, 2));
      expect((days[5].received, days[5].shipped), (1, 0));
      expect((days[0].received, days[0].shipped), (3, 0));
    });
  });

  group('topShipped', () {
    test('sums by SKU, the biggest first, receives do not count', () {
      final top = topShipped([
        move(ship, 2, today, sku: 'A', name: 'Новое имя'),
        move(ship, 9, today, sku: 'B', name: 'Б'),
        move(ship, 3, today, sku: 'A', name: 'Старое имя'),
        move(receive, 50, today, sku: 'C', name: 'В'),
        move(ship, 99, DateTime(2026, 2, 23), sku: 'D', name: 'Давно'),
      ], today: today);

      expect(top, [
        (sku: 'B', name: 'Б', qty: 9),
        (sku: 'A', name: 'Новое имя', qty: 5),
      ]);
    });

    test('only the first five', () {
      final top = topShipped([
        for (var i = 1; i <= 8; i++) move(ship, i, today, sku: 'S$i'),
      ], today: today);

      expect([for (final p in top) p.qty], [8, 7, 6, 5, 4]);
    });
  });

  test('axis steps are round and two of them cover the maximum', () {
    expect([1, 2, 3, 4, 5, 10, 11, 25, 99, 101, 1000000].map(axisStep),
        [1, 1, 2, 2, 3, 5, 10, 20, 50, 100, 500000]);
  });

  test('axis labels', () {
    expect(axisLabel(500), '500');
    expect(axisLabel(20000), '20 тыс.');
    expect(axisLabel(5000000), '5 млн');
  });

  group('charts', () {
    late StockStore store;

    Future<void> openTab(WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(StockFlowApp(store: store));
      await tester.tap(find.widgetWithText(NavTab, 'Обзор'));
      await tester.pumpAndSettle();
    }

    setUp(() {
      store = StockStore(products: const [
        Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
      ]);
    });

    testWidgets('an empty week says so and shows no chart', (tester) async {
      await openTab(tester);

      expect(find.textContaining('операций не было'), findsOneWidget);
      expect(find.text('Пришло'), findsNothing);
      expect(find.text('Больше всего списали'), findsNothing);
    });

    testWidgets('totals of the week, then of the tapped day', (tester) async {
      final semantics = tester.ensureSemantics();
      store.receive('A-100', 30);
      store.ship('A-100', 11);
      await openTab(tester);

      final charts = find.byType(WeekCharts);
      Finder inCharts(String text) =>
          find.descendant(of: charts, matching: find.text(text));

      expect(find.text('Всего за 7 дней'), findsOneWidget);
      expect(inCharts('30 шт.'), findsOneWidget);
      // Once in the totals and once next to the product.
      expect(inCharts('11 шт.'), findsNWidgets(2));
      expect(inCharts('Кружка белая'), findsOneWidget);

      // Six days without operations and today.
      final empty = find.bySemanticsLabel(RegExp('пришло 0 шт., ушло 0 шт.'));
      expect(empty, findsNWidgets(6));
      expect(find.bySemanticsLabel(RegExp('пришло 30 шт., ушло 11 шт.')),
          findsOneWidget);

      await tester.tap(empty.first);
      await tester.pumpAndSettle();
      expect(find.text('Всего за 7 дней'), findsNothing);
      expect(inCharts('0 шт.'), findsNWidgets(2));

      await tester.tap(empty.first);
      await tester.pumpAndSettle();
      expect(find.text('Всего за 7 дней'), findsOneWidget);
      semantics.dispose();
    });
  });
}
