part of 'app_settings_cubit.dart';

/// {@template app_settings_state}
/// State for [AppSettingsCubit].
///
/// A `null` field means the user has not overridden that setting yet, so the
/// device value applies.
/// {@endtemplate}
class AppSettingsState extends Equatable {
  /// {@macro app_settings_state}
  const AppSettingsState({this.themeMode, this.locale});

  /// The user's theme override, or `null` to follow the device brightness.
  final ThemeMode? themeMode;

  /// The user's language override, or `null` to follow the device language.
  final Locale? locale;

  @override
  List<Object?> get props => [themeMode, locale];
}
