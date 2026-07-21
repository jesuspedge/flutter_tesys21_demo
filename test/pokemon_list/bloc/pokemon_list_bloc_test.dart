import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tesys21_demo/pokemon_list/bloc/pokemon_list_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

class _MockPokemonRepository extends Mock implements PokemonRepository {}

PokemonSummary _summary(int number) => PokemonSummary(
      number: number,
      name: 'pokemon-$number',
      imageUrl: 'https://img/$number.png',
    );

PokemonPage _page(
  List<PokemonSummary> items, {
  int page = 0,
  bool hasMore = false,
}) =>
    PokemonPage(
      items: items,
      page: page,
      pageSize: 30,
      totalCount: items.length,
      hasMore: hasMore,
    );

void main() {
  late PokemonRepository repository;

  setUpAll(() {
    registerFallbackValue(PokemonSort.number);
  });

  setUp(() {
    repository = _MockPokemonRepository();
  });

  PokemonListBloc buildBloc() =>
      PokemonListBloc(pokemonRepository: repository);

  group('PokemonListBloc', () {
    test('initial state is PokemonListState()', () {
      expect(buildBloc().state, const PokemonListState());
    });

    group('PokemonListStarted', () {
      blocTest<PokemonListBloc, PokemonListState>(
        'emits [loading, success] with the first page',
        setUp: () {
          when(
            () => repository.getPokemonSummaries(
              sort: any(named: 'sort'),
              query: any(named: 'query'),
              pageSize: any(named: 'pageSize'),
            ),
          ).thenAnswer(
            (_) async => _page([_summary(1), _summary(2)], hasMore: true),
          );
        },
        build: buildBloc,
        act: (bloc) => bloc.add(const PokemonListStarted()),
        expect: () => [
          const PokemonListState(status: PokemonListStatus.loading),
          PokemonListState(
            status: PokemonListStatus.success,
            pokemons: [_summary(1), _summary(2)],
          ),
        ],
      );

      blocTest<PokemonListBloc, PokemonListState>(
        'emits [loading, failure] and reports error when the repo throws',
        setUp: () {
          when(
            () => repository.getPokemonSummaries(
              sort: any(named: 'sort'),
              query: any(named: 'query'),
              pageSize: any(named: 'pageSize'),
            ),
          ).thenThrow(const PokemonRepositoryException('boom'));
        },
        build: buildBloc,
        act: (bloc) => bloc.add(const PokemonListStarted()),
        expect: () => [
          const PokemonListState(status: PokemonListStatus.loading),
          const PokemonListState(
            status: PokemonListStatus.failure,
            errorMessage: 'boom',
          ),
        ],
        errors: () => [isA<PokemonRepositoryException>()],
      );
    });

    group('PokemonListNextPageRequested', () {
      blocTest<PokemonListBloc, PokemonListState>(
        'appends the next page and updates hasMore',
        setUp: () {
          when(
            () => repository.getPokemonSummaries(
              sort: any(named: 'sort'),
              query: any(named: 'query'),
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            ),
          ).thenAnswer((_) async => _page([_summary(3)], page: 1));
        },
        build: buildBloc,
        seed: () => PokemonListState(
          status: PokemonListStatus.success,
          pokemons: [_summary(1), _summary(2)],
        ),
        act: (bloc) => bloc.add(const PokemonListNextPageRequested()),
        expect: () => [
          PokemonListState(
            status: PokemonListStatus.success,
            pokemons: [_summary(1), _summary(2)],
            isLoadingMore: true,
          ),
          PokemonListState(
            status: PokemonListStatus.success,
            pokemons: [_summary(1), _summary(2), _summary(3)],
            page: 1,
            hasMore: false,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.getPokemonSummaries(
              query: '',
              page: 1,
              pageSize: any(named: 'pageSize'),
            ),
          ).called(1);
        },
      );

      blocTest<PokemonListBloc, PokemonListState>(
        'does nothing when hasMore is false',
        build: buildBloc,
        seed: () => PokemonListState(
          status: PokemonListStatus.success,
          pokemons: [_summary(1)],
          hasMore: false,
        ),
        act: (bloc) => bloc.add(const PokemonListNextPageRequested()),
        expect: () => <PokemonListState>[],
        verify: (_) {
          verifyNever(
            () => repository.getPokemonSummaries(
              sort: any(named: 'sort'),
              query: any(named: 'query'),
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            ),
          );
        },
      );
    });

    group('PokemonListSearchChanged', () {
      blocTest<PokemonListBloc, PokemonListState>(
        'debounces, resets to page 0, and queries with the new text',
        setUp: () {
          when(
            () => repository.getPokemonSummaries(
              sort: any(named: 'sort'),
              query: any(named: 'query'),
              pageSize: any(named: 'pageSize'),
            ),
          ).thenAnswer((_) async => _page([_summary(6)]));
        },
        build: buildBloc,
        act: (bloc) => bloc.add(const PokemonListSearchChanged('char')),
        wait: const Duration(milliseconds: 400),
        expect: () => [
          const PokemonListState(query: 'char'),
          const PokemonListState(
            query: 'char',
            status: PokemonListStatus.loading,
          ),
          PokemonListState(
            query: 'char',
            status: PokemonListStatus.success,
            pokemons: [_summary(6)],
            hasMore: false,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.getPokemonSummaries(
              query: 'char',
              pageSize: any(named: 'pageSize'),
            ),
          ).called(1);
        },
      );
    });

    group('PokemonListSortChanged', () {
      blocTest<PokemonListBloc, PokemonListState>(
        'reloads from page 0 with the new sort',
        setUp: () {
          when(
            () => repository.getPokemonSummaries(
              sort: any(named: 'sort'),
              query: any(named: 'query'),
              pageSize: any(named: 'pageSize'),
            ),
          ).thenAnswer((_) async => _page([_summary(1)]));
        },
        build: buildBloc,
        act: (bloc) => bloc.add(const PokemonListSortChanged(PokemonSort.name)),
        expect: () => [
          const PokemonListState(sort: PokemonSort.name),
          const PokemonListState(
            sort: PokemonSort.name,
            status: PokemonListStatus.loading,
          ),
          PokemonListState(
            sort: PokemonSort.name,
            status: PokemonListStatus.success,
            pokemons: [_summary(1)],
            hasMore: false,
          ),
        ],
        verify: (_) {
          verify(
            () => repository.getPokemonSummaries(
              sort: PokemonSort.name,
              query: '',
              pageSize: any(named: 'pageSize'),
            ),
          ).called(1);
        },
      );
    });
  });
}
