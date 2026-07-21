import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tesys21_demo/app/cubit/app_settings_cubit.dart';

void main() {
  group('AppSettingsCubit', () {
    test('starts with no overrides so the device settings apply', () {
      final cubit = AppSettingsCubit();

      expect(cubit.state.themeMode, isNull);
      expect(cubit.state.locale, isNull);
    });

    blocTest<AppSettingsCubit, AppSettingsState>(
      'setThemeMode overrides the theme and leaves the locale alone',
      build: AppSettingsCubit.new,
      act: (cubit) => cubit
        ..setLocale(const Locale('es'))
        ..setThemeMode(ThemeMode.dark)
        ..setThemeMode(ThemeMode.light),
      expect: () => const [
        AppSettingsState(locale: Locale('es')),
        AppSettingsState(themeMode: ThemeMode.dark, locale: Locale('es')),
        AppSettingsState(themeMode: ThemeMode.light, locale: Locale('es')),
      ],
    );

    blocTest<AppSettingsCubit, AppSettingsState>(
      'setLocale overrides the locale and leaves the theme alone',
      build: AppSettingsCubit.new,
      act: (cubit) => cubit
        ..setThemeMode(ThemeMode.dark)
        ..setLocale(const Locale('es'))
        ..setLocale(const Locale('en')),
      expect: () => const [
        AppSettingsState(themeMode: ThemeMode.dark),
        AppSettingsState(themeMode: ThemeMode.dark, locale: Locale('es')),
        AppSettingsState(themeMode: ThemeMode.dark, locale: Locale('en')),
      ],
    );
  });
}
