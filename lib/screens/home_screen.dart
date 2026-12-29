import 'package:flutter/material.dart';

import '../data/stock_scope.dart';
import '../models/stock_operation.dart';
import '../widgets/nav_bar.dart';
import '../widgets/scan_product.dart';
import 'operations_screen.dart';
import 'overview_screen.dart';
import 'products_screen.dart';
import 'stock_move_screen.dart';

/// Main screen: a floating bar with four tabs and the scan button.
///
/// Tabs live in an [IndexedStack], so each keeps its state
/// (scroll position, typed search) when the user switches away and back.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _moveTab = 2;

  int _currentTab = 0;

  /// What is chosen on the "Приход/Расход" tab. It is here and not there,
  /// because the scan button opens the product with the same operation.
  StockOperation _operation = StockOperation.receive;

  @override
  Widget build(BuildContext context) {
    final store = StockScope.of(context);

    return Scaffold(
      // Lists go on under the floating bar.
      extendBody: true,
      body: IndexedStack(
        index: _currentTab,
        children: [
          const ProductsScreen(),
          const OperationsScreen(),
          StockMoveScreen(
            operation: _operation,
            onOperationChanged: (value) => setState(() => _operation = value),
          ),
          const OverviewScreen(),
        ],
      ),
      bottomNavigationBar: NavBar(
        selectedIndex: _currentTab,
        onSelected: (index) => setState(() => _currentTab = index),
        onScan: store.isLoading || store.error != null
            ? null
            : () => scanProduct(
                  context,
                  initialOperation: _currentTab == _moveTab
                      ? _operation
                      : StockOperation.receive,
                ),
      ),
    );
  }
}
