/// Formatting helpers shared by every layer that renders text.
extension StringX on String {
  String get _value => this;

  /// Returns the string with its first character upper cased.
  ///
  /// Empty strings are returned untouched.
  ///
  /// Example: `charizard` => `Charizard`
  String get capitalized => _value.isEmpty
      ? _value
      : '${_value[0].toUpperCase()}${_value.substring(1)}';

  /// Returns the string as space-separated, capitalized words.
  ///
  /// Words may be separated by hyphens, underscores, or whitespace — all of
  /// them collapse into a single space.
  ///
  /// Example: `razor-wind` => `Razor Wind`
  String get titleCased => _value
      .split(RegExp(r'[-_\s]+'))
      .where((word) => word.isNotEmpty)
      .map((word) => word.capitalized)
      .join(' ');

  /// Returns only the digits of the string, without leading zeros.
  ///
  /// Yields an empty string when there are no digits, and `0` when every digit
  /// is a zero.
  ///
  /// Example: `#0025` => `25`
  String get digitsOnly {
    final digits = _value.replaceAll(RegExp('[^0-9]'), '');
    if (digits.isEmpty) return '';
    final trimmed = digits.replaceFirst(RegExp('^0+'), '');
    return trimmed.isEmpty ? '0' : trimmed;
  }
}
