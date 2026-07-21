import 'package:flutter/material.dart';

/// Shorthand accessors for the ambient screen metrics, so widgets read
/// `context.height` instead of unwrapping `MediaQuery.of(context)` by hand.
///
/// Everything here goes through `MediaQuery.sizeOf`, so a widget only rebuilds
/// when the size actually changes.
extension MediaQueryX on BuildContext {
  /// The size of the media (the screen, in logical pixels).
  ///
  /// Named `screenSize` rather than `size` because [BuildContext.size] already
  /// exists — an extension member can never shadow an interface member.
  Size get screenSize => MediaQuery.sizeOf(this);

  /// The screen height in logical pixels.
  double get height => screenSize.height;

  /// The screen width in logical pixels.
  double get width => screenSize.width;
}
