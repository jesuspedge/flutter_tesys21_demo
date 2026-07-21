import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pokemon_api_client/src/models/named_api_resource.dart';

part 'flavor_text_entry.g.dart';

/// {@template flavor_text_entry}
/// A single localized flavor-text (Pokédex description) entry.
///
/// The game `version` the entry comes from is not modelled; consumers select by
/// language only.
/// {@endtemplate}
@JsonSerializable(explicitToJson: true)
class FlavorTextEntry extends Equatable {
  /// {@macro flavor_text_entry}
  const FlavorTextEntry({required this.flavorText, required this.language});

  /// Creates a [FlavorTextEntry] from JSON.
  factory FlavorTextEntry.fromJson(Map<String, dynamic> json) =>
      _$FlavorTextEntryFromJson(json);

  /// The raw description text (may contain control characters like `\n`/`\f`).
  @JsonKey(name: 'flavor_text')
  final String flavorText;

  /// The language of this entry (use `language.name`, e.g. `en`).
  final NamedApiResource language;

  /// Converts this [FlavorTextEntry] to JSON.
  Map<String, dynamic> toJson() => _$FlavorTextEntryToJson(this);

  /// Creates a copy of this [FlavorTextEntry] with the given fields replaced.
  FlavorTextEntry copyWith({String? flavorText, NamedApiResource? language}) =>
      FlavorTextEntry(
        flavorText: flavorText ?? this.flavorText,
        language: language ?? this.language,
      );

  @override
  List<Object?> get props => [flavorText, language];
}
