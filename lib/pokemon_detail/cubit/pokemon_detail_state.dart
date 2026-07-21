part of 'pokemon_detail_cubit.dart';

/// Lifecycle status of the Pokémon detail screen.
enum PokemonDetailStatus {
  /// Nothing has been requested yet.
  initial,

  /// A Pokémon is loading.
  loading,

  /// The Pokémon is available.
  success,

  /// The last load failed.
  failure,
}

/// {@template pokemon_detail_state}
/// State for [PokemonDetailCubit].
/// {@endtemplate}
class PokemonDetailState extends Equatable {
  /// {@macro pokemon_detail_state}
  const PokemonDetailState({
    required this.number,
    this.status = PokemonDetailStatus.initial,
    this.pokemon,
    this.maxNumber,
    this.errorMessage,
  });

  /// The current lifecycle status.
  final PokemonDetailStatus status;

  /// The dex number currently being shown or loaded.
  final int number;

  /// The loaded Pokémon, kept across loading transitions so arrow navigation
  /// can retain the previous content until the next one arrives.
  final Pokemon? pokemon;

  /// The highest dex number available, used to bound the "next" arrow. `null`
  /// until first resolved (the arrow stays enabled meanwhile).
  final int? maxNumber;

  /// A message describing the last failure, if any.
  final String? errorMessage;

  /// Whether arrow navigation is currently available: a Pokémon is on screen
  /// and no load is in flight.
  bool get canNavigate =>
      pokemon != null && status != PokemonDetailStatus.loading;

  /// Whether there is a previous Pokémon to navigate to.
  bool get canGoPrevious => number > 1;

  /// Whether there is a next Pokémon to navigate to.
  bool get canGoNext => maxNumber == null || number < maxNumber!;

  /// Creates a copy of this state with the given fields replaced.
  ///
  /// [pokemon] and [maxNumber] are coalesced (they are only ever set, never
  /// cleared). [errorMessage] is passed through as-is so it clears on a new
  /// load or a success.
  PokemonDetailState copyWith({
    PokemonDetailStatus? status,
    int? number,
    Pokemon? pokemon,
    int? maxNumber,
    String? errorMessage,
  }) {
    return PokemonDetailState(
      status: status ?? this.status,
      number: number ?? this.number,
      pokemon: pokemon ?? this.pokemon,
      maxNumber: maxNumber ?? this.maxNumber,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, number, pokemon, maxNumber, errorMessage];
}
