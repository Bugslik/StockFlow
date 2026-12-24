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

/// Amber for "running low": Material has no such color of its own.
extension WarningColors on ColorScheme {
  Color get warning => brightness == Brightness.light
      ? const Color(0xFF8F5300)
      : const Color(0xFFFFB95C);

  Color get warningContainer => brightness == Brightness.light
      ? const Color(0xFFFFE3BF)
      : const Color(0xFF4A2F06);
}
