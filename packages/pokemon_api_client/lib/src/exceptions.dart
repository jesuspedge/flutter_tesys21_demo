/// {@template pokemon_api_exception}
/// Exception thrown when a `PokemonApiClient` request fails with a non-success
/// response or an unexpected/malformed payload.
/// {@endtemplate}
class PokemonApiException implements Exception {
  /// {@macro pokemon_api_exception}
  const PokemonApiException(this.message, {this.statusCode});

  /// A human-readable description of what went wrong.
  final String message;

  /// The HTTP status code that triggered the failure, if any.
  final int? statusCode;

  @override
  String toString() => 'PokemonApiException: $message'
      '${statusCode != null ? ' (status: $statusCode)' : ''}';
}

/// {@template network_exception}
/// Exception thrown when a network connectivity error occurs before a response
/// is received (timeouts, connection failures, cancellations).
/// {@endtemplate}
class NetworkException implements Exception {
  /// {@macro network_exception}
  const NetworkException(this.message, {this.cause});

  /// A human-readable description of the connectivity failure.
  final String message;

  /// The underlying error that caused this exception, if any.
  final Object? cause;

  @override
  String toString() => 'NetworkException: $message';
}
