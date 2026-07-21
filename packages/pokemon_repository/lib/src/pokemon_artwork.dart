/// Template for a Pokémon's official artwork, keyed by national dex number.
const _artworkUrlTemplate =
    'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/'
    'pokemon/other/official-artwork/{number}.png';

/// Builds the official artwork URL for a dex [number].
///
/// The URL is deterministic from the number, so callers can render a Pokémon's
/// artwork before its full detail has loaded (e.g. to keep a Hero transition
/// seamless).
String pokemonArtworkUrl(int number) =>
    _artworkUrlTemplate.replaceFirst('{number}', '$number');
