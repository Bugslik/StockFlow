import 'package:flutter/material.dart';

import '../data/theme_settings.dart';

/// Button that opens the choice of the app theme.
class ThemeMenu extends StatelessWidget {
  const ThemeMenu({super.key});

  static const _options = [
    (ThemeMode.system, 'Как в системе', Icons.brightness_auto_outlined),
    (ThemeMode.light, 'Светлая', Icons.light_mode_outlined),
    (ThemeMode.dark, 'Тёмная', Icons.dark_mode_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final settings = ThemeScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopupMenuButton<ThemeMode>(
      tooltip: 'Тема',
      icon: Icon(
        isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
      ),
      initialValue: settings.value,
      onSelected: settings.choose,
      itemBuilder: (_) => [
        for (final (mode, label, icon) in _options)
          PopupMenuItem(
            value: mode,
            child: Row(
              children: [
                Icon(icon),
                const SizedBox(width: 12),
                Flexible(child: Text(label)),
              ],
            ),
          ),
      ],
    );
  }
}
