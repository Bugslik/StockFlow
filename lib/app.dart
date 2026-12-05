import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

/// Root widget: app-wide theme and the first screen.
class StockFlowApp extends StatelessWidget {
  const StockFlowApp({super.key});

  /// Brand color: every other color of the theme is derived from it.
  static const Color brandColor = Color(0xFF1E6B5C);

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(
      seedColor: brandColor,
      surface: Colors.white,
    );

    return MaterialApp(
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
    );
  }
}
