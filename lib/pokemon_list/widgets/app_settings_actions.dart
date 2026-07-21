import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tesys21_demo/app/cubit/app_settings_cubit.dart';
import 'package:flutter_tesys21_demo/l10n/l10n.dart';

/// {@template app_settings_actions}
/// The app bar's trailing controls: a light/dark toggle and an en/es toggle.
///
/// Both read the *effective* value from the ambient theme and localizations
/// rather than from [AppSettingsCubit], so they show the device's setting until
/// the user overrides it and stay correct afterwards.
/// {@endtemplate}
class AppSettingsActions extends StatelessWidget {
  /// {@macro app_settings_actions}
  const AppSettingsActions({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [_ThemeToggleButton(), _LocaleToggleButton()],
    );
  }
}

/// Flips the app between the light and dark themes.
class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton();

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return IconButton(
      tooltip: context.l10n.themeToggleTooltip,
      onPressed: () => context.read<AppSettingsCubit>().setThemeMode(
        isDark ? ThemeMode.light : ThemeMode.dark,
      ),
      icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    );
  }
}

/// Flips the app between English and Spanish, labelled with the language it
/// switches *to*.
class _LocaleToggleButton extends StatelessWidget {
  const _LocaleToggleButton();

  @override
  Widget build(BuildContext context) {
    // The resolved supported locale, so an unsupported device language (which
    // falls back to English) still offers Spanish.
    final isEnglish = context.languageCode == 'en';
    final target = isEnglish ? 'es' : 'en';

    return IconButton(
      tooltip: context.l10n.languageToggleTooltip,
      onPressed: () =>
          context.read<AppSettingsCubit>().setLocale(Locale(target)),
      icon: Text(
        target.toUpperCase(),
        style: context.textTheme.labelLarge?.copyWith(
          color: context.theme.appBarTheme.foregroundColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
