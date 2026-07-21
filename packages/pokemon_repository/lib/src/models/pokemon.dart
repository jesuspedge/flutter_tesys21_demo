import 'package:app_core/app_core.dart';
import 'package:equatable/equatable.dart';
import 'package:pokemon_repository/src/models/pokemon_stat.dart';
import 'package:pokemon_repository/src/models/pokemon_type.dart';

/// {@template pokemon}
/// A fully detailed Pokémon, shaped for the product.
///
/// Units are normalized to the metric system ([heightInMeters],
/// [weightInKilograms]) and [descriptions] holds cleaned flavor text per
/// language — read it through [descriptionFor].
/// {@endtemplate}
class Pokemon extends Equatable {
  /// {@macro pokemon}
  const Pokemon({
    required this.number,
    required this.name,
    required this.imageUrl,
    required this.types,
    required this.heightInMeters,
    required this.weightInKilograms,
    required this.moves,
    required this.stats,
    required this.descriptions,
  });

  /// The national dex number.
  final int number;

  /// The Pokémon's identifier (e.g. `charizard`).
  final String name;

  /// A URL pointing to the Pokémon's official artwork.
  final String imageUrl;

  /// The Pokémon's types (e.g. `[PokemonType.fire, PokemonType.flying]`).
  final List<PokemonType> types;

  /// The height in meters.
  final double heightInMeters;

  /// The weight in kilograms.
  final double weightInKilograms;

  /// The names of a few representative moves the Pokémon can learn.
  final List<String> moves;

  /// The Pokémon's base stats.
  final List<PokemonStat> stats;

  /// The Pokédex description per language code (e.g. `en`, `es`), with control
  /// characters normalized.
  final Map<String, String> descriptions;

  /// The number formatted for display, zero-padded to 3 digits (e.g. `#006`).
  String get formattedNumber => '#${number.padZeros()}';

  /// The Pokédex description for [languageCode], falling back to English and
  /// then to an empty string.
  String descriptionFor(String languageCode) =>
      descriptions[languageCode] ?? descriptions['en'] ?? '';

  /// Creates a copy of this [Pokemon] with the given fields replaced.
  Pokemon copyWith({
    int? number,
    String? name,
    String? imageUrl,
    List<PokemonType>? types,
    double? heightInMeters,
    double? weightInKilograms,
    List<String>? moves,
    List<PokemonStat>? stats,
    Map<String, String>? descriptions,
  }) =>
      Pokemon(
        number: number ?? this.number,
        name: name ?? this.name,
        imageUrl: imageUrl ?? this.imageUrl,
        types: types ?? this.types,
        heightInMeters: heightInMeters ?? this.heightInMeters,
        weightInKilograms: weightInKilograms ?? this.weightInKilograms,
        moves: moves ?? this.moves,
        stats: stats ?? this.stats,
        descriptions: descriptions ?? this.descriptions,
      );

  @override
  List<Object?> get props => [
        number,
        name,
        imageUrl,
        types,
        heightInMeters,
        weightInKilograms,
        moves,
        stats,
        descriptions,
      ];
}
