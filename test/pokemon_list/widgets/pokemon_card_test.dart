import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tesys21_demo/pokemon_list/widgets/pokemon_card.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('PokemonCard', () {
    const pokemon = PokemonSummary(
      number: 6,
      name: 'charizard',
      imageUrl: 'https://img/6.png',
    );

    testWidgets('renders formatted number and capitalized name',
        (tester) async {
      await tester.pumpApp(const PokemonCard(pokemon: pokemon));

      expect(find.text('#006'), findsOneWidget);
      expect(find.text('Charizard'), findsOneWidget);
    });
  });
}
