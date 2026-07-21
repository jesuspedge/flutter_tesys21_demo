import 'package:app_core/app_core.dart';
// The data layer also exports a `PokemonStat`; hide it so the domain model of
// the same name is unambiguous. Data-layer stats are only used via inference.
import 'package:pokemon_api_client/pokemon_api_client.dart' hide PokemonStat;
import 'package:pokemon_repository/src/models/models.dart';
import 'package:pokemon_repository/src/pokemon_artwork.dart';
import 'package:pokemon_repository/src/pokemon_repository_exception.dart';

/// A generous upper bound used to fetch the full Pokémon index in one call.
const _fullIndexLimit = 100000;

/// PokeAPI assigns ids >= 10000 to alternate forms (megas, regional variants)
/// rather than national dex numbers, so those entries are excluded from the
/// index: the rest of the app treats a Pokémon's number as its dex number
/// (routing, artwork urls, and prev/next stepping all assume 1..1025).
const _altFormNumberStart = 10000;

/// The UI surfaces only a few representative moves, so the rest of the ~100
/// entries a detail response carries are dropped at the boundary.
const _maxMoves = 3;

/// The languages the app renders. Flavor text in any other language is
/// discarded rather than mapped.
const _supportedLanguages = {'en', 'es'};

/// {@template pokemon_repository}
/// The product boundary for Pokémon data.
///
/// Composes a [PokemonApiClient] and owns the business rules for the Pokédex:
///
/// - **Listing:** the PokeAPI list endpoint offers no server-side sorting or
///   searching, so this repository fetches the full name/number index once,
///   caches it, and then searches, sorts, and paginates in memory. The full
///   index is cheap — ~12 KB gzipped, served from CDN cache — which is less
///   than a single detail request, so fetching it once beats ~45 paged round
///   trips that could not support search or sort anyway. The index is limited
///   to the base national dex (see [_altFormNumberStart]). The public
///   [getPokemonSummaries] API is intent-based, so a future server-side
///   implementation can be swapped in without changing callers.
/// - **Detail:** composes the detail and species endpoints into a single
///   [Pokemon], converting units to metric, cleaning the descriptions for the
///   languages the app renders (see [_supportedLanguages]), and dropping the
///   bulk of the moves list (see [_maxMoves]).
/// {@endtemplate}
class PokemonRepository {
  /// {@macro pokemon_repository}
  ///
  /// The named argument is `apiClient` (the private field name is exposed
  /// without its underscore prefix).
  PokemonRepository({required this._apiClient});

  final PokemonApiClient _apiClient;

  /// The cached full index of summaries (natural, number-ascending order).
  List<PokemonSummary>? _indexCache;

  /// Returns a page of [PokemonSummary]s.
  ///
  /// The full index is fetched from the API on first use and cached; subsequent
  /// calls reuse it. [query] filters by name substring **or** number match
  /// (e.g. `"char"`, `"6"`, `"006"`, `"#006"`). [sort] controls ordering.
  /// [page] is zero-based and [pageSize] is the number of items per page.
  ///
  /// Throws:
  /// * [PokemonRepositoryException] if the index cannot be fetched.
  /// * [ArgumentError] if [page] is negative or [pageSize] is not positive.
  Future<PokemonPage> getPokemonSummaries({
    PokemonSort sort = PokemonSort.number,
    String? query,
    int page = 0,
    int pageSize = 20,
  }) async {
    if (page < 0) {
      throw ArgumentError.value(page, 'page', 'must be zero or greater');
    }
    if (pageSize <= 0) {
      throw ArgumentError.value(pageSize, 'pageSize', 'must be positive');
    }

    final index = await _loadIndex();

    // Business rule: search by name or number.
    final filtered = _applyQuery(index, query);

    // Business rule: sort by name or number.
    final sorted = _applySort(filtered, sort);

    // Business rule: paginate in memory.
    final start = page * pageSize;
    final items = start >= sorted.length
        ? const <PokemonSummary>[]
        : sorted.sublist(start, (start + pageSize).clamp(0, sorted.length));

    return PokemonPage(
      items: items,
      page: page,
      pageSize: pageSize,
      totalCount: sorted.length,
      hasMore: start + pageSize < sorted.length,
    );
  }

  /// Returns the fully detailed [Pokemon] for the given dex [number].
  ///
  /// Composes the detail and species endpoints, converts height/weight to
  /// metric units, and selects a cleaned description per supported language.
  ///
  /// Throws:
  /// * [PokemonRepositoryException] if either request fails.
  Future<Pokemon> getPokemon(int number) async {
    try {
      final responses = await Future.wait([
        _apiClient.getPokemonDetail('$number'),
        _apiClient.getPokemonSpecies('$number'),
      ]);

      return _mapPokemon(
        responses[0] as PokemonDetail,
        responses[1] as PokemonSpecies,
      );
    } on PokemonApiException catch (e) {
      throw PokemonRepositoryException(
        'Failed to load pokemon $number',
        cause: e,
      );
    } on NetworkException catch (e) {
      throw PokemonRepositoryException(
        'Network error while loading pokemon $number',
        cause: e,
      );
    }
  }

  /// Clears the cached index so the next list call re-fetches it.
  void clearCache() => _indexCache = null;

  /// Lazily loads and caches the full summary index.
  Future<List<PokemonSummary>> _loadIndex() async {
    final cached = _indexCache;
    if (cached != null) return cached;

    try {
      final response = await _apiClient.getPokemonList(limit: _fullIndexLimit);
      final index = response.results
          .map(_mapSummary)
          .whereType<PokemonSummary>()
          .toList();
      return _indexCache = index;
    } on PokemonApiException catch (e) {
      throw PokemonRepositoryException(
        'Failed to load pokemon index',
        cause: e,
      );
    } on NetworkException catch (e) {
      throw PokemonRepositoryException(
        'Network error while loading pokemon index',
        cause: e,
      );
    }
  }

  /// Maps a raw list entry to a [PokemonSummary], deriving number and artwork.
  ///
  /// Returns `null` — skipping the entry rather than surfacing a broken row —
  /// when the number cannot be parsed from the url, or when it identifies an
  /// alternate form rather than a dex entry (see [_altFormNumberStart]).
  PokemonSummary? _mapSummary(PokemonListResult result) {
    final number = _numberFromUrl(result.url);
    if (number == null) return null;
    if (number >= _altFormNumberStart) return null;
    return PokemonSummary(
      number: number,
      name: result.name,
      imageUrl: _artworkUrl(number),
    );
  }

  /// Filters [index] by [query], matching name substrings or the number.
  List<PokemonSummary> _applyQuery(List<PokemonSummary> index, String? query) {
    final trimmed = query?.trim() ?? '';
    if (trimmed.isEmpty) return index;

    final lowerName = trimmed.toLowerCase();
    final digits = trimmed.digitsOnly;

    return index.where((summary) {
      final matchesName = summary.name.toLowerCase().contains(lowerName);
      final matchesNumber =
          digits.isNotEmpty && summary.number.toString().contains(digits);
      return matchesName || matchesNumber;
    }).toList();
  }

  /// Returns a new list of [summaries] ordered according to [sort].
  List<PokemonSummary> _applySort(
    List<PokemonSummary> summaries,
    PokemonSort sort,
  ) {
    final sorted = [...summaries];
    switch (sort) {
      case PokemonSort.number:
        sorted.sort((a, b) => a.number.compareTo(b.number));
      case PokemonSort.name:
        sorted.sort((a, b) => a.name.compareTo(b.name));
    }
    return sorted;
  }

  /// Composes a [PokemonDetail] and [PokemonSpecies] into a [Pokemon].
  Pokemon _mapPokemon(PokemonDetail detail, PokemonSpecies species) {
    return Pokemon(
      number: detail.id,
      name: detail.name,
      imageUrl: _artworkUrl(detail.id),
      types: detail.types
          .map((t) => PokemonType.fromName(t.type.name))
          .toList(),
      // Business rule: dm -> m and hg -> kg.
      heightInMeters: detail.height / 10,
      weightInKilograms: detail.weight / 10,
      // Business rule: keep only the first few moves (see [_maxMoves]).
      moves: detail.moves.take(_maxMoves).map((m) => m.move.name).toList(),
      stats: detail.stats
          .map((s) => PokemonStat(name: s.stat.name, baseValue: s.baseStat))
          .toList(),
      descriptions: _descriptions(species),
    );
  }

  /// Collects the first flavor text per supported language, normalizing the
  /// control characters (`\n`, `\f`) the API embeds in the raw text.
  Map<String, String> _descriptions(PokemonSpecies species) {
    final descriptions = <String, String>{};
    for (final entry in species.flavorTextEntries) {
      final language = entry.language.name;
      if (!_supportedLanguages.contains(language)) continue;
      descriptions.putIfAbsent(
        language,
        () => entry.flavorText.replaceAll(RegExp(r'\s+'), ' ').trim(),
      );
      if (descriptions.length == _supportedLanguages.length) break;
    }
    return descriptions;
  }

  /// Builds the official artwork URL for a dex [number].
  String _artworkUrl(int number) => pokemonArtworkUrl(number);

  /// Extracts the trailing integer segment from a PokeAPI resource [url].
  int? _numberFromUrl(String url) {
    final segments = url.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    return int.tryParse(segments.last);
  }
}
