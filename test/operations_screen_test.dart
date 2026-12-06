import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/models/product.dart';

/// Tab "Операции": shows the history of receives and ships.
void main() {
  late StockStore store;

  Future<void> openTab(WidgetTester tester) async {
    await tester.pumpWidget(StockFlowApp(store: store));
    await tester.tap(find.widgetWithText(NavigationDestination, 'Операции'));
    await tester.pumpAndSettle();
  }

  setUp(() {
    store = StockStore(products: const [
      Product(sku: 'A-100', name: 'Кружка белая', qty: 12),
      Product(sku: 'B-200', name: 'Футболка M', qty: 0),
    ]);
  });

  testWidgets('says so when there were no operations', (tester) async {
    await openTab(tester);

    expect(find.text('Пока нет операций'), findsOneWidget);
  });

  testWidgets('shows each operation, newest on top', (tester) async {
    store.receive('B-200', 5);
    store.ship('A-100', 3);
    await openTab(tester);

    expect(find.text('−3 шт.'), findsOneWidget);
    expect(find.text('остаток 9'), findsOneWidget);
    expect(find.text('+5 шт.'), findsOneWidget);
    expect(find.text('остаток 5'), findsOneWidget);

    // The ship came last, so it is above the receive.
    final shipY = tester.getTopLeft(find.text('−3 шт.')).dy;
    final receiveY = tester.getTopLeft(find.text('+5 шт.')).dy;
    expect(shipY, lessThan(receiveY));
  });

  testWidgets('a new operation appears without reopening the tab',
      (tester) async {
    await openTab(tester);
    expect(find.text('Пока нет операций'), findsOneWidget);

    store.receive('A-100', 2);
    await tester.pump();

    expect(find.text('+2 шт.'), findsOneWidget);
    expect(find.text('Пока нет операций'), findsNothing);
  });
}
