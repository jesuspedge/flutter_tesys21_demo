import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/pokemon_detail.dart';
import 'package:flutter_tesys21_demo/theme/pokemon_type_x.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('PokemonStatBar', () {
    testWidgets('renders the label, value, and a progress bar', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: PokemonStatBar(label: 'HP', value: 45, color: Colors.green),
        ),
      );

      // The bar and value animate; settle to their final state before
      // asserting.
      await tester.pumpAndSettle();

      expect(find.text('HP'), findsOneWidget);
      expect(find.text('45'), findsOneWidget);

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.value, closeTo(45 / 255, 0.0001));
    });
  });

  group('PokemonTypeChip', () {
    testWidgets('renders the capitalized type name', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: Center(child: PokemonTypeChip(type: PokemonType.fire)),
        ),
      );

      expect(find.text('Fire'), findsOneWidget);
    });

    testWidgets('fills the chip with the type brand color', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: Center(child: PokemonTypeChip(type: PokemonType.fire)),
        ),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(PokemonTypeChip),
          matching: find.byType(Container),
        ),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, PokemonType.fire.color);
    });
  });
}
