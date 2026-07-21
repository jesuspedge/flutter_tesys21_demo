import 'package:app_ui/src/colors/app_colors.dart';
import 'package:app_ui/src/spacing/app_radius.dart';
import 'package:app_ui/src/typography/app_text_theme.dart';
import 'package:flutter/material.dart';

/// {@template app_theme}
/// Centralized [ThemeData] for the app.
///
/// Both themes derive their palette from the single brand [AppColors.primary]
/// seed, then force `primary` back to the exact brand color so every widget can
/// rely on `Theme.of(context).colorScheme` without hardcoding colors.
/// {@endtemplate}
abstract final class AppTheme {
  /// The light theme.
  static ThemeData get light => _themeFor(Brightness.light);

  /// The dark theme.
  static ThemeData get dark => _themeFor(Brightness.dark);

  static ThemeData _themeFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      onPrimary: AppColors.white,
      surface: isDark ? AppColors.darkSurface : AppColors.white,
      surfaceContainerHighest: isDark ? AppColors.darkCard : AppColors.white,
      brightness: brightness,
    ).copyWith(primary: AppColors.primary);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: AppTextTheme.textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerHighest,
        // Children are clipped to the card's own shape, so a card's inner
        // surfaces can never disagree with its corners.
        clipBehavior: Clip.antiAlias,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colorScheme.surface,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        prefixIconColor: colorScheme.primary,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    );
  }
}
