import 'package:flutter/material.dart';

import '../theme.dart';

/// Floating bar with the tabs and, next to it, the scan button, which is
/// within reach of the thumb on every tab.
class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.onScan,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Null while there is nothing to scan for (the stock is not loaded).
  final VoidCallback? onScan;

  /// Icon, icon of the open tab, name, share of the width.
  static const _tabs = [
    (Icons.inventory_2_outlined, Icons.inventory_2, 'Товары', 10),
    (Icons.history, Icons.history, 'Операции', 10),
    (Icons.swap_vert, Icons.swap_vert, 'Приход/Расход', 13),
    (Icons.insights_outlined, Icons.insights, 'Обзор', 10),
  ];

  static const _height = 66.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SizedBox(
            height: _height,
            child: Row(
              children: [
                Expanded(
                  child: Material(
                    color: colors.panel,
                    elevation: 6,
                    shadowColor: Colors.black54,
                    borderRadius: BorderRadius.circular(_height / 2),
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          for (final (i, tab) in _tabs.indexed)
                            Expanded(
                              flex: tab.$4,
                              child: NavTab(
                                icon: i == selectedIndex ? tab.$2 : tab.$1,
                                label: tab.$3,
                                isSelected: i == selectedIndex,
                                onTap: () => onSelected(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _ScanButton(size: _height, onPressed: onScan),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NavTab extends StatelessWidget {
  const NavTab({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              width: isSelected ? 52 : 32,
              height: 30,
              decoration: BoxDecoration(
                color: colors.panelAccent.withValues(alpha: isSelected ? 1 : 0),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isSelected ? colors.onPanelAccent : colors.onPanelMuted,
              ),
            ),
            const SizedBox(height: 3),
            // The longest name shrinks on a narrow phone or with a large font.
            SizedBox(
              height: 16,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: condensedFont,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? colors.onPanel : colors.onPanelMuted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.size, required this.onPressed});

  final double size;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Tooltip(
      message: 'Сканировать штрихкод',
      child: Material(
        color: colors.panelAccent,
        elevation: 6,
        shadowColor: Colors.black54,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: Icon(
              Icons.qr_code_scanner,
              size: 28,
              color: colors.onPanelAccent
                  .withValues(alpha: onPressed == null ? 0.4 : 1),
            ),
          ),
        ),
      ),
    );
  }
}
