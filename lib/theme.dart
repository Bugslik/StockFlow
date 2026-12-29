import 'package:flutter/material.dart';

import 'widgets/field_border.dart';

/// Brand color, the same as on the app icon.
const brandColor = Color(0xFF1E6B5C);

/// Narrow font for SKUs and tab names: like labels on warehouse shelves.
const condensedFont = 'RobotoCondensed';

/// The look of the whole app, light or dark: a tinted background with lists
/// and groups on brighter sheets, and one deep green for the bottom bar and
/// the warehouse panel.
ThemeData buildTheme(Brightness brightness) {
  final isLight = brightness == Brightness.light;
  final colors = isLight ? _lightColors : _darkColors;
  final buttonShape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  const buttonText = TextStyle(
    fontFamily: _font,
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );

  FieldBorder fieldBorder([Color? color]) => FieldBorder(
        color == null ? BorderSide.none : BorderSide(color: color, width: 2),
      );

  return ThemeData(
    colorScheme: colors,
    fontFamily: _font,
    scaffoldBackgroundColor: colors.canvas,
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.3,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.4,
      ),
      bodyLarge: TextStyle(letterSpacing: 0),
      bodyMedium: TextStyle(letterSpacing: 0),
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.canvas,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: 64,
      titleTextStyle: TextStyle(
        fontFamily: _font,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: colors.onSurface,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: buttonShape, textStyle: buttonText),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style:
          OutlinedButton.styleFrom(shape: buttonShape, textStyle: buttonText),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: buttonShape, textStyle: buttonText),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: buttonShape,
        side: BorderSide.none,
        textStyle: buttonText,
        minimumSize: const Size.fromHeight(48),
        backgroundColor: colors.surfaceContainerHigh,
        foregroundColor: colors.onSurfaceVariant,
        selectedBackgroundColor: colors.primary,
        selectedForegroundColor: colors.onPrimary,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surface,
      selectedColor: colors.primary,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainer,
      border: fieldBorder(),
      enabledBorder: fieldBorder(),
      focusedBorder: fieldBorder(colors.primary),
      errorBorder: fieldBorder(colors.error),
      focusedErrorBorder: fieldBorder(colors.error),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: isLight ? colors.surface : colors.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: buttonShape,
    ),
    snackBarTheme: SnackBarThemeData(
      shape: buttonShape,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

const _font = 'Rubik';

/// Material fills in the colors that are not listed here.
final _lightColors = ColorScheme.fromSeed(seedColor: brandColor).copyWith(
  primary: brandColor,
  onPrimary: Colors.white,
  primaryContainer: const Color(0xFFCDEBE1),
  onPrimaryContainer: const Color(0xFF0B3B30),
  secondaryContainer: const Color(0xFFD5E7E0),
  onSecondaryContainer: const Color(0xFF12352D),
  surface: Colors.white,
  surfaceContainer: const Color(0xFFF0F4F2),
  surfaceContainerHigh: const Color(0xFFE6ECE9),
  onSurface: const Color(0xFF14231E),
  onSurfaceVariant: const Color(0xFF54645E),
  outlineVariant: const Color(0xFFDDE5E1),
  error: const Color(0xFFC4322B),
  onError: Colors.white,
  errorContainer: const Color(0xFFFBE3E0),
);

final _darkColors = ColorScheme.fromSeed(
  seedColor: brandColor,
  brightness: Brightness.dark,
).copyWith(
  primary: _mint,
  onPrimary: const Color(0xFF06281F),
  primaryContainer: const Color(0xFF1F4A3E),
  onPrimaryContainer: const Color(0xFFC5F3E4),
  secondaryContainer: const Color(0xFF263D36),
  onSecondaryContainer: const Color(0xFFCFE8DF),
  surface: const Color(0xFF17211E),
  surfaceContainer: const Color(0xFF212D29),
  surfaceContainerHigh: const Color(0xFF2A3733),
  onSurface: const Color(0xFFE6EEEA),
  onSurfaceVariant: const Color(0xFF9FB0A9),
  outlineVariant: const Color(0xFF2C3A35),
  error: const Color(0xFFFF8F84),
  onError: const Color(0xFF3B0704),
  errorContainer: const Color(0xFF5A1712),
);

const _mint = Color(0xFF8FE3CB);

/// Colors with a meaning of their own, which Material does not have.
extension StockColors on ColorScheme {
  bool get _isLight => brightness == Brightness.light;

  /// Behind the white sheets.
  Color get canvas =>
      _isLight ? const Color(0xFFE7EDEA) : const Color(0xFF0E1513);

  /// The bottom bar and the warehouse panel: dark in both themes, so what is
  /// on them has the same colors everywhere.
  Color get panel =>
      _isLight ? const Color(0xFF12352D) : const Color(0xFF20302B);

  Color get onPanel => Colors.white;
  Color get onPanelMuted => const Color(0xFFA9C2BA);
  Color get panelAccent => _mint;
  Color get onPanelAccent => const Color(0xFF06281F);
  Color get panelLow => const Color(0xFFFFC163);
  Color get panelEmpty => const Color(0xFFFF9A8F);

  /// Units coming in and going out, in the charts and in the history.
  /// Green and blue: also told apart by color-blind people, and red stays
  /// for "out of stock" only.
  Color get received =>
      _isLight ? const Color(0xFF00855F) : const Color(0xFF1FA682);

  Color get shipped =>
      _isLight ? const Color(0xFF3568D4) : const Color(0xFF5B93EE);

  /// For shapes; as a text color it would be too pale on white.
  Color get amber => const Color(0xFFE8A33D);

  /// Background of a row with zero stock.
  Color get emptyRow => errorContainer.withValues(alpha: _isLight ? 0.6 : 0.3);

  /// Amber for text: the product is running low.
  Color get warning =>
      _isLight ? const Color(0xFF8F5300) : const Color(0xFFFFB95C);
}
