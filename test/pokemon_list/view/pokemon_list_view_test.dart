import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tesys21_demo/pokemon_list/pokemon_list.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

import '../../helpers/pump_app.dart';

class _MockPokemonListBloc
    extends MockBloc<PokemonListEvent, PokemonListState>
    implements PokemonListBloc {}

PokemonSummary _summary(int number) => PokemonSummary(
      number: number,
      name: 'pokemon-$number',
      imageUrl: 'https://img/$number.png',
    );

void main() {
  late PokemonListBloc bloc;

  setUp(() {
    bloc = _MockPokemonListBloc();
  });

  Widget subject() => BlocProvider<PokemonListBloc>.value(
        value: bloc,
        child: const PokemonListView(),
      );

  group('PokemonListView', () {
    testWidgets('renders skeleton grid while first load is in progress',
        (tester) async {
      when(() => bloc.state).thenReturn(
        const PokemonListState(status: PokemonListStatus.loading),
      );

      await tester.pumpApp(subject());

      expect(find.byType(PokemonGridSkeleton), findsOneWidget);
    });

    testWidgets('renders a grid of cards on success', (tester) async {
      when(() => bloc.state).thenReturn(
        PokemonListState(
          status: PokemonListStatus.success,
          pokemons: [_summary(1), _summary(2), _summary(3)],
        ),
      );

      await tester.pumpApp(subject());

      expect(find.byType(PokemonGrid), findsOneWidget);
      expect(find.byType(PokemonCard), findsNWidgets(3));
    });

    testWidgets('renders empty message when there are no results',
        (tester) async {
      when(() => bloc.state).thenReturn(
        const PokemonListState(status: PokemonListStatus.success),
      );

      await tester.pumpApp(subject());

      expect(find.byType(PokemonListEmpty), findsOneWidget);
    });

    testWidgets('renders error with retry on failure', (tester) async {
      when(() => bloc.state).thenReturn(
        const PokemonListState(
          status: PokemonListStatus.failure,
          errorMessage: 'boom',
        ),
      );

      await tester.pumpApp(subject());

      expect(find.byType(PokemonListError), findsOneWidget);
      expect(find.text('boom'), findsOneWidget);

      await tester.tap(find.byType(FilledButton));
      verify(() => bloc.add(const PokemonListStarted())).called(1);
    });

    testWidgets('dispatches PokemonListSearchChanged when typing',
        (tester) async {
      when(() => bloc.state).thenReturn(
        const PokemonListState(status: PokemonListStatus.success),
      );

      await tester.pumpApp(subject());
      await tester.enterText(find.byType(TextField), 'pika');

      verify(() => bloc.add(const PokemonListSearchChanged('pika'))).called(1);
    });

    testWidgets('dispatches PokemonListSortChanged when picking a sort option',
        (tester) async {
      when(() => bloc.state).thenReturn(
        const PokemonListState(status: PokemonListStatus.success),
      );

      await tester.pumpApp(subject());

      await tester.tap(find.byType(PopupMenuButton<PokemonSort>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();

      verify(() => bloc.add(const PokemonListSortChanged(PokemonSort.name)))
          .called(1);
    });
  });
}
