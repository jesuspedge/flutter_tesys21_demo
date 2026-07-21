import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pokemon_list_result.g.dart';

/// {@template pokemon_list_result}
/// A single entry in a paginated Pokémon list response.
/// {@endtemplate}
@JsonSerializable()
class PokemonListResult extends Equatable {
  /// {@macro pokemon_list_result}
  const PokemonListResult({required this.name, required this.url});

  /// Creates a [PokemonListResult] from JSON.
  factory PokemonListResult.fromJson(Map<String, dynamic> json) =>
      _$PokemonListResultFromJson(json);

  /// The Pokémon's identifier (e.g. `bulbasaur`).
  final String name;

  /// The detail endpoint URL for this Pokémon (contains the id).
  final String url;

  /// Converts this [PokemonListResult] to JSON.
  Map<String, dynamic> toJson() => _$PokemonListResultToJson(this);

  /// Creates a copy of this [PokemonListResult] with the given fields replaced.
  PokemonListResult copyWith({String? name, String? url}) => PokemonListResult(
        name: name ?? this.name,
        url: url ?? this.url,
      );

  @override
  List<Object?> get props => [name, url];
}
