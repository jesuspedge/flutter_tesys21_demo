import 'package:pokemon_repository/pokemon_repository.dart';
import 'package:test/test.dart';

void main() {
  group('PokemonSummary', () {
    const summary =
        PokemonSummary(number: 6, name: 'charizard', imageUrl: 'x');

    test('formattedNumber zero-pads to three digits', () {
      expect(summary.formattedNumber, '#006');
      expect(
        const PokemonSummary(number: 150, name: 'mewtwo', imageUrl: 'x')
            .formattedNumber,
        '#150',
      );
    });

    test('copyWith replaces only given fields', () {
      expect(summary.copyWith(name: 'char').name, 'char');
      expect(summary.copyWith(), equals(summary));
    });

    test('props reflect equality', () {
      expect(
        summary,
        equals(
          const PokemonSummary(number: 6, name: 'charizard', imageUrl: 'x'),
        ),
      );
      expect(summary, isNot(equals(summary.copyWith(number: 1))));
    });
  });

  group('PokemonStat', () {
    const stat = PokemonStat(name: 'hp', baseValue: 78);

    test('copyWith and props', () {
      expect(stat.copyWith(baseValue: 1).baseValue, 1);
      expect(stat.copyWith(), equals(stat));
      expect(stat, isNot(equals(const PokemonStat(name: 'hp', baseValue: 1))));
    });
  });

  group('Pokemon', () {
    const pokemon = Pokemon(
      number: 6,
      name: 'charizard',
      imageUrl: 'x',
      types: [PokemonType.fire, PokemonType.flying],
      heightInMeters: 1.7,
      weightInKilograms: 90.5,
      moves: ['flamethrower'],
      stats: [PokemonStat(name: 'hp', baseValue: 78)],
      descriptions: {'en': 'hot', 'es': 'caliente'},
    );

    test('formattedNumber and copyWith', () {
      expect(pokemon.formattedNumber, '#006');
      expect(pokemon.copyWith(name: 'mega').name, 'mega');
      expect(pokemon.copyWith(), equals(pokemon));
    });

    test('props reflect equality', () {
      expect(
        pokemon,
        isNot(equals(pokemon.copyWith(descriptions: const {'en': 'cold'}))),
      );
    });

    group('descriptionFor', () {
      test('returns the entry for the given language', () {
        expect(pokemon.descriptionFor('es'), 'caliente');
      });

      test('falls back to English for an unlisted language', () {
        expect(pokemon.descriptionFor('fr'), 'hot');
      });

      test('returns empty when there is no English either', () {
        final bare = pokemon.copyWith(descriptions: const {});

        expect(bare.descriptionFor('en'), isEmpty);
      });
    });
  });

  group('PokemonType', () {
    test('fromName resolves API type names', () {
      expect(PokemonType.fromName('fire'), PokemonType.fire);
      expect(PokemonType.fromName('special'), PokemonType.unknown);
    });

    test('fromName is case-insensitive', () {
      expect(PokemonType.fromName('Water'), PokemonType.water);
    });

    test('every type carries an opaque color token', () {
      for (final type in PokemonType.values) {
        expect(
          type.hexColor & 0xFF000000,
          0xFF000000,
          reason: '${type.name} must be fully opaque',
        );
      }
    });
  });

  group('PokemonPage', () {
    test('props reflect equality', () {
      const page = PokemonPage(
        items: [],
        page: 0,
        pageSize: 20,
        totalCount: 0,
        hasMore: false,
      );
      expect(
        page,
        equals(
          const PokemonPage(
            items: [],
            page: 0,
            pageSize: 20,
            totalCount: 0,
            hasMore: false,
          ),
        ),
      );
    });
  });
}
