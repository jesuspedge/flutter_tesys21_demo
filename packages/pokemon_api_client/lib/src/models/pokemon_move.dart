import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pokemon_api_client/src/models/named_api_resource.dart';

part 'pokemon_move.g.dart';

/// {@template pokemon_move}
/// A single move a Pokémon can learn.
///
/// Only the move reference is modelled; version-group learn details are
/// intentionally omitted as they are not needed by consumers.
/// {@endtemplate}
@JsonSerializable(explicitToJson: true)
class PokemonMove extends Equatable {
  /// {@macro pokemon_move}
  const PokemonMove({required this.move});

  /// Creates a [PokemonMove] from JSON.
  factory PokemonMove.fromJson(Map<String, dynamic> json) =>
      _$PokemonMoveFromJson(json);

  /// A reference to the move resource (use `move.name`).
  final NamedApiResource move;

  /// Converts this [PokemonMove] to JSON.
  Map<String, dynamic> toJson() => _$PokemonMoveToJson(this);

  /// Creates a copy of this [PokemonMove] with the given fields replaced.
  PokemonMove copyWith({NamedApiResource? move}) =>
      PokemonMove(move: move ?? this.move);

  @override
  List<Object?> get props => [move];
}
