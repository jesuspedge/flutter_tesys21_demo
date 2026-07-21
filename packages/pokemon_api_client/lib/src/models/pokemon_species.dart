import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pokemon_api_client/src/models/flavor_text_entry.dart';

part 'pokemon_species.g.dart';

/// {@template pokemon_species}
/// The response of the `GET /pokemon-species/{id}` endpoint.
///
/// Only the flavor-text (description) entries are modelled — the id and name
/// are already known from the detail endpoint the species is fetched alongside.
/// {@endtemplate}
@JsonSerializable(explicitToJson: true)
class PokemonSpecies extends Equatable {
  /// {@macro pokemon_species}
  const PokemonSpecies({required this.flavorTextEntries});

  /// Creates a [PokemonSpecies] from JSON.
  factory PokemonSpecies.fromJson(Map<String, dynamic> json) =>
      _$PokemonSpeciesFromJson(json);

  /// The localized Pokédex description entries.
  @JsonKey(name: 'flavor_text_entries')
  final List<FlavorTextEntry> flavorTextEntries;

  /// Converts this [PokemonSpecies] to JSON.
  Map<String, dynamic> toJson() => _$PokemonSpeciesToJson(this);

  /// Creates a copy of this [PokemonSpecies] with the given fields replaced.
  PokemonSpecies copyWith({List<FlavorTextEntry>? flavorTextEntries}) =>
      PokemonSpecies(
        flavorTextEntries: flavorTextEntries ?? this.flavorTextEntries,
      );

  @override
  List<Object?> get props => [flavorTextEntries];
}
