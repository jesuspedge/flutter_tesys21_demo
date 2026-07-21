import 'package:flutter/material.dart';

/// Shorthand accessors for the ambient [ThemeData], so widgets read
/// `context.textTheme` instead of unwrapping `Theme.of(context)` by hand.
extension ThemeX on BuildContext {
  /// The closest [ThemeData] up the tree.
  ThemeData get theme => Theme.of(this);

  /// The theme's [ColorScheme].
  ColorScheme get colorScheme => theme.colorScheme;

  /// The theme's [TextTheme].
  TextTheme get textTheme => theme.textTheme;
}
