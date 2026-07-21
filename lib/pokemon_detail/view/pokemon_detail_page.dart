import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/cubit/pokemon_detail_cubit.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/view/pokemon_detail_view.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// {@template pokemon_detail_page}
/// Provides [PokemonDetailCubit] to [PokemonDetailView] and triggers the
/// initial load for the given dex [number].
/// {@endtemplate}
class PokemonDetailPage extends StatelessWidget {
  /// {@macro pokemon_detail_page}
  const PokemonDetailPage({required this.number, super.key});

  /// The national dex number of the Pokémon to show.
  final int number;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = PokemonDetailCubit(
          pokemonRepository: context.read<PokemonRepository>(),
          number: number,
        );
        unawaited(cubit.load());
        return cubit;
      },
      child: const PokemonDetailView(),
    );
  }
}
