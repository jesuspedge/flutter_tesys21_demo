import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Legibility helpers for colors drawn on top of one another.
extension ColorX on Color {
  Color get _value => this;

  /// The WCAG contrast ratio between this color and [other], from `1.0` (no
  /// contrast) to `21.0` (black on white).
  double contrastRatio(Color other) {
    final la = _value.computeLuminance();
    final lb = other.computeLuminance();
    final hi = math.max(la, lb);
    final lo = math.min(la, lb);
    return (hi + 0.05) / (lo + 0.05);
  }

  /// Black or white, whichever reads better for text and icons drawn on top of
  /// this color.
  Color get onColor =>
      ThemeData.estimateBrightnessForColor(_value) == Brightness.dark
      ? Colors.white
      : Colors.black;

  /// This color adjusted so it stays legible as text on [surface].
  ///
  /// Light colors barely contrast with a light surface, so the color is
  /// darkened (preserving its hue) until it clears [minContrast]. Colors that
  /// already contrast enough are returned as-is.
  Color readableOn(Color surface, {double minContrast = 3.0}) {
    var color = _value;
    var hsl = HSLColor.fromColor(color);
    while (color.contrastRatio(surface) < minContrast && hsl.lightness > 0.15) {
      hsl = hsl.withLightness((hsl.lightness - 0.05).clamp(0.0, 1.0));
      color = hsl.toColor();
    }
    return color;
  }
}
