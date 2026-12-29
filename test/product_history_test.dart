import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/screens/product_history_screen.dart';
import 'package:stockflow/widgets/nav_bar.dart';
import 'package:stockflow/widgets/stock_line_chart.dart';
import 'package:stockflow/widgets/stock_operation_form.dart';

/// History of one product: the screen, and the records behind it.
void main() {
  late StockStore store;

  setUp(() {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
      Product(sku: 'B-200', name: 'Футболка M', qty: 0),
    ]);
  });

  group('store', () {
    test('history of one product only, newest first', () {
      store.receive('A-100', 5);
      store.receive('B-200', 7);
      store.ship('A-100', 2);

      expect([for (final m in store.historyOf('A-100')) m.qty], [2, 5]);
      expect(store.historyOf('C-300'), isEmpty);
    });

    test('a new SKU keeps the history, with the old name in it', () {
      store.receive('A-100', 5);
      store.receive('B-200', 7);
      store.updateProduct('A-100', sku: 'A-1', name: 'Чашка');

      expect(store.historyOf('A-100'), isEmpty);
      expect(store.historyOf('A-1').single.qty, 5);
      expect(store.historyOf('A-1').single.productName, 'Кружка белая');
      expect(store.historyOf('B-200').single.qty, 7);
    });
  });

  group('screen', () {
    final screen = find.byType(ProductHistoryScreen);
    Finder onScreen(Finder finder) =>
        find.descendant(of: screen, matching: finder);

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openHistory(WidgetTester tester) async {
      await tester.pumpWidget(StockFlowApp(store: store));
      await tap(tester, find.text('Кружка белая'));
      await tap(tester, find.byTooltip('История товара'));
    }

    testWidgets('opens from the product card; no operations yet',
        (tester) async {
      store.receive('B-200', 7);
      await openHistory(tester);

      expect(find.byType(StockOperationForm), findsNothing);
      expect(onScreen(find.text('12 шт.')), findsOneWidget);
      expect(find.textContaining('ещё не было'), findsOneWidget);
      expect(find.byType(StockLineChart), findsNothing);
      expect(onScreen(find.text('+7 шт.')), findsNothing);
    });

    testWidgets('an operation made here appears at once', (tester) async {
      await openHistory(tester);

      await tap(tester, onScreen(find.text('Расход')));
      expect(find.byTooltip('История товара'), findsNothing);
      expect(find.byTooltip('Изменить товар'), findsNothing);
      await tester.enterText(find.byType(TextField).hitTestable(), '4');
      await tester.pump();
      await tap(tester, find.widgetWithText(FilledButton, 'Списать'));

      expect(find.byType(StockLineChart), findsOneWidget);
      expect(onScreen(find.text('8 шт.')), findsOneWidget);
      expect(onScreen(find.text('−4 шт.')), findsOneWidget);
      expect(onScreen(find.text('остаток 8')), findsOneWidget);
    });

    testWidgets('tapping the chart tells about the nearest operation',
        (tester) async {
      store.receive('A-100', 5);
      await openHistory(tester);
      expect(find.textContaining('Проведите по графику'), findsOneWidget);

      await tap(tester, find.byType(StockLineChart));

      expect(find.textContaining('· +5 шт. · остаток 17'), findsOneWidget);
    });

    testWidgets('opens from "Операции", but not for a deleted product',
        (tester) async {
      store.receive('A-100', 5);
      store.receive('B-200', 7);
      store.deleteProduct('B-200');
      await tester.pumpWidget(StockFlowApp(store: store));
      await tap(tester, find.widgetWithText(NavTab, 'Операции'));

      await tap(tester, find.text('+7 шт.'));
      expect(screen, findsNothing);
      await tap(tester, find.text('+5 шт.'));
      expect(screen, findsOneWidget);
    });
  });
}
