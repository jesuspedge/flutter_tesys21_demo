import 'package:app_core/app_core.dart';
import 'package:test/test.dart';

void main() {
  group('IntX', () {
    group('padZeros', () {
      test('pads to three digits by default', () {
        expect(6.padZeros(), '006');
        expect(25.padZeros(), '025');
        expect(150.padZeros(), '150');
      });

      test('leaves values wider than the width unpadded', () {
        expect(1025.padZeros(), '1025');
      });

      test('honors a custom width', () {
        expect(6.padZeros(1), '6');
        expect(6.padZeros(5), '00006');
      });
    });
  });
}
