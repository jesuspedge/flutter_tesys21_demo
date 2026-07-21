# pokemon_repository

The **domain layer**: the product boundary for Pokémon data. It composes a
`PokemonApiClient`, owns the business rules of the Pokédex, and exposes domain
models that carry no trace of the API's shape.

## Public API

```dart
final repository = PokemonRepository(apiClient: PokemonApiClient());

await repository.getPokemonSummaries(
  sort: PokemonSort.name,
  query: 'char',
  page: 0,
  pageSize: 30,
);                                  // PokemonPage
await repository.getPokemon(25);    // Pokemon

pokemonArtworkUrl(25);              // official artwork URL, derived from the number
```

### Domain models

| Model | What it is |
|---|---|
| `Pokemon` | A fully loaded Pokémon: types, stats, description, metric height/weight, moves |
| `PokemonSummary` | A list entry: number, name, artwork URL |
| `PokemonPage` | A page of summaries plus whether more remain |
| `PokemonStat` | One base stat |
| `PokemonType` | The 18 Pokémon types, as an enum |
| `PokemonSort` | Sort order: by number or by name |

Failures surface as `PokemonRepositoryException`, so callers never see a data
layer exception type.

## Business rules it owns

- **Full-index caching.** The PokeAPI list endpoint supports neither search nor
  sort, so the repository fetches the complete name/number index once (~12 KB
  gzipped), caches it, and then searches, sorts, and paginates in memory.
  `getPokemonSummaries` is intent-based, so a server-side implementation could
  replace this without changing callers.
- **Alternate forms excluded.** Ids ≥ 10000 are megas and regional variants, not
  national dex numbers; they are filtered out so the rest of the app can treat
  a Pokémon's number as its dex number.
- **Boundary trimming.** Composes the detail and species endpoints into one
  `Pokemon`: converts hectograms/decimetres to kg/m, keeps only `en`/`es` flavor
  text, tidies its whitespace, and drops all but 3 moves.
- **Query flexibility.** `query` matches a name substring **or** a number, in
  any of the forms `6`, `006`, `#006`.

## Dependency rule

Pure Dart — **no Flutter**. It depends on `pokemon_api_client` and `app_core`
only. It must never import `app_ui` or anything from the app: the UI depends on
this package, not the other way around.

## Tests

```sh
dart test
```

38 tests, run against a mocked `PokemonApiClient` so every business rule above
is verified without a network call.
