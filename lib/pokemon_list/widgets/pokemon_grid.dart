import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tesys21_demo/pokemon_list/bloc/pokemon_list_bloc.dart';
import 'package:flutter_tesys21_demo/pokemon_list/widgets/pokemon_card.dart';
import 'package:flutter_tesys21_demo/router/app_router.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// {@template pokemon_grid}
/// A scrollable 3-column grid of [PokemonCard]s that drives infinite scroll.
///
/// Reads the summaries and the loading-more flag from [PokemonListBloc]. When
/// the user scrolls near the bottom, it dispatches
/// [PokemonListNextPageRequested] to append the next page.
/// {@endtemplate}
class PokemonGrid extends StatefulWidget {
  /// {@macro pokemon_grid}
  const PokemonGrid({super.key});

  @override
  State<PokemonGrid> createState() => _PokemonGridState();
}

class _PokemonGridState extends State<PokemonGrid> {
  final _scrollController = ScrollController();

  /// Distance from the bottom at which the next page is requested.
  static const _scrollThreshold = 200.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _scrollThreshold) {
      context.read<PokemonListBloc>().add(const PokemonListNextPageRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final pokemons = context.select<PokemonListBloc, List<PokemonSummary>>(
      (bloc) => bloc.state.pokemons,
    );
    final isLoadingMore = context.select<PokemonListBloc, bool>(
      (bloc) => bloc.state.isLoadingMore,
    );

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.78,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final pokemon = pokemons[index];
                return GestureDetector(
                  onTap: () => unawaited(
                    PokemonDetailRoute(number: pokemon.number).push<void>(
                      context,
                    ),
                  ),
                  child: PokemonCard(pokemon: pokemon),
                );
              },
              childCount: pokemons.length,
            ),
          ),
        ),
        if (isLoadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}
