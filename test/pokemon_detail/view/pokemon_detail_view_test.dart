import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/pokemon_detail.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

import '../../helpers/pump_app.dart';

class _MockPokemonDetailCubit extends MockCubit<PokemonDetailState>
    implements PokemonDetailCubit {}

Pokemon _pokemon(int number) => Pokemon(
      number: number,
      name: 'bulbasaur',
      imageUrl: 'https://img/$number.png',
      types: const [PokemonType.grass, PokemonType.poison],
      heightInMeters: 0.7,
      weightInKilograms: 6.9,
      moves: const ['tackle', 'vine-whip', 'razor-leaf'],
      stats: const [
        PokemonStat(name: 'hp', baseValue: 45),
        PokemonStat(name: 'speed', baseValue: 45),
      ],
      descriptions: const {
        'en': 'A seed pokemon.',
        'es': 'Un pokemon semilla.',
      },
    );

void main() {
  late PokemonDetailCubit cubit;

  setUp(() {
    cubit = _MockPokemonDetailCubit();
    when(() => cubit.next()).thenAnswer((_) async {});
    when(() => cubit.previous()).thenAnswer((_) async {});
    when(() => cubit.retry()).thenAnswer((_) async {});
  });

  Widget subject() => BlocProvider<PokemonDetailCubit>.value(
        value: cubit,
        child: const PokemonDetailView(),
      );

  group('PokemonDetailView', () {
    testWidgets('renders the skeleton while loading with no pokemon yet',
        (tester) async {
      when(() => cubit.state).thenReturn(
        const PokemonDetailState(
          status: PokemonDetailStatus.loading,
          number: 1,
        ),
      );

      await tester.pumpApp(subject());

      expect(find.byType(PokemonDetailSkeleton), findsOneWidget);
      // The artwork header renders during loading so the forward Hero flight
      // has a destination to fly to.
      expect(find.byType(PokemonImagePager), findsOneWidget);
    });

    testWidgets('renders error with retry on failure with no pokemon',
        (tester) async {
      when(() => cubit.state).thenReturn(
        const PokemonDetailState(
          status: PokemonDetailStatus.failure,
          number: 1,
          errorMessage: 'boom',
        ),
      );

      await tester.pumpApp(subject());

      expect(find.byType(PokemonDetailError), findsOneWidget);
      expect(find.text('boom'), findsOneWidget);

      await tester.tap(find.byType(FilledButton));
      verify(() => cubit.retry()).called(1);
    });

    testWidgets('renders the sections on success', (tester) async {
      when(() => cubit.state).thenReturn(
        PokemonDetailState(
          status: PokemonDetailStatus.success,
          number: 1,
          pokemon: _pokemon(1),
          maxNumber: 151,
        ),
      );

      await tester.pumpApp(subject());

      expect(find.byType(PokemonImagePager), findsOneWidget);
      expect(find.byType(PokemonTypeChip), findsNWidgets(2));
      expect(find.byType(PokemonAboutSection), findsOneWidget);
      expect(find.byType(PokemonBaseStats), findsOneWidget);
      expect(find.text('Bulbasaur'), findsOneWidget);
      expect(find.text('#001'), findsOneWidget);
      expect(find.text('A seed pokemon.'), findsOneWidget);
    });

    testWidgets('renders every move the pokemon carries', (tester) async {
      when(() => cubit.state).thenReturn(
        PokemonDetailState(
          status: PokemonDetailStatus.success,
          number: 1,
          pokemon: _pokemon(1),
          maxNumber: 151,
        ),
      );

      await tester.pumpApp(subject());

      expect(find.text('Tackle'), findsOneWidget);
      expect(find.text('Vine Whip'), findsOneWidget);
      expect(find.text('Razor Leaf'), findsOneWidget);
    });

    testWidgets('renders the description for the active locale',
        (tester) async {
      when(() => cubit.state).thenReturn(
        PokemonDetailState(
          status: PokemonDetailStatus.success,
          number: 1,
          pokemon: _pokemon(1),
          maxNumber: 151,
        ),
      );

      await tester.pumpApp(subject(), locale: const Locale('es'));

      expect(find.text('Un pokemon semilla.'), findsOneWidget);
      expect(find.text('A seed pokemon.'), findsNothing);
    });

    testWidgets('tapping the next arrow calls cubit.next', (tester) async {
      when(() => cubit.state).thenReturn(
        PokemonDetailState(
          status: PokemonDetailStatus.success,
          number: 1,
          pokemon: _pokemon(1),
          maxNumber: 151,
        ),
      );

      await tester.pumpApp(subject());

      await tester.tap(find.widgetWithIcon(IconButton, Icons.chevron_right));
      verify(() => cubit.next()).called(1);
    });

    testWidgets('hides the previous arrow at the first pokemon',
        (tester) async {
      when(() => cubit.state).thenReturn(
        PokemonDetailState(
          status: PokemonDetailStatus.success,
          number: 1,
          pokemon: _pokemon(1),
          maxNumber: 151,
        ),
      );

      await tester.pumpApp(subject());

      expect(
        find.widgetWithIcon(IconButton, Icons.chevron_left),
        findsNothing,
      );
      expect(
        find.widgetWithIcon(IconButton, Icons.chevron_right),
        findsOneWidget,
      );
    });
  });
}
