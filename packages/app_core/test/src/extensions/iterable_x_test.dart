import 'package:app_core/app_core.dart';
import 'package:test/test.dart';

void main() {
  group('IterableX', () {
    test('firstElementWhereOrNull returns the first match', () {
      expect([1, 2, 3, 4].firstElementWhereOrNull((e) => e.isEven), 2);
    });

    test('firstElementWhereOrNull returns null when nothing matches', () {
      expect([1, 3].firstElementWhereOrNull((e) => e.isEven), isNull);
      expect(<int>[].firstElementWhereOrNull((e) => e.isEven), isNull);
    });
  });
}
