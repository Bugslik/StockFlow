import 'package:flutter/material.dart';

import 'operations_screen.dart';
import 'overview_screen.dart';
import 'products_screen.dart';
import 'stock_move_screen.dart';

/// Main screen: a bottom bar with four tabs.
///
/// Tabs live in an [IndexedStack], so each keeps its state
/// (scroll position, typed search) when the user switches away and back.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;

  static const _tabs = <Widget>[
    ProductsScreen(),
    OperationsScreen(),
    StockMoveScreen(),
    OverviewScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentTab, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (index) => setState(() => _currentTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Товары',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Операции',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_vert),
            label: 'Приход/Расход',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Обзор',
          ),
        ],
      ),
    );
  }
}
