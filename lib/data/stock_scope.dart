import 'package:flutter/widgets.dart';

import 'stock_store.dart';

/// Makes the one [StockStore] reachable from any screen:
/// `StockScope.of(context)`. Widgets that call it rebuild when stock changes.
class StockScope extends InheritedNotifier<StockStore> {
  const StockScope({
    super.key,
    required StockStore store,
    required super.child,
  }) : super(notifier: store);

  static StockStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StockScope>();
    assert(scope != null, 'No StockScope above this widget');
    return scope!.notifier!;
  }
}
