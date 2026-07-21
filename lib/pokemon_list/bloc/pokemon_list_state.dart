part of 'pokemon_list_bloc.dart';

/// Lifecycle status of the Pokémon list.
enum PokemonListStatus {
  /// Nothing has been requested yet.
  initial,

  /// The first page (or a re-query) is loading.
  loading,

  /// Data is available.
  success,

  /// The last operation failed.
  failure,
}

/// {@template pokemon_list_state}
/// State for [PokemonListBloc].
/// {@endtemplate}
class PokemonListState extends Equatable {
  /// {@macro pokemon_list_state}
  const PokemonListState({
    this.status = PokemonListStatus.initial,
    this.pokemons = const [],
    this.sort = PokemonSort.number,
    this.query = '',
    this.page = 0,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  /// The current lifecycle status.
  final PokemonListStatus status;

  /// The accumulated summaries across all loaded pages.
  final List<PokemonSummary> pokemons;

  /// The active sort order.
  final PokemonSort sort;

  /// The active search query.
  final String query;

  /// The index of the most recently loaded page.
  final int page;

  /// Whether another page can be loaded.
  final bool hasMore;

  /// Whether a subsequent page is currently being appended.
  final bool isLoadingMore;

  /// A message describing the last failure, if any.
  final String? errorMessage;

  /// Creates a copy of this state with the given fields replaced.
  ///
  /// [errorMessage] is passed through as-is (not coalesced) so it can be
  /// cleared by passing `null`.
  PokemonListState copyWith({
    PokemonListStatus? status,
    List<PokemonSummary>? pokemons,
    PokemonSort? sort,
    String? query,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return PokemonListState(
      status: status ?? this.status,
      pokemons: pokemons ?? this.pokemons,
      sort: sort ?? this.sort,
      query: query ?? this.query,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        pokemons,
        sort,
        query,
        page,
        hasMore,
        isLoadingMore,
        errorMessage,
      ];
}
