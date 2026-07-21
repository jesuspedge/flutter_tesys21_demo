import 'package:dio/dio.dart';
import 'package:pokemon_api_client/src/exceptions.dart';
import 'package:pokemon_api_client/src/models/models.dart';

/// The default base URL for the PokeAPI (v2).
const _defaultBaseUrl = 'https://pokeapi.co/api/v2';

/// {@template pokemon_api_client}
/// A thin client over the [PokeAPI](https://pokeapi.co).
///
/// Responsible only for issuing HTTP requests and decoding responses into
/// typed models. It contains no business logic (no sorting, filtering, or
/// pagination beyond the raw `limit`/`offset` parameters the API exposes).
/// {@endtemplate}
class PokemonApiClient {
  /// {@macro pokemon_api_client}
  ///
  /// A custom [Dio] instance may be injected for testing or to configure
  /// interceptors; otherwise a default instance targeting the PokeAPI is used.
  PokemonApiClient({Dio? dio})
      : _dio = dio ?? Dio(BaseOptions(baseUrl: _defaultBaseUrl));

  final Dio _dio;

  /// Fetches a page of Pokémon.
  ///
  /// [limit] is the maximum number of entries to return and [offset] is the
  /// starting index. Results are ordered by national dex number.
  ///
  /// Throws:
  /// * [PokemonApiException] if the request returns a non-success status or a
  ///   malformed/empty payload.
  /// * [NetworkException] if a connectivity error occurs.
  Future<PokemonListResponse> getPokemonList({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/pokemon',
        queryParameters: {'limit': limit, 'offset': offset},
      );
      final data = response.data;
      if (data == null) {
        throw const PokemonApiException('Empty response for pokemon list');
      }
      return PokemonListResponse.fromJson(data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Fetches the detail for a single Pokémon identified by [idOrName].
  ///
  /// Throws:
  /// * [PokemonApiException] if the request returns a non-success status or a
  ///   malformed/empty payload.
  /// * [NetworkException] if a connectivity error occurs.
  Future<PokemonDetail> getPokemonDetail(String idOrName) async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/pokemon/$idOrName');
      final data = response.data;
      if (data == null) {
        throw PokemonApiException('Empty response for pokemon $idOrName');
      }
      return PokemonDetail.fromJson(data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Fetches the species record for a Pokémon identified by [idOrName].
  ///
  /// The species record carries the Pokédex flavor-text (description).
  ///
  /// Throws:
  /// * [PokemonApiException] if the request returns a non-success status or a
  ///   malformed/empty payload.
  /// * [NetworkException] if a connectivity error occurs.
  Future<PokemonSpecies> getPokemonSpecies(String idOrName) async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/pokemon-species/$idOrName');
      final data = response.data;
      if (data == null) {
        throw PokemonApiException('Empty response for species $idOrName');
      }
      return PokemonSpecies.fromJson(data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Translates a [DioException] into a client-level exception.
  Exception _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.cancel:
        return NetworkException('Network error: ${e.message}', cause: e);
      case DioExceptionType.badResponse:
        return PokemonApiException(
          'Request to ${e.requestOptions.path} failed',
          statusCode: e.response?.statusCode,
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return PokemonApiException('Unexpected error: ${e.message}');
    }
  }
}
