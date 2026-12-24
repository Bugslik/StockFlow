import 'package:flutter/material.dart';

import 'data/stock_scope.dart';
import 'data/stock_storage.dart';
import 'data/stock_store.dart';
import 'screens/home_screen.dart';

/// Root widget: app-wide theme, the shared stock store and the first screen.
class StockFlowApp extends StatefulWidget {
  /// Pass [store] in tests; the app itself loads the saved stock.
  const StockFlowApp({super.key, this.store});

  final StockStore? store;

  /// Brand color: every other color of the theme is derived from it.
  static const Color brandColor = Color(0xFF1E6B5C);

  @override
  State<StockFlowApp> createState() => _StockFlowAppState();
}

class _StockFlowAppState extends State<StockFlowApp> {
  late final StockStore _store;

  @override
  void initState() {
    super.initState();
    if (widget.store != null) {
      _store = widget.store!;
    } else {
      _store = StockStore(storage: StockStorage())..load();
    }
  }

  @override
  void dispose() {
    // Only dispose the store this widget created itself.
    if (widget.store == null) _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(
      seedColor: StockFlowApp.brandColor,
      surface: Colors.white,
    );

    return StockScope(
      store: _store,
      child: MaterialApp(
        title: 'StockFlow',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: colors,
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            centerTitle: false,
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: colors.primaryContainer,
            surfaceTintColor: Colors.transparent,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
