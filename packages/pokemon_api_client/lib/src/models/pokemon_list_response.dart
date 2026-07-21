import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pokemon_api_client/src/models/pokemon_list_result.dart';

part 'pokemon_list_response.g.dart';

/// {@template pokemon_list_response}
/// A response from the `GET /pokemon` endpoint.
///
/// The `count`/`next`/`previous` cursor fields are intentionally not modelled:
/// the repository fetches the whole index in one call and paginates in memory.
/// {@endtemplate}
@JsonSerializable(explicitToJson: true)
class PokemonListResponse extends Equatable {
  /// {@macro pokemon_list_response}
  const PokemonListResponse({required this.results});

  /// Creates a [PokemonListResponse] from JSON.
  factory PokemonListResponse.fromJson(Map<String, dynamic> json) =>
      _$PokemonListResponseFromJson(json);

  /// The Pokémon entries in this response.
  final List<PokemonListResult> results;

  /// Converts this [PokemonListResponse] to JSON.
  Map<String, dynamic> toJson() => _$PokemonListResponseToJson(this);

  /// Creates a copy of this [PokemonListResponse] with the given fields
  /// replaced.
  PokemonListResponse copyWith({List<PokemonListResult>? results}) =>
      PokemonListResponse(results: results ?? this.results);

  @override
  List<Object?> get props => [results];
}
