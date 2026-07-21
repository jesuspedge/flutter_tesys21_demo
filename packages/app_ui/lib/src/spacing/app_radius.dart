/// {@template app_radius}
/// The corner-radius scale for cards, chips, fields, and other rounded shapes.
///
/// Use these tokens instead of hardcoded `BorderRadius.circular(...)` values.
/// [pill] is intentionally large so a rounded rectangle reads as a full pill.
/// {@endtemplate}
abstract final class AppRadius {
  /// 4pt — subtle rounding (e.g. stat bars).
  static const double xs = 4;

  /// 8pt.
  static const double sm = 8;

  /// 12pt — cards and input fields.
  static const double md = 12;

  /// 16pt — large surfaces (list container, detail header).
  static const double lg = 16;

  /// A very large radius so rounded rectangles render as full pills.
  static const double pill = 999;
}
