import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stockflow/app.dart';
import 'package:stockflow/data/stock_store.dart';
import 'package:stockflow/logic/stock_level.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/widgets/nav_bar.dart';
import 'package:stockflow/widgets/warehouse_rack.dart';

/// Stock drawn as boxes, and the rack on the "Обзор" tab.
void main() {
  int boxes(int qty, {int lowStock = 5}) =>
      boxesFor(Product(sku: 'A', name: 'A', qty: qty, lowStock: lowStock));

  test('one or two boxes mean "low", more mean "enough"', () {
    expect(boxes(0), 0);
    expect(boxes(1), 1);
    expect(boxes(5), 2);
    expect(boxes(6), 3);
    expect(boxes(1000000), maxBoxes);

    // Its own threshold moves the scale.
    expect(boxes(100, lowStock: 100), 2);
    expect(boxes(101, lowStock: 100), 3);

    // Without a threshold there is still a scale to draw.
    expect(boxes(1, lowStock: 0), 1);
    expect(boxes(0, lowStock: 0), 0);
  });

  Future<void> openOverview(WidgetTester tester, List<Product> products) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester
        .pumpWidget(StockFlowApp(store: StockStore(products: products)));
    await tester.tap(find.widgetWithText(NavTab, 'Обзор'));
    await tester.pumpAndSettle();
  }

  testWidgets('a slot opens its product', (tester) async {
    await openOverview(tester, const [
      Product(sku: 'A-100', name: 'Кружка', qty: 12),
      Product(sku: 'B-200', name: 'Футболка', qty: 40),
    ]);

    await tester.tap(find.descendant(
      of: find.byType(WarehouseRack),
      matching: find.text('B-200'),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Сейчас на складе: 40 шт.'), findsOneWidget);
  });

  testWidgets('a big warehouse shows the emptiest products', (tester) async {
    await openOverview(tester, [
      for (var i = 1; i <= 30; i++)
        Product(sku: 'S-$i', name: 'Товар $i', qty: 100 + i),
      const Product(sku: 'LAST', name: 'Последний', qty: 0),
    ]);

    Finder inRack(String text) => find.descendant(
          of: find.byType(WarehouseRack),
          matching: find.text(text),
        );
    expect(inRack('LAST'), findsOneWidget);
    expect(inRack('S-1'), findsOneWidget);
    expect(inRack('S-30'), findsNothing);
    expect(find.textContaining('Показаны 24 из 31'), findsOneWidget);
  });
}
