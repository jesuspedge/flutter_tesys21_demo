import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

/// {@template app_bloc_observer}
/// A single listening post for every bloc and cubit in the app.
///
/// Errors are always logged — this is where the `addError` calls in
/// [Bloc]s and [Cubit]s land, and the natural seam for a crash reporter
/// (Sentry, Crashlytics) later on.
///
/// The state-machine chatter (create, change, transition, close) is gated
/// behind [kDebugMode] so release builds stay quiet.
/// {@endtemplate}
class AppBlocObserver extends BlocObserver {
  /// {@macro app_bloc_observer}
  const AppBlocObserver();

  static const _name = 'Bloc';

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    if (kDebugMode) log('onCreate — ${bloc.runtimeType}', name: _name);
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    // Blocs report through onTransition, which carries the event that caused
    // the change; logging both would print every bloc state twice.
    if (kDebugMode && bloc is! Bloc) {
      log('onChange — ${bloc.runtimeType} $change', name: _name);
    }
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    if (kDebugMode) {
      log('onTransition — ${bloc.runtimeType} $transition', name: _name);
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    log(
      'onError — ${bloc.runtimeType}',
      name: _name,
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    if (kDebugMode) log('onClose — ${bloc.runtimeType}', name: _name);
  }
}
