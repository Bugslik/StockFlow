import 'package:flutter/material.dart';

/// Rounded outline around the whole text field. Unlike the usual outline, the
/// label is inside the field and does not cut a gap in the line.
class FieldBorder extends OutlineInputBorder {
  const FieldBorder(BorderSide side)
      : super(
          borderSide: side,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
        );

  @override
  bool get isOutline => false;

  @override
  FieldBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) =>
      FieldBorder(borderSide ?? this.borderSide);

  @override
  FieldBorder scale(double t) => FieldBorder(borderSide.scale(t));

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is FieldBorder
      ? FieldBorder(BorderSide.lerp(a.borderSide, borderSide, t))
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is FieldBorder
      ? FieldBorder(BorderSide.lerp(borderSide, b.borderSide, t))
      : super.lerpTo(b, t);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) =>
      super.paint(canvas, rect, textDirection: textDirection);
}
