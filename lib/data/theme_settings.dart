import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Light, dark, or the same as on the device; the choice is remembered.
class ThemeSettings extends ValueNotifier<ThemeMode> {
  ThemeSettings() : super(ThemeMode.system);

  // web/index.html reads the same key to color the loading screen.
  static const _key = 'themeMode';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value = ThemeMode.values.asNameMap()[prefs.getString(_key)] ??
          ThemeMode.system;
    } catch (e) {
      debugPrint('Could not read the theme: $e');
    }
  }

  Future<void> choose(ThemeMode mode) async {
    value = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, mode.name);
    } catch (e) {
      debugPrint('Could not save the theme: $e');
    }
  }
}

/// Makes the [ThemeSettings] reachable from any screen.
class ThemeScope extends InheritedNotifier<ThemeSettings> {
  const ThemeScope({
    super.key,
    required ThemeSettings settings,
    required super.child,
  }) : super(notifier: settings);

  static ThemeSettings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'No ThemeScope above this widget');
    return scope!.notifier!;
  }
}
