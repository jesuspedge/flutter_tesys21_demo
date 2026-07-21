import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tesys21_demo/app/cubit/app_settings_cubit.dart';
import 'package:flutter_tesys21_demo/pokemon_list/pokemon_list.dart';

import '../../helpers/pump_app.dart';

void main() {
  late AppSettingsCubit cubit;

  setUp(() {
    cubit = AppSettingsCubit();
  });

  tearDown(() => cubit.close());

  // The widget is designed for an AppBar's actions slot, which is also what
  // gives its IconButtons a Material ancestor.
  Widget subject() => Scaffold(
        appBar: AppBar(actions: const [AppSettingsActions()]),
      );

  group('AppSettingsActions', () {
    group('under a light theme in English', () {
      testWidgets('offers dark mode and Spanish', (tester) async {
        await tester.pumpApp(
          subject(),
          appSettingsCubit: cubit,
          theme: AppTheme.light,
          locale: const Locale('en'),
        );

        expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
        expect(find.text('ES'), findsOneWidget);
      });

      testWidgets('switches to dark and to Spanish when tapped',
          (tester) async {
        await tester.pumpApp(
          subject(),
          appSettingsCubit: cubit,
          theme: AppTheme.light,
          locale: const Locale('en'),
        );

        await tester.tap(find.byIcon(Icons.dark_mode_outlined));
        expect(cubit.state.themeMode, ThemeMode.dark);

        await tester.tap(find.text('ES'));
        expect(cubit.state.locale, const Locale('es'));
      });
    });

    group('under a dark theme in Spanish', () {
      testWidgets('offers light mode and English', (tester) async {
        await tester.pumpApp(
          subject(),
          appSettingsCubit: cubit,
          theme: AppTheme.dark,
          locale: const Locale('es'),
        );

        expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
        expect(find.text('EN'), findsOneWidget);
      });

      testWidgets('switches back to light and to English when tapped',
          (tester) async {
        await tester.pumpApp(
          subject(),
          appSettingsCubit: cubit,
          theme: AppTheme.dark,
          locale: const Locale('es'),
        );

        await tester.tap(find.byIcon(Icons.light_mode_outlined));
        expect(cubit.state.themeMode, ThemeMode.light);

        await tester.tap(find.text('EN'));
        expect(cubit.state.locale, const Locale('en'));
      });
    });
  });
}
