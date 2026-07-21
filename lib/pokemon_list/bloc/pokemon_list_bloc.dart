import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

part 'pokemon_list_event.dart';
part 'pokemon_list_state.dart';

/// The number of summaries requested per page.
const _pageSize = 30;

/// Debounce applied to search input so we do not query on every keystroke.
const _searchDebounce = Duration(milliseconds: 300);

/// {@template pokemon_list_bloc}
/// Manages the paginated, searchable, sortable list of Pokémon summaries.
///
/// Uses the enum-status state pattern because pagination must keep the
/// accumulated [PokemonListState.pokemons], the active [PokemonSort], and the
/// current query alive across status transitions.
/// {@endtemplate}
class PokemonListBloc extends Bloc<PokemonListEvent, PokemonListState> {
  /// {@macro pokemon_list_bloc}
  PokemonListBloc({required this._pokemonRepository})
    : super(const PokemonListState()) {
    on<PokemonListStarted>(_onStarted);
    on<PokemonListNextPageRequested>(
      _onNextPageRequested,
      transformer: droppable(),
    );
    on<PokemonListSearchChanged>(_onSearchChanged, transformer: restartable());
    on<PokemonListSortChanged>(_onSortChanged, transformer: restartable());
  }

  final PokemonRepository _pokemonRepository;

  Future<void> _onStarted(
    PokemonListStarted event,
    Emitter<PokemonListState> emit,
  ) async => _loadFirstPage(emit, sort: state.sort, query: state.query);

  Future<void> _onSearchChanged(
    PokemonListSearchChanged event,
    Emitter<PokemonListState> emit,
  ) async {
    // `restartable()` cancels the previous handler, so this delay debounces:
    // rapid keystrokes never reach the repository.
    await Future<void>.delayed(_searchDebounce);
    emit(state.copyWith(query: event.query));
    await _loadFirstPage(emit, sort: state.sort, query: event.query);
  }

  Future<void> _onSortChanged(
    PokemonListSortChanged event,
    Emitter<PokemonListState> emit,
  ) async {
    emit(state.copyWith(sort: event.sort));
    await _loadFirstPage(emit, sort: event.sort, query: state.query);
  }

  Future<void> _onNextPageRequested(
    PokemonListNextPageRequested event,
    Emitter<PokemonListState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore) return;

    emit(state.copyWith(isLoadingMore: true));

    final nextPage = state.page + 1;

    try {
      final result = await _pokemonRepository.getPokemonSummaries(
        sort: state.sort,
        query: state.query,
        page: nextPage,
        pageSize: _pageSize,
      );
      emit(
        state.copyWith(
          status: PokemonListStatus.success,
          pokemons: [...state.pokemons, ...result.items],
          page: nextPage,
          hasMore: result.hasMore,
          isLoadingMore: false,
        ),
      );
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        state.copyWith(
          status: PokemonListStatus.failure,
          isLoadingMore: false,
          errorMessage: _messageFor(error),
        ),
      );
    }
  }

  /// Loads page 0 for the given [sort]/[query], replacing the current list.
  Future<void> _loadFirstPage(
    Emitter<PokemonListState> emit, {
    required PokemonSort sort,
    required String query,
  }) async {
    emit(state.copyWith(status: PokemonListStatus.loading));

    try {
      final result = await _pokemonRepository.getPokemonSummaries(
        sort: sort,
        query: query,
        pageSize: _pageSize,
      );

      emit(
        state.copyWith(
          status: PokemonListStatus.success,
          pokemons: result.items,
          page: 0,
          hasMore: result.hasMore,
          isLoadingMore: false,
        ),
      );
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        state.copyWith(
          status: PokemonListStatus.failure,
          isLoadingMore: false,
          errorMessage: _messageFor(error),
        ),
      );
    }
  }

  String _messageFor(Object error) =>
      error is PokemonRepositoryException ? error.message : '$error';
}
