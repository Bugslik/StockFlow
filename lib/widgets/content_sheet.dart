import 'package:flutter/material.dart';

/// A bright sheet on the tinted background. By default it reaches the bottom
/// of the screen, so only the upper corners are round.
class ContentSheet extends StatelessWidget {
  const ContentSheet({super.key, required this.child}) : _isGroup = false;

  /// One of several sheets on a screen that scrolls as a whole.
  const ContentSheet.group({super.key, required this.child}) : _isGroup = true;

  final Widget child;
  final bool _isGroup;

  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(28);

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: _isGroup
          ? const BorderRadius.all(radius)
          : const BorderRadius.vertical(top: radius),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
