import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/pokemon_detail.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

class _MockPokemonRepository extends Mock implements PokemonRepository {}

Pokemon _pokemon(int number) => Pokemon(
  number: number,
  name: 'pokemon-$number',
  imageUrl: 'https://img/$number.png',
  types: const [PokemonType.grass, PokemonType.poison],
  heightInMeters: 0.7,
  weightInKilograms: 6.9,
  moves: const ['tackle'],
  stats: const [PokemonStat(name: 'hp', baseValue: 45)],
  descriptions: const {'en': 'A seed pokemon.'},
);

PokemonPage _indexPage({required int totalCount}) => PokemonPage(
  items: const [],
  page: 0,
  pageSize: 1,
  totalCount: totalCount,
  hasMore: totalCount > 1,
);

void main() {
  late PokemonRepository repository;

  setUp(() {
    repository = _MockPokemonRepository();
  });

  PokemonDetailCubit buildCubit({int number = 1}) =>
      PokemonDetailCubit(pokemonRepository: repository, number: number);

  void stubIndex({int totalCount = 151}) {
    when(
      () => repository.getPokemonSummaries(pageSize: any(named: 'pageSize')),
    ).thenAnswer((_) async => _indexPage(totalCount: totalCount));
  }

  group('PokemonDetailCubit', () {
    test('initial state has the requested number and initial status', () {
      expect(
        buildCubit(number: 6).state,
        const PokemonDetailState(number: 6),
      );
    });

    group('load', () {
      blocTest<PokemonDetailCubit, PokemonDetailState>(
        'emits [loading, success] with the pokemon and the max number',
        setUp: () {
          when(
            () => repository.getPokemon(1),
          ).thenAnswer((_) async => _pokemon(1));
          stubIndex();
        },
        build: buildCubit,
        act: (cubit) => cubit.load(),
        expect: () => [
          const PokemonDetailState(
            status: PokemonDetailStatus.loading,
            number: 1,
          ),
          PokemonDetailState(
            status: PokemonDetailStatus.success,
            number: 1,
            pokemon: _pokemon(1),
            maxNumber: 151,
          ),
        ],
        verify: (_) {
          verify(() => repository.getPokemon(1)).called(1);
        },
      );

      blocTest<PokemonDetailCubit, PokemonDetailState>(
        'emits [loading, failure] and reports the error when the repo throws',
        setUp: () {
          when(
            () => repository.getPokemon(1),
          ).thenThrow(const PokemonRepositoryException('boom'));
          // The bound lookup now runs alongside the detail fetch, so it must be
          // stubbed even on the failure path; the detail failure still wins.
          stubIndex();
        },
        build: buildCubit,
        act: (cubit) => cubit.load(),
        expect: () => [
          const PokemonDetailState(
            status: PokemonDetailStatus.loading,
            number: 1,
          ),
          const PokemonDetailState(
            status: PokemonDetailStatus.failure,
            number: 1,
            errorMessage: 'boom',
          ),
        ],
        errors: () => [isA<PokemonRepositoryException>()],
      );

      blocTest<PokemonDetailCubit, PokemonDetailState>(
        'still succeeds when the max-number lookup fails',
        setUp: () {
          when(
            () => repository.getPokemon(1),
          ).thenAnswer((_) async => _pokemon(1));
          when(
            () => repository.getPokemonSummaries(
              pageSize: any(named: 'pageSize'),
            ),
          ).thenThrow(const PokemonRepositoryException('index down'));
        },
        build: buildCubit,
        act: (cubit) => cubit.load(),
        expect: () => [
          const PokemonDetailState(
            status: PokemonDetailStatus.loading,
            number: 1,
          ),
          PokemonDetailState(
            status: PokemonDetailStatus.success,
            number: 1,
            pokemon: _pokemon(1),
          ),
        ],
      );
    });

    group('next', () {
      blocTest<PokemonDetailCubit, PokemonDetailState>(
        'loads the following pokemon by number',
        setUp: () {
          when(
            () => repository.getPokemon(2),
          ).thenAnswer((_) async => _pokemon(2));
        },
        build: buildCubit,
        seed: () => PokemonDetailState(
          status: PokemonDetailStatus.success,
          number: 1,
          pokemon: _pokemon(1),
          maxNumber: 151,
        ),
        act: (cubit) => cubit.next(),
        expect: () => [
          PokemonDetailState(
            status: PokemonDetailStatus.loading,
            number: 2,
            pokemon: _pokemon(1),
            maxNumber: 151,
          ),
          PokemonDetailState(
            status: PokemonDetailStatus.success,
            number: 2,
            pokemon: _pokemon(2),
            maxNumber: 151,
          ),
        ],
        verify: (_) {
          verify(() => repository.getPokemon(2)).called(1);
        },
      );

      blocTest<PokemonDetailCubit, PokemonDetailState>(
        'does nothing at the last pokemon',
        build: buildCubit,
        seed: () => PokemonDetailState(
          status: PokemonDetailStatus.success,
          number: 151,
          pokemon: _pokemon(151),
          maxNumber: 151,
        ),
        act: (cubit) => cubit.next(),
        expect: () => <PokemonDetailState>[],
        verify: (_) {
          verifyNever(() => repository.getPokemon(any()));
        },
      );
    });

    group('previous', () {
      blocTest<PokemonDetailCubit, PokemonDetailState>(
        'loads the preceding pokemon by number',
        setUp: () {
          when(
            () => repository.getPokemon(1),
          ).thenAnswer((_) async => _pokemon(1));
        },
        build: buildCubit,
        seed: () => PokemonDetailState(
          status: PokemonDetailStatus.success,
          number: 2,
          pokemon: _pokemon(2),
          maxNumber: 151,
        ),
        act: (cubit) => cubit.previous(),
        expect: () => [
          PokemonDetailState(
            status: PokemonDetailStatus.loading,
            number: 1,
            pokemon: _pokemon(2),
            maxNumber: 151,
          ),
          PokemonDetailState(
            status: PokemonDetailStatus.success,
            number: 1,
            pokemon: _pokemon(1),
            maxNumber: 151,
          ),
        ],
      );

      blocTest<PokemonDetailCubit, PokemonDetailState>(
        'does nothing at the first pokemon',
        build: buildCubit,
        seed: () => PokemonDetailState(
          status: PokemonDetailStatus.success,
          number: 1,
          pokemon: _pokemon(1),
          maxNumber: 151,
        ),
        act: (cubit) => cubit.previous(),
        expect: () => <PokemonDetailState>[],
        verify: (_) {
          verifyNever(() => repository.getPokemon(any()));
        },
      );
    });
  });
}
