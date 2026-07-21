/// {@template pokemon_repository_exception}
/// Exception thrown when a `PokemonRepository` operation fails.
///
/// Wraps lower-level data-layer failures so callers depend only on the domain.
/// {@endtemplate}
class PokemonRepositoryException implements Exception {
  /// {@macro pokemon_repository_exception}
  const PokemonRepositoryException(this.message, {this.cause});

  /// A human-readable description of what went wrong.
  final String message;

  /// The underlying error that caused this exception, if any.
  final Object? cause;

  @override
  String toString() => 'PokemonRepositoryException: $message'
      '${cause != null ? ' (cause: $cause)' : ''}';
}
