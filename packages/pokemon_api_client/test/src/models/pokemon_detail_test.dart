import 'package:pokemon_api_client/pokemon_api_client.dart';
import 'package:test/test.dart';

void main() {
  group('PokemonDetail', () {
    // Deliberately a full-fidelity payload — including the branches the model
    // does not declare (`sprites`, stat `effort`, resource `url`) — so these
    // tests prove the unmodelled keys are ignored rather than fatal.
    Map<String, dynamic> buildJson() => {
          'id': 6,
          'name': 'charizard',
          'height': 17,
          'weight': 905,
          'types': [
            {
              'slot': 1,
              'type': {'name': 'fire', 'url': 'https://x/type/10/'},
            },
            {
              'slot': 2,
              'type': {'name': 'flying', 'url': 'https://x/type/3/'},
            },
          ],
          'stats': [
            {
              'base_stat': 78,
              'effort': 0,
              'stat': {'name': 'hp', 'url': 'https://x/stat/1/'},
            },
          ],
          'moves': [
            {
              'move': {'name': 'flamethrower', 'url': 'https://x/move/53/'},
            },
          ],
          'sprites': {
            'front_default': 'https://x/6.png',
            'other': {
              'official-artwork': {
                'front_default': 'https://x/art/6.png',
                'front_shiny': 'https://x/art/shiny/6.png',
              },
            },
          },
        };

    group('fromJson', () {
      test('parses all nested fields', () {
        final detail = PokemonDetail.fromJson(buildJson());

        expect(detail.id, 6);
        expect(detail.name, 'charizard');
        expect(detail.height, 17);
        expect(detail.weight, 905);
        expect(detail.types.map((t) => t.type.name), ['fire', 'flying']);
        expect(detail.stats.single.baseStat, 78);
        expect(detail.stats.single.stat.name, 'hp');
        expect(detail.moves.single.move.name, 'flamethrower');
      });

      test('skips the sprites tree and other unmodelled keys', () {
        final detail = PokemonDetail.fromJson(buildJson());

        expect(detail.toJson(), isNot(contains('sprites')));
        expect(detail.stats.single.toJson(), isNot(contains('effort')));
        expect(detail.types.first.type.toJson(), isNot(contains('url')));
      });

      test('parses a payload without the unmodelled keys', () {
        final json = buildJson()..remove('sprites');

        expect(PokemonDetail.fromJson(json).id, 6);
      });
    });

    group('toJson', () {
      test('round-trips through fromJson', () {
        final detail = PokemonDetail.fromJson(buildJson());

        expect(PokemonDetail.fromJson(detail.toJson()), equals(detail));
      });
    });

    group('copyWith', () {
      test('replaces only the given fields', () {
        final detail = PokemonDetail.fromJson(buildJson());

        final updated = detail.copyWith(name: 'charizard-mega');

        expect(updated.name, 'charizard-mega');
        expect(updated.id, detail.id);
      });

      test('keeps values when no fields given', () {
        final detail = PokemonDetail.fromJson(buildJson());

        expect(detail.copyWith(), equals(detail));
      });
    });

    group('props', () {
      test('equal instances share equality', () {
        expect(
          PokemonDetail.fromJson(buildJson()),
          equals(PokemonDetail.fromJson(buildJson())),
        );
      });

      test('differ when a field changes', () {
        final a = PokemonDetail.fromJson(buildJson());
        final b = a.copyWith(weight: 1);

        expect(a, isNot(equals(b)));
      });
    });
  });
}
