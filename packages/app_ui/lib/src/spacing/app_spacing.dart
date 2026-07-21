/// {@template app_spacing}
/// The spacing scale used for padding, gaps, and insets across the app.
///
/// Values follow a 4pt base so layouts stay on a consistent rhythm. Use these
/// tokens instead of hardcoded numbers in `EdgeInsets`, `SizedBox`, etc.
/// {@endtemplate}
abstract final class AppSpacing {
  /// 4pt — the base unit.
  static const double xxs = 4;

  /// 8pt.
  static const double xs = 8;

  /// 12pt.
  static const double sm = 12;

  /// 16pt.
  static const double md = 16;

  /// 24pt.
  static const double lg = 24;

  /// 32pt.
  static const double xl = 32;
}
