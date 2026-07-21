import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pokemon_api_client/src/models/named_api_resource.dart';

part 'pokemon_stat.g.dart';

/// {@template pokemon_stat}
/// A single base-stat entry for a Pokémon.
///
/// The `effort` (EV yield) field is not modelled; nothing consumes it.
/// {@endtemplate}
@JsonSerializable(explicitToJson: true)
class PokemonStat extends Equatable {
  /// {@macro pokemon_stat}
  const PokemonStat({required this.baseStat, required this.stat});

  /// Creates a [PokemonStat] from JSON.
  factory PokemonStat.fromJson(Map<String, dynamic> json) =>
      _$PokemonStatFromJson(json);

  /// The base value of this stat.
  @JsonKey(name: 'base_stat')
  final int baseStat;

  /// A reference to the stat resource (use `stat.name`, e.g. `hp`, `attack`).
  final NamedApiResource stat;

  /// Converts this [PokemonStat] to JSON.
  Map<String, dynamic> toJson() => _$PokemonStatToJson(this);

  /// Creates a copy of this [PokemonStat] with the given fields replaced.
  PokemonStat copyWith({int? baseStat, NamedApiResource? stat}) => PokemonStat(
        baseStat: baseStat ?? this.baseStat,
        stat: stat ?? this.stat,
      );

  @override
  List<Object?> get props => [baseStat, stat];
}
