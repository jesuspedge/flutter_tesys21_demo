import 'package:flutter/widgets.dart';
import 'package:flutter_tesys21_demo/l10n/gen/app_localizations.dart';

/// Re-exports the generated [AppLocalizations] so callers only import this
/// file.
export 'gen/app_localizations.dart';

/// Convenience accessor for [AppLocalizations] from a [BuildContext].
extension AppLocalizationsX on BuildContext {
  /// The localized strings for the current locale.
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// The resolved locale's language code (`es` for `es_MX`).
  ///
  /// The bare code, not `l10n.localeName`, which carries the region: callers
  /// keying off a language (Pokémon descriptions, the locale toggle) still want
  /// the Spanish entry on a regional locale like `es_MX`.
  String get languageCode => Localizations.localeOf(this).languageCode;
}
