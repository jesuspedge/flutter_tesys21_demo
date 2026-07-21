import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

/// {@template pokemon_type_x}
/// Presentation bindings for [PokemonType].
///
/// The palette itself lives on the enum (as ARGB tokens, so the domain package
/// stays framework-free); this only wraps it in a [Color]. It is intentionally
/// the one Pokémon-specific piece of theming in the app rather than in the
/// brand-neutral `app_ui` design system.
/// {@endtemplate}
extension PokemonTypeX on PokemonType {
  /// The type's brand color.
  Color get color => Color(hexColor);

  /// The type's display label (e.g. `Fire`).
  String get label => name.capitalized;
}

/// {@template pokemon_types_x}
/// Accent lookup for a Pokémon's type list.
/// {@endtemplate}
extension PokemonTypesX on List<PokemonType> {
  /// The accent color for a Pokémon, taken from its primary (first) type.
  /// Falls back to the neutral [PokemonType.unknown] color when empty.
  Color get accentColor => (isEmpty ? PokemonType.unknown : first).color;
}
