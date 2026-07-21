import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tesys21_demo/pokemon_detail/cubit/pokemon_detail_cubit.dart';
import 'package:flutter_tesys21_demo/theme/pokemon_type_x.dart';

/// Accent color lookup for the Pokémon detail feature.
extension PokemonDetailAccent on BuildContext {
  /// The type-tinted accent for the Pokémon currently held by
  /// [PokemonDetailCubit], falling back to the theme's primary color until the
  /// types are known.
  ///
  /// Watches the cubit — only call this from a `build` method.
  Color get pokemonAccent => select<PokemonDetailCubit, Color>((cubit) {
    final pokemon = cubit.state.pokemon;
    return pokemon == null
        ? theme.colorScheme.primary
        : pokemon.types.accentColor;
  });
}
