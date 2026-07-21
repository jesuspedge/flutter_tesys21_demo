# pokemon_api_client

The **data layer**: a thin, pure Dart client over the
[PokeAPI](https://pokeapi.co) v2.

Its only job is issuing HTTP requests and decoding responses into typed models.
It holds no business logic — no sorting, filtering, or pagination beyond the raw
`limit`/`offset` the API itself exposes.

## Public API

```dart
final client = PokemonApiClient();

await client.getPokemonList(limit: 20, offset: 0);  // PokemonListResponse
await client.getPokemonDetail('25');                // PokemonDetail
await client.getPokemonSpecies('pikachu');          // PokemonSpecies
```

The base URL (`https://pokeapi.co/api/v2`) is built into the default `Dio`
instance. A custom one can be injected for tests or to add interceptors:

```dart
PokemonApiClient(dio: myDio);
```

### Exceptions

Every `DioException` is mapped at the boundary, so callers never handle a Dio
type:

| Exception | Thrown when |
|---|---|
| `PokemonApiException` | Non-success status, or a malformed/empty payload. Carries `message` and an optional `statusCode`. |
| `NetworkException` | Connectivity failure before a response arrives — timeouts, connection errors, cancellation. Carries the underlying `cause`. |

## Dependency rule

Pure Dart — **no Flutter**. It may depend on `dio`, `json_annotation`, and
`equatable`, and nothing from this repo. It must never import
`pokemon_repository` or the app: the dependency points the other way.

## Code generation

The models use `json_serializable`; `build.yaml` configures `explicit_to_json`
and no field renaming, and unknown keys in API responses are ignored rather than
throwing. The generated `*.g.dart` files are committed — see the note in the
root [README](../../README.md#a-note-on-generated-files) explaining why that is
a deliberate exception here. To regenerate:

```sh
dart run build_runner build --delete-conflicting-outputs
```

## Tests

```sh
dart test
```

28 tests: model serialization round-trips and the client's request/error
mapping, against a mocked `Dio`.
