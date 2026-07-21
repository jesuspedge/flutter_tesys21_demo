import 'package:app_core/app_core.dart';
import 'package:equatable/equatable.dart';

/// {@template pokemon_summary}
/// A lightweight Pokémon entry used in list views.
///
/// Carries only what a list row needs: [number], [name], and a ready-to-use
/// official artwork [imageUrl].
/// {@endtemplate}
class PokemonSummary extends Equatable {
  /// {@macro pokemon_summary}
  const PokemonSummary({
    required this.number,
    required this.name,
    required this.imageUrl,
  });

  /// The national dex number.
  final int number;

  /// The Pokémon's identifier (e.g. `charizard`).
  final String name;

  /// A URL pointing to the Pokémon's official artwork.
  final String imageUrl;

  /// The number formatted for display, zero-padded to 3 digits (e.g. `#006`).
  String get formattedNumber => '#${number.padZeros()}';

  /// Creates a copy of this [PokemonSummary] with the given fields replaced.
  PokemonSummary copyWith({int? number, String? name, String? imageUrl}) =>
      PokemonSummary(
        number: number ?? this.number,
        name: name ?? this.name,
        imageUrl: imageUrl ?? this.imageUrl,
      );

  @override
  List<Object?> get props => [number, name, imageUrl];
}
