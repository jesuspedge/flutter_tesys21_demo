import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ColorX', () {
    group('contrastRatio', () {
      test('is 21 for black on white', () {
        expect(Colors.black.contrastRatio(Colors.white), closeTo(21, 0.01));
      });

      test('is 1 for a color against itself', () {
        expect(Colors.red.contrastRatio(Colors.red), closeTo(1, 0.01));
      });

      test('is symmetric', () {
        expect(
          Colors.black.contrastRatio(Colors.white),
          closeTo(Colors.white.contrastRatio(Colors.black), 0.01),
        );
      });
    });

    group('onColor', () {
      test('is white on a dark background', () {
        expect(const Color(0xFF6F35FC).onColor, Colors.white);
      });

      test('is black on a light background', () {
        expect(const Color(0xFFF7D02C).onColor, Colors.black);
      });
    });

    group('readableOn', () {
      test('darkens a light color until it clears the minimum contrast', () {
        // Electric yellow is unreadable as text on a white surface.
        const electric = Color(0xFFF7D02C);
        expect(electric.contrastRatio(Colors.white), lessThan(3.0));

        final readable = electric.readableOn(Colors.white);
        expect(readable.contrastRatio(Colors.white), greaterThanOrEqualTo(3.0));
      });

      test('leaves a color that already contrasts untouched', () {
        const dragon = Color(0xFF6F35FC);
        expect(dragon.readableOn(Colors.white), dragon);
      });

      test('honors a custom minimum contrast', () {
        const electric = Color(0xFFF7D02C);
        final readable = electric.readableOn(Colors.white, minContrast: 7);
        expect(readable.contrastRatio(Colors.white), greaterThanOrEqualTo(7));
      });
    });
  });
}
