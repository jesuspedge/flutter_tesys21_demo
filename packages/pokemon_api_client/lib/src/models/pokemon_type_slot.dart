import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pokemon_api_client/src/models/named_api_resource.dart';

part 'pokemon_type_slot.g.dart';

/// {@template pokemon_type_slot}
/// A single typing entry for a Pokémon (slot position + type reference).
/// {@endtemplate}
@JsonSerializable(explicitToJson: true)
class PokemonTypeSlot extends Equatable {
  /// {@macro pokemon_type_slot}
  const PokemonTypeSlot({required this.slot, required this.type});

  /// Creates a [PokemonTypeSlot] from JSON.
  factory PokemonTypeSlot.fromJson(Map<String, dynamic> json) =>
      _$PokemonTypeSlotFromJson(json);

  /// The order in which this type applies (1 = primary, 2 = secondary).
  final int slot;

  /// A reference to the type resource (use `type.name`).
  final NamedApiResource type;

  /// Converts this [PokemonTypeSlot] to JSON.
  Map<String, dynamic> toJson() => _$PokemonTypeSlotToJson(this);

  /// Creates a copy of this [PokemonTypeSlot] with the given fields replaced.
  PokemonTypeSlot copyWith({int? slot, NamedApiResource? type}) =>
      PokemonTypeSlot(slot: slot ?? this.slot, type: type ?? this.type);

  @override
  List<Object?> get props => [slot, type];
}
