import 'package:pokemon_api_client/pokemon_api_client.dart';
import 'package:test/test.dart';

void main() {
  group('PokemonListResponse', () {
    // Keeps the `count`/`next`/`previous` cursor keys the model deliberately
    // does not declare, so this also covers them being ignored.
    Map<String, dynamic> buildJson() => {
          'count': 1351,
          'next': 'https://pokeapi.co/api/v2/pokemon?offset=20&limit=20',
          'previous': null,
          'results': [
            {'name': 'bulbasaur', 'url': 'https://pokeapi.co/api/v2/pokemon/1/'},
            {'name': 'ivysaur', 'url': 'https://pokeapi.co/api/v2/pokemon/2/'},
          ],
        };

    test('fromJson parses results and skips the cursor fields', () {
      final response = PokemonListResponse.fromJson(buildJson());

      expect(response.results, hasLength(2));
      expect(response.results.first.name, 'bulbasaur');
      expect(response.results.first.url, endsWith('/pokemon/1/'));
      expect(response.toJson().keys, ['results']);
    });

    test('toJson round-trips', () {
      final response = PokemonListResponse.fromJson(buildJson());

      expect(PokemonListResponse.fromJson(response.toJson()), equals(response));
    });

    test('copyWith replaces fields', () {
      final response = PokemonListResponse.fromJson(buildJson());

      expect(response.copyWith(results: const []).results, isEmpty);
      expect(response.copyWith(), equals(response));
    });

    test('props reflect equality', () {
      expect(
        PokemonListResponse.fromJson(buildJson()),
        equals(PokemonListResponse.fromJson(buildJson())),
      );
    });
  });

  group('NamedApiResource', () {
    test('fromJson/toJson/copyWith/props', () {
      const json = {'name': 'grass', 'url': 'https://x/type/12/'};

      final resource = NamedApiResource.fromJson(json);

      expect(resource.name, 'grass');
      // The resource `url` is not modelled: nothing follows it, and a detail
      // response carries well over a hundred of these.
      expect(resource.toJson(), isNot(contains('url')));
      expect(NamedApiResource.fromJson(resource.toJson()), equals(resource));
      expect(resource.copyWith(name: 'poison').name, 'poison');
      expect(resource.copyWith(), equals(resource));
    });
  });

  group('PokemonSpecies', () {
    test('fromJson extracts flavor text entries', () {
      final json = {
        'id': 1,
        'name': 'bulbasaur',
        'flavor_text_entries': [
          {
            'flavor_text': 'A strange seed\nwas planted.',
            'language': {'name': 'en', 'url': 'https://x/lang/9/'},
            'version': {'name': 'red', 'url': 'https://x/version/1/'},
          },
          {
            'flavor_text': 'Una semilla\nextraña.',
            'language': {'name': 'es', 'url': 'https://x/lang/7/'},
            'version': {'name': 'red', 'url': 'https://x/version/1/'},
          },
        ],
      };

      final species = PokemonSpecies.fromJson(json);

      expect(species.flavorTextEntries, hasLength(2));
      final english = species.flavorTextEntries
          .firstWhere((e) => e.language.name == 'en');
      expect(english.flavorText, contains('strange seed'));
      expect(english.toJson(), isNot(contains('version')));
      expect(PokemonSpecies.fromJson(species.toJson()), equals(species));
      expect(species.copyWith(flavorTextEntries: const []).flavorTextEntries,
          isEmpty);
    });
  });
}
