import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tesys21_demo/pokemon_list/bloc/pokemon_list_bloc.dart';
import 'package:flutter_tesys21_demo/pokemon_list/view/pokemon_list_view.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// {@template pokemon_list_page}
/// Provides [PokemonListBloc] to [PokemonListView] and triggers the initial
/// load.
/// {@endtemplate}
class PokemonListPage extends StatelessWidget {
  /// {@macro pokemon_list_page}
  const PokemonListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PokemonListBloc(
        pokemonRepository: context.read<PokemonRepository>(),
      )..add(const PokemonListStarted()),
      child: const PokemonListView(),
    );
  }
}
