import 'package:equatable/equatable.dart';

/// {@template pokemon_stat}
/// A single base stat of a Pokémon (e.g. `hp` → 78).
/// {@endtemplate}
class PokemonStat extends Equatable {
  /// {@macro pokemon_stat}
  const PokemonStat({required this.name, required this.baseValue});

  /// The stat's identifier (e.g. `hp`, `attack`, `special-defense`).
  final String name;

  /// The base value of the stat.
  final int baseValue;

  /// Creates a copy of this [PokemonStat] with the given fields replaced.
  PokemonStat copyWith({String? name, int? baseValue}) => PokemonStat(
        name: name ?? this.name,
        baseValue: baseValue ?? this.baseValue,
      );

  @override
  List<Object?> get props => [name, baseValue];
}
