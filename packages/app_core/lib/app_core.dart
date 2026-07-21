/// Framework-agnostic building blocks shared by every layer of the app.
///
/// Pure Dart on purpose: the domain packages (which run under `dart test`) can
/// depend on it just as freely as the Flutter app does.
library;

export 'src/extensions/extensions.dart';
