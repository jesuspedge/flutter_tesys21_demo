import 'package:flutter/material.dart';

/// {@template app_colors}
/// The brand palette — the single source of truth for raw color literals in the
/// design system.
///
/// `AppTheme` derives its full [ColorScheme] from [primary], so re-skinning the
/// app for another brand starts by changing this one value.
/// {@endtemplate}
abstract final class AppColors {
  /// The brand's main color (`#dc0a2d`).
  ///
  /// The launcher icon and native splash mirror this value as a literal in
  /// `flutter_launcher_icons.yaml` and `flutter_native_splash.yaml` (Gradle and
  /// Xcode cannot read a Dart constant). Keep them in sync.
  static const Color primary = Color(0xFFDC0A2D);

  /// The brand's white color (`#ffffff`).
  ///
  /// Used as the light theme's surface and as `onPrimary` in both themes (white
  /// reads well on the brand red either way).
  static const Color white = Color(0xFFFFFFFF);

  /// The dark theme's surface color (`#1c1b1f`).
  ///
  /// The dark counterpart of [white]: sheetsand the scaffold sit on
  /// this instead of the brand-neutral tone Material would derive from the
  /// seed, so panels stay distinct from the red app bar.
  static const Color darkSurface = Color(0xFF1C1B1F);

  /// The dark theme's card color (`#28272e`).
  ///
  /// The dark counterpart of [white]: cards sit on this instead of the
  /// brand-neutral tone Material would derive from the seed, so panels
  /// stay distinct from the red app bar.
  static const Color darkCard = Color(0xFF28272E);
}
