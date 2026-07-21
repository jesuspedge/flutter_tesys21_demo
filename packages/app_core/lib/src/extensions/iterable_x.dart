import 'package:collection/collection.dart';

/// Lookup helpers for iterables.
extension IterableX<T> on Iterable<T> {
  Iterable<T> get _value => this;

  /// The first element satisfying [test], or `null` if there are none.
  ///
  /// Example: `[1, 2, 3].firstElementWhereOrNull((e) => e.isEven)` => `2`
  T? firstElementWhereOrNull(bool Function(T element) test) =>
      _value.firstWhereOrNull(test);
}
