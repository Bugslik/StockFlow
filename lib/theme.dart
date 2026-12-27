import 'package:flutter/material.dart';

/// Brand color: every other color of the theme is derived from it.
const brandColor = Color(0xFF1E6B5C);

/// Narrow font for titles and big numbers: like labels on warehouse shelves.
const condensedFont = 'RobotoCondensed';

/// The look of the whole app, light or dark.
ThemeData buildTheme(Brightness brightness) {
  final isLight = brightness == Brightness.light;
  final colors = ColorScheme.fromSeed(
    seedColor: brandColor,
    brightness: brightness,
    surface: isLight ? Colors.white : null,
  );

  return ThemeData(
    colorScheme: colors,
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: colors.surface,
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontFamily: condensedFont,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: TextStyle(
        fontFamily: condensedFont,
        fontSize: 26,
        fontWeight: FontWeight.w700,
      ),
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: condensedFont,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isLight ? colors.surface : colors.surfaceContainer,
      indicatorColor: colors.primaryContainer,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: isLight ? colors.surface : colors.surfaceContainer,
      surfaceTintColor: Colors.transparent,
    ),
  );
}

/// Colors with a meaning of their own, which Material does not have.
extension StockColors on ColorScheme {
  /// Units coming in and going out, in the charts and in the history.
  /// Green and blue: also told apart by color-blind people, and red stays
  /// for "out of stock" only.
  Color get received => brightness == Brightness.light
      ? const Color(0xFF00855F)
      : const Color(0xFF1FA682);

  Color get shipped => brightness == Brightness.light
      ? const Color(0xFF3568D4)
      : const Color(0xFF5B93EE);

  /// For shapes; as a text color it would be too pale on white.
  Color get amber => const Color(0xFFE8A33D);

  /// Background of a row with zero stock.
  Color get emptyRow => errorContainer.withValues(
        alpha: brightness == Brightness.light ? 0.45 : 0.25,
      );

  /// Amber: the product is running low.
  Color get warning => brightness == Brightness.light
      ? const Color(0xFF8F5300)
      : const Color(0xFFFFB95C);

  Color get warningContainer => brightness == Brightness.light
      ? const Color(0xFFFFE3BF)
      : const Color(0xFF4A2F06);
}
