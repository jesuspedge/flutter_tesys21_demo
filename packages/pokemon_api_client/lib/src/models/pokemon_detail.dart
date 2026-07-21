import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pokemon_api_client/src/models/pokemon_move.dart';
import 'package:pokemon_api_client/src/models/pokemon_stat.dart';
import 'package:pokemon_api_client/src/models/pokemon_type_slot.dart';

part 'pokemon_detail.g.dart';

/// {@template pokemon_detail}
/// The response of the `GET /pokemon/{id}` endpoint.
///
/// Only the fields consumed by this project are modelled. Notably the whole
/// `sprites` tree is skipped: the official artwork URL it carries is the same
/// one consumers derive from the dex number, and it is by far the largest
/// branch of the payload.
/// {@endtemplate}
@JsonSerializable(explicitToJson: true)
class PokemonDetail extends Equatable {
  /// {@macro pokemon_detail}
  const PokemonDetail({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.types,
    required this.stats,
    required this.moves,
  });

  /// Creates a [PokemonDetail] from JSON.
  factory PokemonDetail.fromJson(Map<String, dynamic> json) =>
      _$PokemonDetailFromJson(json);

  /// The Pokémon's national dex number.
  final int id;

  /// The Pokémon's identifier (e.g. `charizard`).
  final String name;

  /// The height in decimetres (dm).
  final int height;

  /// The weight in hectograms (hg).
  final int weight;

  /// The Pokémon's typing entries.
  final List<PokemonTypeSlot> types;

  /// The Pokémon's base stats.
  final List<PokemonStat> stats;

  /// The moves the Pokémon can learn.
  final List<PokemonMove> moves;

  /// Converts this [PokemonDetail] to JSON.
  Map<String, dynamic> toJson() => _$PokemonDetailToJson(this);

  /// Creates a copy of this [PokemonDetail] with the given fields replaced.
  PokemonDetail copyWith({
    int? id,
    String? name,
    int? height,
    int? weight,
    List<PokemonTypeSlot>? types,
    List<PokemonStat>? stats,
    List<PokemonMove>? moves,
  }) =>
      PokemonDetail(
        id: id ?? this.id,
        name: name ?? this.name,
        height: height ?? this.height,
        weight: weight ?? this.weight,
        types: types ?? this.types,
        stats: stats ?? this.stats,
        moves: moves ?? this.moves,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        height,
        weight,
        types,
        stats,
        moves,
      ];
}
