part of 'pokemon_list_bloc.dart';

/// Events for [PokemonListBloc].
sealed class PokemonListEvent extends Equatable {
  const PokemonListEvent();

  @override
  List<Object?> get props => [];
}

/// Requests the initial page of Pokémon.
final class PokemonListStarted extends PokemonListEvent {
  /// {@macro pokemon_list_started}
  const PokemonListStarted();
}

/// Requests the next page for infinite scroll.
final class PokemonListNextPageRequested extends PokemonListEvent {
  /// {@macro pokemon_list_next_page_requested}
  const PokemonListNextPageRequested();
}

/// The search query changed; the list reloads from page 0 (debounced).
final class PokemonListSearchChanged extends PokemonListEvent {
  /// {@macro pokemon_list_search_changed}
  const PokemonListSearchChanged(this.query);

  /// The raw text entered in the search field.
  final String query;

  @override
  List<Object?> get props => [query];
}

/// The sort order changed; the list reloads from page 0.
final class PokemonListSortChanged extends PokemonListEvent {
  /// {@macro pokemon_list_sort_changed}
  const PokemonListSortChanged(this.sort);

  /// The newly selected sort order.
  final PokemonSort sort;

  @override
  List<Object?> get props => [sort];
}
