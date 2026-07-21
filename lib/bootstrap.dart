import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tesys21_demo/app/observer/observer.dart';

/// Starts the app returned by [builder] with the app-wide, cross-cutting
/// concerns already in place: error reporting, the [Bloc.observer], and any
/// pre-`runApp` async work.
///
/// This is deliberately separate from `App`, which is the *dependency*
/// composition root (repository, cubits). Everything here is process-level and
/// has to happen before the first frame; [builder] is async so future setup
/// (persisted settings, remote config) has somewhere to go.
Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
  FlutterError.onError = (details) {
    log(
      details.exceptionAsString(),
      name: 'Flutter',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  Bloc.observer = const AppBlocObserver();

  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      runApp(await builder());
    },
    (error, stackTrace) {
      log(
        error.toString(),
        name: 'Zone',
        error: error,
        stackTrace: stackTrace,
      );
    },
  );
}
