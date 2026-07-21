// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pokemon_type_slot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PokemonTypeSlot _$PokemonTypeSlotFromJson(Map<String, dynamic> json) =>
    PokemonTypeSlot(
      slot: (json['slot'] as num).toInt(),
      type: NamedApiResource.fromJson(json['type'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PokemonTypeSlotToJson(PokemonTypeSlot instance) =>
    <String, dynamic>{'slot': instance.slot, 'type': instance.type.toJson()};
