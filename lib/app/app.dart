import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tesys21_demo/app/cubit/app_settings_cubit.dart';
import 'package:flutter_tesys21_demo/l10n/l10n.dart';
import 'package:flutter_tesys21_demo/router/app_router.dart';
import 'package:pokemon_api_client/pokemon_api_client.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// {@template app}
/// The root application widget.
///
/// Owns the [PokemonRepository] and the [AppSettingsCubit] (both provided to
/// the widget tree) and configures theming, localization, and routing.
/// {@endtemplate}
class App extends StatelessWidget {
  /// {@macro app}
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => PokemonRepository(apiClient: PokemonApiClient()),
      child: BlocProvider(
        create: (_) => AppSettingsCubit(),
        child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
          builder: (context, settings) => MaterialApp.router(
            onGenerateTitle: (context) => context.l10n.appTitle,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            // A null override means "follow the device".
            themeMode: settings.themeMode ?? ThemeMode.system,
            locale: settings.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: appRouter,
          ),
        ),
      ),
    );
  }
}
