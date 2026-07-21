# app_core

Framework-agnostic building blocks shared by every layer: small, well-tested
Dart extensions that would otherwise be re-implemented in each package.

## Public API

| Extension | Member | Example |
|---|---|---|
| `IntX` | `padZeros([width = 3])` | `6.padZeros()` → `006` |
| `StringX` | `capitalized` | `pikachu` → `Pikachu` |
| | `titleCased` | `mega-charizard-x` → `Mega Charizard X` |
| | `digitsOnly` | `#0025` → `25` (digits only, leading zeros stripped) |
| `IterableX<T>` | `firstElementWhereOrNull(test)` | `[1, 2, 3].firstElementWhereOrNull((e) => e.isEven)` → `2` |

## Dependency rule

**Pure Dart — no Flutter, ever.** That constraint is the whole point: because
this package never touches `dart:ui`, the domain layer
(`pokemon_repository`, which runs under `dart test`) can depend on it just as
freely as the Flutter app does. Adding a Flutter dependency here would break
that and force the domain tests onto the Flutter test runner.

Its only external dependency is `collection`.

## Tests

```sh
dart test
```

15 tests covering every extension member and its edge cases: empty strings,
values already wider than the pad width, strings with no digits, and all-zero
digit strings.
