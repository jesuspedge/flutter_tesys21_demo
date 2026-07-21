import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pokemon_repository/pokemon_repository.dart';

part 'pokemon_detail_state.dart';

/// {@template pokemon_detail_cubit}
/// Loads a single [Pokemon] by its dex number and lets the user step to the
/// previous/next Pokémon in place.
///
/// Uses the enum-status state pattern (like the list feature) so the currently
/// shown [PokemonDetailState.pokemon] and the [PokemonDetailState.maxNumber]
/// bound survive loading transitions.
/// {@endtemplate}
class PokemonDetailCubit extends Cubit<PokemonDetailState> {
  /// {@macro pokemon_detail_cubit}
  PokemonDetailCubit({
    required this._pokemonRepository,
    required int number,
  }) : super(PokemonDetailState(number: number));

  final PokemonRepository _pokemonRepository;

  /// Loads the Pokémon for the current [PokemonDetailState.number].
  Future<void> load() => _loadNumber(state.number);

  /// Re-loads the current number after a failure.
  Future<void> retry() => _loadNumber(state.number);

  /// Loads the next Pokémon by dex number, if there is one.
  Future<void> next() async {
    if (!state.canGoNext) return;
    await _loadNumber(state.number + 1);
  }

  /// Loads the previous Pokémon by dex number, if there is one.
  Future<void> previous() async {
    if (!state.canGoPrevious) return;
    await _loadNumber(state.number - 1);
  }

  Future<void> _loadNumber(int number) async {
    emit(
      state.copyWith(
        status: PokemonDetailStatus.loading,
        number: number,
      ),
    );
    try {
      // The detail and the dex bound are independent, so start the bound fetch
      // without awaiting it
      final maxNumberFuture = state.maxNumber != null
          ? Future.value(state.maxNumber)
          : _loadMaxNumber();

      final pokemon = await _pokemonRepository.getPokemon(number);
      final maxNumber = await maxNumberFuture;

      emit(
        state.copyWith(
          status: PokemonDetailStatus.success,
          pokemon: pokemon,
          maxNumber: maxNumber,
        ),
      );
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        state.copyWith(
          status: PokemonDetailStatus.failure,
          errorMessage: _messageFor(error),
        ),
      );
    }
  }

  /// Fetches the upper dex bound once. Returns `null` (leaving the next arrow
  /// enabled) if the index cannot be read, so a bound failure never blocks the
  /// detail that already loaded.
  Future<int?> _loadMaxNumber() async {
    try {
      final page = await _pokemonRepository.getPokemonSummaries(pageSize: 1);
      return page.totalCount;
    } on Exception catch (_) {
      return null;
    }
  }

  String _messageFor(Object error) =>
      error is PokemonRepositoryException ? error.message : '$error';
}
