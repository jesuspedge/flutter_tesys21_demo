/// {@template pokemon_type}
/// A Pokémon's elemental type.
///
/// Each value carries its brand color as a 32-bit ARGB token, so presentation
/// layers need no parallel name → color lookup table. The token is a plain
/// `int` rather than a `Color` to keep this package framework-free; the app
/// wraps it (see `PokemonTypeX.color`).
///
/// Enum member names match the API's type names exactly, which is what
/// [fromName] relies on.
/// {@endtemplate}
enum PokemonType {
  /// The Normal type.
  normal(0xFFA8A77A),

  /// The Fire type.
  fire(0xFFEE8130),

  /// The Water type.
  water(0xFF6390F0),

  /// The Electric type.
  electric(0xFFF7D02C),

  /// The Grass type.
  grass(0xFF7AC74C),

  /// The Ice type.
  ice(0xFF96D9D6),

  /// The Fighting type.
  fighting(0xFFC22E28),

  /// The Poison type.
  poison(0xFFA33EA1),

  /// The Ground type.
  ground(0xFFE2BF65),

  /// The Flying type.
  flying(0xFFA98FF3),

  /// The Psychic type.
  psychic(0xFFF95587),

  /// The Bug type.
  bug(0xFFA6B91A),

  /// The Rock type.
  rock(0xFFB6A136),

  /// The Ghost type.
  ghost(0xFF735797),

  /// The Dragon type.
  dragon(0xFF6F35FC),

  /// The Dark type.
  dark(0xFF705746),

  /// The Steel type.
  steel(0xFFB7B7CE),

  /// The Fairy type.
  fairy(0xFFD685AD),

  /// The API's own `unknown` type, and the fallback for any name this enum
  /// does not cover (a newly introduced type, for instance).
  unknown(0xFF8A8A8A);

  /// {@macro pokemon_type}
  const PokemonType(this.hexColor);

  /// The type's brand color, as a 32-bit ARGB value.
  final int hexColor;

  /// Resolves an API type name (e.g. `fire`), falling back to [unknown].
  static PokemonType fromName(String name) =>
      _byName[name.toLowerCase()] ?? unknown;

  static final Map<String, PokemonType> _byName = values.asNameMap();
}
