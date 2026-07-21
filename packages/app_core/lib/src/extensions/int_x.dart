/// Formatting helpers for integers.
extension IntX on int {
  int get _value => this;

  /// Returns the value as a string left-padded with zeros to [width].
  ///
  /// Values already at least [width] digits long are returned unpadded.
  ///
  /// Example: `6.padZeros()` => `006`
  String padZeros([int width = 3]) => _value.toString().padLeft(width, '0');
}
