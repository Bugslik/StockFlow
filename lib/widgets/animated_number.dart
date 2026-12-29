import 'package:flutter/material.dart';

/// A number with a smaller unit after it. When [value] changes, it counts up or
/// down to the new one, so the eye catches what the operation did.
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber(
    this.value, {
    super.key,
    required this.size,
    this.color,
    this.unit = '',
  });

  final int value;
  final double size;
  final Color? color;

  /// Smaller text after the number: " шт.".
  final String unit;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      // No begin: nothing moves until the value changes for the first time.
      tween: IntTween(end: value),
      duration: chartDuration(context),
      curve: Curves.easeOutCubic,
      builder: (_, shown, _) => Text.rich(
        TextSpan(
          text: groupDigits(shown),
          children: [
            if (unit.isNotEmpty)
              TextSpan(
                text: unit,
                style: TextStyle(
                  fontSize: size * 0.6,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w400,
                ),
              ),
          ],
        ),
        maxLines: 1,
        style: TextStyle(
          fontSize: size,
          height: 1.1,
          letterSpacing: size * -0.025,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}

/// How long numbers and bars take to reach a new value;
/// nothing moves if animations are turned off on the device.
Duration chartDuration(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 500);

/// 1250000 -> "1 250 000" (with spaces that do not break the line).
String groupDigits(int n) => '$n'.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => '\u00A0',
    );
