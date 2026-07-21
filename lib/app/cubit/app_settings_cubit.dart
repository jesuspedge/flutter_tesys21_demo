import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

part 'app_settings_state.dart';

/// {@template app_settings_cubit}
/// Holds the user's in-app appearance and language overrides.
///
/// Both are `null` until the user picks one, which means "follow the device".
/// The cubit only ever *sets* an explicit value — the flip is computed by the
/// caller from the currently effective (device- or override-derived) value, so
/// the cubit never needs a [BuildContext].
///
/// State is intentionally in-memory only: it resets on restart, at which point
/// the device settings take over again.
/// {@endtemplate}
class AppSettingsCubit extends Cubit<AppSettingsState> {
  /// {@macro app_settings_cubit}
  AppSettingsCubit() : super(const AppSettingsState());

  /// Overrides the theme mode.
  void setThemeMode(ThemeMode themeMode) {
    emit(AppSettingsState(themeMode: themeMode, locale: state.locale));
  }

  /// Overrides the locale.
  void setLocale(Locale locale) {
    emit(AppSettingsState(themeMode: state.themeMode, locale: locale));
  }
}
