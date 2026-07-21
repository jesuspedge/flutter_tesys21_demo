import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tesys21_demo/app/cubit/app_settings_cubit.dart';
import 'package:flutter_tesys21_demo/l10n/l10n.dart';

/// Test helpers for pumping widgets inside a localized [MaterialApp].
extension PumpApp on WidgetTester {
  /// Pumps [widget] wrapped in a [MaterialApp] configured with the app's
  /// localization delegates and supported locales, with an [AppSettingsCubit]
  /// provided above it.
  ///
  /// Pass [appSettingsCubit] to assert on the settings a widget emits, [theme]
  /// to pump under a specific brightness, and [locale] to pin the language.
  Future<void> pumpApp(
    Widget widget, {
    AppSettingsCubit? appSettingsCubit,
    ThemeData? theme,
    Locale? locale,
  }) {
    final app = MaterialApp(
      theme: theme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: widget,
    );

    return pumpWidget(
      appSettingsCubit == null
          ? BlocProvider<AppSettingsCubit>(
              create: (_) => AppSettingsCubit(),
              child: app,
            )
          // .value so the test keeps ownership of the cubit it passed in.
          : BlocProvider<AppSettingsCubit>.value(
              value: appSettingsCubit,
              child: app,
            ),
    );
  }
}
