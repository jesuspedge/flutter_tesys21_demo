import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'named_api_resource.g.dart';

/// {@template named_api_resource}
/// A reference to another PokeAPI resource, identified by [name].
///
/// Used throughout the API for types, stats, moves, and languages. The
/// accompanying `url` is intentionally not modelled: nothing in this project
/// follows it, and a single detail response carries well over a hundred of
/// these references.
/// {@endtemplate}
@JsonSerializable()
class NamedApiResource extends Equatable {
  /// {@macro named_api_resource}
  const NamedApiResource({required this.name});

  /// Creates a [NamedApiResource] from JSON.
  factory NamedApiResource.fromJson(Map<String, dynamic> json) =>
      _$NamedApiResourceFromJson(json);

  /// The resource name (e.g. `grass`, `hp`, `vine-whip`).
  final String name;

  /// Converts this [NamedApiResource] to JSON.
  Map<String, dynamic> toJson() => _$NamedApiResourceToJson(this);

  /// Creates a copy of this [NamedApiResource] with the given fields replaced.
  NamedApiResource copyWith({String? name}) =>
      NamedApiResource(name: name ?? this.name);

  @override
  List<Object?> get props => [name];
}
