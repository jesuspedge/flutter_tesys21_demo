import 'package:mocktail/mocktail.dart';
import 'package:pokemon_api_client/pokemon_api_client.dart' as api;
import 'package:pokemon_repository/pokemon_repository.dart';
import 'package:test/test.dart';

class _MockPokemonApiClient extends Mock implements api.PokemonApiClient {}

api.PokemonListResult _result(String name, int number) => api.PokemonListResult(
  name: name,
  url: 'https://pokeapi.co/api/v2/pokemon/$number/',
);

/// A small unsorted index: charizard(6), bulbasaur(1), pikachu(25).
api.PokemonListResponse _indexResponse() => api.PokemonListResponse(
  results: [
    _result('charizard', 6),
    _result('bulbasaur', 1),
    _result('pikachu', 25),
  ],
);

/// The artwork URL the repository derives for a dex [number].
String _artworkUrl(int number) =>
    'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/'
    'pokemon/other/official-artwork/$number.png';

api.PokemonMove _move(String name) =>
    api.PokemonMove(move: api.NamedApiResource(name: name));

/// Carries more moves than the repository keeps, so the cap is exercised.
api.PokemonDetail _detail() => api.PokemonDetail(
  id: 6,
  name: 'charizard',
  height: 17,
  weight: 905,
  types: const [
    api.PokemonTypeSlot(
      slot: 1,
      type: api.NamedApiResource(name: 'fire'),
    ),
    api.PokemonTypeSlot(
      slot: 2,
      type: api.NamedApiResource(name: 'flying'),
    ),
  ],
  stats: const [
    api.PokemonStat(
      baseStat: 78,
      stat: api.NamedApiResource(name: 'hp'),
    ),
  ],
  moves: [
    _move('flamethrower'),
    _move('fire-spin'),
    _move('dragon-claw'),
    _move('scratch'),
    _move('ember'),
  ],
);

/// Two English entries (so "first wins" is observable) plus a Spanish one and
/// an unsupported language that must be discarded.
api.PokemonSpecies _species() => const api.PokemonSpecies(
  flavorTextEntries: [
    api.FlavorTextEntry(
      flavorText: 'Spits fire\nthat is hot\fenough to melt boulders.',
      language: api.NamedApiResource(name: 'en'),
    ),
    api.FlavorTextEntry(
      flavorText: 'A later English entry.',
      language: api.NamedApiResource(name: 'en'),
    ),
    api.FlavorTextEntry(
      flavorText: 'Escupe fuego\ntan caliente\fque funde rocas.',
      language: api.NamedApiResource(name: 'es'),
    ),
    api.FlavorTextEntry(
      flavorText: 'Crache du feu.',
      language: api.NamedApiResource(name: 'fr'),
    ),
  ],
);

void main() {
  late _MockPokemonApiClient apiClient;
  late PokemonRepository repository;

  setUp(() {
    apiClient = _MockPokemonApiClient();
    repository = PokemonRepository(apiClient: apiClient);
  });

  group('PokemonRepository', () {
    group('getPokemonSummaries', () {
      test('maps entries, derives number and artwork url', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenAnswer((_) async => _indexResponse());

        final page = await repository.getPokemonSummaries();

        final bulbasaur = page.items.firstWhere((s) => s.name == 'bulbasaur');
        expect(bulbasaur.number, 1);
        expect(bulbasaur.imageUrl, _artworkUrl(1));
        expect(bulbasaur.formattedNumber, '#001');
      });

      test('fetches the index only once across calls (caching)', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenAnswer((_) async => _indexResponse());

        await repository.getPokemonSummaries();
        await repository.getPokemonSummaries(sort: PokemonSort.name);

        verify(() => apiClient.getPokemonList(limit: 100000)).called(1);
      });

      test('sorts by number by default', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenAnswer((_) async => _indexResponse());

        final page = await repository.getPokemonSummaries();

        expect(page.items.map((s) => s.number), [1, 6, 25]);
      });

      test('sorts by name', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenAnswer((_) async => _indexResponse());

        final page = await repository.getPokemonSummaries(
          sort: PokemonSort.name,
        );

        expect(page.items.map((s) => s.name), [
          'bulbasaur',
          'charizard',
          'pikachu',
        ]);
      });

      test('searches by name substring (case-insensitive)', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenAnswer((_) async => _indexResponse());

        final page = await repository.getPokemonSummaries(query: 'CHAR');

        expect(page.items.single.name, 'charizard');
        expect(page.totalCount, 1);
      });

      test('searches by number, tolerating # and leading zeros', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenAnswer((_) async => _indexResponse());

        for (final query in ['6', '006', '#006']) {
          final page = await repository.getPokemonSummaries(query: query);
          expect(page.items.single.number, 6, reason: 'query="$query"');
        }
      });

      test('paginates and reports hasMore/totalCount', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenAnswer((_) async => _indexResponse());

        final page = await repository.getPokemonSummaries(pageSize: 2);

        expect(page.items, hasLength(2));
        expect(page.totalCount, 3);
        expect(page.hasMore, isTrue);

        final second = await repository.getPokemonSummaries(
          page: 1,
          pageSize: 2,
        );
        expect(second.items, hasLength(1));
        expect(second.hasMore, isFalse);
      });

      test('returns an empty page when page is out of range', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenAnswer((_) async => _indexResponse());

        final page = await repository.getPokemonSummaries(page: 10);

        expect(page.items, isEmpty);
        expect(page.hasMore, isFalse);
      });

      test('skips entries whose number cannot be parsed', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenAnswer(
          (_) async => const api.PokemonListResponse(
            results: [
              api.PokemonListResult(name: 'good', url: 'https://x/pokemon/7/'),
              api.PokemonListResult(name: 'bad', url: 'https://x/pokemon/na/'),
            ],
          ),
        );

        final page = await repository.getPokemonSummaries();

        expect(page.items.map((s) => s.name), ['good']);
      });

      test('skips alternate forms (numbers >= 10000)', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenAnswer(
          (_) async => api.PokemonListResponse(
            results: [
              _result('charizard', 6),
              _result('charizard-mega-x', 10034),
              _result('rattata-alola', 10091),
            ],
          ),
        );

        final page = await repository.getPokemonSummaries();

        expect(page.items.map((s) => s.name), ['charizard']);
        expect(page.totalCount, 1);
      });

      test('validates page and pageSize', () async {
        expect(
          () => repository.getPokemonSummaries(page: -1),
          throwsArgumentError,
        );
        expect(
          () => repository.getPokemonSummaries(pageSize: 0),
          throwsArgumentError,
        );
      });

      test('wraps api failures in PokemonRepositoryException', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenThrow(const api.PokemonApiException('boom', statusCode: 500));

        expect(
          repository.getPokemonSummaries,
          throwsA(isA<PokemonRepositoryException>()),
        );
      });

      test('wraps network failures in PokemonRepositoryException', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenThrow(const api.NetworkException('offline'));

        expect(
          repository.getPokemonSummaries,
          throwsA(isA<PokemonRepositoryException>()),
        );
      });

      test('clearCache forces the index to be re-fetched', () async {
        when(
          () => apiClient.getPokemonList(limit: any(named: 'limit')),
        ).thenAnswer((_) async => _indexResponse());

        await repository.getPokemonSummaries();
        repository.clearCache();
        await repository.getPokemonSummaries();

        verify(() => apiClient.getPokemonList(limit: 100000)).called(2);
      });
    });

    group('getPokemon', () {
      setUp(() {
        when(
          () => apiClient.getPokemonDetail(any()),
        ).thenAnswer((_) async => _detail());
        when(
          () => apiClient.getPokemonSpecies(any()),
        ).thenAnswer((_) async => _species());
      });

      test('composes detail + species into a domain Pokemon', () async {
        final pokemon = await repository.getPokemon(6);

        expect(pokemon.number, 6);
        expect(pokemon.name, 'charizard');
        expect(pokemon.stats.single.name, 'hp');
        expect(pokemon.stats.single.baseValue, 78);
        expect(pokemon.imageUrl, _artworkUrl(6));
      });

      test('maps type names onto PokemonType', () async {
        final pokemon = await repository.getPokemon(6);

        expect(pokemon.types, [PokemonType.fire, PokemonType.flying]);
      });

      test('falls back to PokemonType.unknown for an unmapped type', () async {
        when(() => apiClient.getPokemonDetail(any())).thenAnswer(
          (_) async => _detail().copyWith(
            types: const [
              api.PokemonTypeSlot(
                slot: 1,
                type: api.NamedApiResource(name: 'stellar'),
              ),
            ],
          ),
        );

        final pokemon = await repository.getPokemon(6);

        expect(pokemon.types, [PokemonType.unknown]);
      });

      test('converts height (dm->m) and weight (hg->kg)', () async {
        final pokemon = await repository.getPokemon(6);

        expect(pokemon.heightInMeters, 1.7);
        expect(pokemon.weightInKilograms, 90.5);
      });

      test('keeps only the first three moves', () async {
        final pokemon = await repository.getPokemon(6);

        expect(pokemon.moves, ['flamethrower', 'fire-spin', 'dragon-claw']);
      });

      test('keeps the first entry per supported language', () async {
        final pokemon = await repository.getPokemon(6);

        expect(pokemon.descriptions.keys, unorderedEquals(['en', 'es']));
        expect(
          pokemon.descriptionFor('en'),
          'Spits fire that is hot enough to melt boulders.',
        );
        expect(
          pokemon.descriptionFor('es'),
          'Escupe fuego tan caliente que funde rocas.',
        );
      });

      test('falls back to English when a language is missing', () async {
        when(() => apiClient.getPokemonSpecies(any())).thenAnswer(
          (_) async => const api.PokemonSpecies(
            flavorTextEntries: [
              api.FlavorTextEntry(
                flavorText: 'English only.',
                language: api.NamedApiResource(name: 'en'),
              ),
            ],
          ),
        );

        final pokemon = await repository.getPokemon(6);

        expect(pokemon.descriptionFor('es'), 'English only.');
      });

      test('returns no descriptions when no entry is supported', () async {
        when(() => apiClient.getPokemonSpecies(any())).thenAnswer(
          (_) async => const api.PokemonSpecies(
            flavorTextEntries: [
              api.FlavorTextEntry(
                flavorText: 'Crache du feu.',
                language: api.NamedApiResource(name: 'fr'),
              ),
            ],
          ),
        );

        final pokemon = await repository.getPokemon(6);

        expect(pokemon.descriptions, isEmpty);
        expect(pokemon.descriptionFor('en'), isEmpty);
      });

      // The real client is `async`, so its failures always arrive as a failed
      // future rather than a synchronous throw. These stubs mirror that: a
      // synchronous `thenThrow` would escape before the two requests are ever
      // joined, and so would not exercise the error path that actually runs.
      test('wraps api failures in PokemonRepositoryException', () async {
        when(() => apiClient.getPokemonDetail(any())).thenAnswer(
          (_) => Future.error(
            const api.PokemonApiException('nope', statusCode: 404),
          ),
        );

        await expectLater(
          () => repository.getPokemon(6),
          throwsA(isA<PokemonRepositoryException>()),
        );
      });

      test('wraps a species failure in PokemonRepositoryException', () async {
        when(
          () => apiClient.getPokemonDetail(any()),
        ).thenAnswer((_) async => _detail());
        when(() => apiClient.getPokemonSpecies(any())).thenAnswer(
          (_) => Future.error(
            const api.PokemonApiException('nope', statusCode: 404),
          ),
        );

        await expectLater(
          () => repository.getPokemon(6),
          throwsA(isA<PokemonRepositoryException>()),
        );
      });

      test('wraps network failures in PokemonRepositoryException', () async {
        when(() => apiClient.getPokemonDetail(any())).thenAnswer(
          (_) => Future.error(const api.NetworkException('offline')),
        );

        await expectLater(
          () => repository.getPokemon(6),
          throwsA(isA<PokemonRepositoryException>()),
        );
      });
    });

    test('PokemonRepositoryException.toString includes cause', () {
      const exception = PokemonRepositoryException('failed', cause: 'root');

      expect(exception.toString(), contains('failed'));
      expect(exception.toString(), contains('root'));
    });
  });
}
