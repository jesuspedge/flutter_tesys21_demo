import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokemon_api_client/pokemon_api_client.dart';
import 'package:test/test.dart';

class _MockDio extends Mock implements Dio {}

Response<Map<String, dynamic>> _okResponse(
  String path,
  Map<String, dynamic>? data,
) =>
    Response<Map<String, dynamic>>(
      data: data,
      statusCode: 200,
      requestOptions: RequestOptions(path: path),
    );

DioException _dioError(String path, DioExceptionType type, {int? status}) =>
    DioException(
      requestOptions: RequestOptions(path: path),
      type: type,
      response: status == null
          ? null
          : Response<dynamic>(
              statusCode: status,
              requestOptions: RequestOptions(path: path),
            ),
    );

void main() {
  group('PokemonApiClient', () {
    late Dio dio;
    late PokemonApiClient client;

    setUp(() {
      dio = _MockDio();
      client = PokemonApiClient(dio: dio);
    });

    test('can be constructed without an injected Dio', () {
      expect(PokemonApiClient(), isNotNull);
    });

    group('getPokemonList', () {
      test('returns a parsed response and passes limit/offset', () async {
        when(
          () => dio.get<Map<String, dynamic>>(
            any(),
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenAnswer(
          (_) async => _okResponse('/pokemon', {
            'count': 2,
            'next': null,
            'previous': null,
            'results': [
              {'name': 'bulbasaur', 'url': 'https://x/pokemon/1/'},
            ],
          }),
        );

        final result = await client.getPokemonList(limit: 5, offset: 10);

        expect(result.results.single.name, 'bulbasaur');
        verify(
          () => dio.get<Map<String, dynamic>>(
            '/pokemon',
            queryParameters: {'limit': 5, 'offset': 10},
          ),
        ).called(1);
      });

      test('throws PokemonApiException on null body', () {
        when(
          () => dio.get<Map<String, dynamic>>(
            any(),
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenAnswer((_) async => _okResponse('/pokemon', null));

        expect(
          client.getPokemonList,
          throwsA(isA<PokemonApiException>()),
        );
      });

      test('throws PokemonApiException on bad response', () {
        when(
          () => dio.get<Map<String, dynamic>>(
            any(),
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenThrow(
          _dioError('/pokemon', DioExceptionType.badResponse, status: 500),
        );

        expect(
          client.getPokemonList,
          throwsA(
            isA<PokemonApiException>()
                .having((e) => e.statusCode, 'statusCode', 500),
          ),
        );
      });

      test('throws NetworkException on connection error', () {
        when(
          () => dio.get<Map<String, dynamic>>(
            any(),
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenThrow(_dioError('/pokemon', DioExceptionType.connectionError));

        expect(client.getPokemonList, throwsA(isA<NetworkException>()));
      });
    });

    group('getPokemonDetail', () {
      test('returns a parsed detail', () async {
        when(() => dio.get<Map<String, dynamic>>(any())).thenAnswer(
          (_) async => _okResponse('/pokemon/6', {
            'id': 6,
            'name': 'charizard',
            'height': 17,
            'weight': 905,
            'types': const <dynamic>[],
            'stats': const <dynamic>[],
            'moves': const <dynamic>[],
          }),
        );

        final detail = await client.getPokemonDetail('6');

        expect(detail.name, 'charizard');
        verify(() => dio.get<Map<String, dynamic>>('/pokemon/6')).called(1);
      });

      test('throws PokemonApiException on null body', () {
        when(() => dio.get<Map<String, dynamic>>(any()))
            .thenAnswer((_) async => _okResponse('/pokemon/6', null));

        expect(
          () => client.getPokemonDetail('6'),
          throwsA(isA<PokemonApiException>()),
        );
      });

      test('throws NetworkException on timeout', () {
        when(() => dio.get<Map<String, dynamic>>(any()))
            .thenThrow(_dioError('/pokemon/6', DioExceptionType.receiveTimeout));

        expect(
          () => client.getPokemonDetail('6'),
          throwsA(isA<NetworkException>()),
        );
      });

      test('throws PokemonApiException on unknown dio error', () {
        when(() => dio.get<Map<String, dynamic>>(any()))
            .thenThrow(_dioError('/pokemon/6', DioExceptionType.unknown));

        expect(
          () => client.getPokemonDetail('6'),
          throwsA(isA<PokemonApiException>()),
        );
      });
    });

    group('getPokemonSpecies', () {
      test('returns a parsed species', () async {
        when(() => dio.get<Map<String, dynamic>>(any())).thenAnswer(
          (_) async => _okResponse('/pokemon-species/6', {
            'id': 6,
            'name': 'charizard',
            'flavor_text_entries': [
              {
                'flavor_text': 'Spits fire.',
                'language': {'name': 'en'},
              },
            ],
          }),
        );

        final species = await client.getPokemonSpecies('6');

        expect(species.flavorTextEntries.single.flavorText, 'Spits fire.');
        verify(
          () => dio.get<Map<String, dynamic>>('/pokemon-species/6'),
        ).called(1);
      });

      test('throws PokemonApiException on null body', () {
        when(() => dio.get<Map<String, dynamic>>(any()))
            .thenAnswer((_) async => _okResponse('/pokemon-species/6', null));

        expect(
          () => client.getPokemonSpecies('6'),
          throwsA(isA<PokemonApiException>()),
        );
      });

      test('throws NetworkException on cancel', () {
        when(() => dio.get<Map<String, dynamic>>(any()))
            .thenThrow(_dioError('/pokemon-species/6', DioExceptionType.cancel));

        expect(
          () => client.getPokemonSpecies('6'),
          throwsA(isA<NetworkException>()),
        );
      });
    });

    group('exceptions', () {
      test('PokemonApiException.toString includes status code', () {
        expect(
          const PokemonApiException('boom', statusCode: 404).toString(),
          contains('404'),
        );
      });

      test('NetworkException.toString includes message', () {
        expect(
          const NetworkException('offline').toString(),
          contains('offline'),
        );
      });
    });
  });
}
