import 'package:app_core/app_core.dart';
import 'package:test/test.dart';

void main() {
  group('StringX', () {
    group('capitalized', () {
      test('upper cases the first character', () {
        expect('charizard'.capitalized, 'Charizard');
      });

      test('leaves an already capitalized string untouched', () {
        expect('Charizard'.capitalized, 'Charizard');
      });

      test('handles empty and single-character strings', () {
        expect(''.capitalized, '');
        expect('a'.capitalized, 'A');
      });
    });

    group('titleCased', () {
      test('splits hyphenated words', () {
        expect('razor-wind'.titleCased, 'Razor Wind');
      });

      test('splits underscores and whitespace', () {
        expect('special_defense'.titleCased, 'Special Defense');
        expect('double  kick'.titleCased, 'Double Kick');
      });

      test('drops empty segments from repeated separators', () {
        expect('--fire--punch--'.titleCased, 'Fire Punch');
      });

      test('handles empty strings', () {
        expect(''.titleCased, '');
      });
    });

    group('digitsOnly', () {
      test('keeps digits and strips leading zeros', () {
        expect('#0025'.digitsOnly, '25');
      });

      test('returns empty when there are no digits', () {
        expect('abc'.digitsOnly, '');
        expect(''.digitsOnly, '');
      });

      test('returns a single zero when every digit is zero', () {
        expect('000'.digitsOnly, '0');
      });
    });
  });
}
