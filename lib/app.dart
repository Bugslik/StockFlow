import 'package:flutter/material.dart';

import 'data/stock_scope.dart';
import 'data/stock_storage.dart';
import 'data/stock_store.dart';
import 'data/theme_settings.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

/// Root widget: themes, the shared stock store and the first screen.
class StockFlowApp extends StatefulWidget {
  /// Pass [store] in tests; the app itself loads the saved stock.
  const StockFlowApp({super.key, this.store, this.themeSettings});

  final StockStore? store;

  /// Loaded in main() before the first frame, so the theme does not blink.
  final ThemeSettings? themeSettings;

  @override
  State<StockFlowApp> createState() => _StockFlowAppState();
}

class _StockFlowAppState extends State<StockFlowApp> {
  late final StockStore _store;
  late final ThemeSettings _themeSettings;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? (StockStore(storage: StockStorage())..load());
    _themeSettings = widget.themeSettings ?? ThemeSettings();
  }

  @override
  void dispose() {
    // Only dispose what this widget created itself.
    if (widget.store == null) _store.dispose();
    if (widget.themeSettings == null) _themeSettings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StockScope(
      store: _store,
      child: ThemeScope(
        settings: _themeSettings,
        child: ValueListenableBuilder(
          valueListenable: _themeSettings,
          builder: (_, themeMode, _) => MaterialApp(
            title: 'StockFlow',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: themeMode,
            home: const HomeScreen(),
          ),
        ),
      ),
    );
  }
}
