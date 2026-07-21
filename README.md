**English** · [Español](README.es.md)

# Pokédex

A Flutter Pokédex built on the [PokeAPI](https://pokeapi.co). It ships a
paginated Pokémon list with debounced search and sorting, a detail screen with
base stats, physical attributes and moves, light and dark themes, English and
Spanish localization, and a custom launcher icon and native splash screen.

The code is organized as a layered architecture split across four local
packages, so each layer can be tested in isolation.

---

## Requirements

| | Version |
|---|---|
| Flutter | `3.44.6` (stable) |
| Dart | `3.12.2` |

Every `pubspec.yaml` in the repo declares `sdk: ^3.12.2`, and `.metadata` pins
the Flutter revision the project was created with (`ee80f08b`). Check yours
with `flutter --version`.

## Supported platforms

Only **Android** and **iOS** are configured.

The iOS project is wired for **Swift Package Manager** (it references
`FlutterGeneratedPluginSwiftPackage`), so building for iOS requires the SPM flag
enabled — see [Run it](#run-it).

## Run it

```sh
flutter config --enable-swift-package-manager   # one-time, global — required for iOS
flutter pub get
flutter run
```

`flutter config --enable-swift-package-manager` is a one-time global toggle
(persisted across projects); the iOS project depends on Swift Package Manager to
resolve its plugins. It has no effect on Android, so running it is harmless
either way.

Aside from that, **no code-generation step is required** — see
[A note on generated files](#a-note-on-generated-files) for why.

### Running on a real iOS device

The **simulator** needs no extra setup. For a **physical device**, the repo
ships with an **empty signing team** on purpose, so open
`ios/Runner.xcworkspace` in Xcode and, under **Runner → Signing & Capabilities**,
select your own **Team**. If the placeholder bundle id
`com.example.flutterTesys21Demo` collides with an existing app on your account,
change it too. Signing is already set to **Automatic**, so that is the only step.

## Tests

132 tests across the app and the four packages, all passing:

```sh
flutter test                                      # app          — 43 tests
(cd packages/app_core           && dart test)     # app_core     — 15 tests
(cd packages/pokemon_api_client && dart test)     # api client   — 28 tests
(cd packages/pokemon_repository && dart test)     # repository   — 38 tests
(cd packages/app_ui             && flutter test)  # design system — 8 tests
```

And the linter:

```sh
flutter analyze                                   # 0 issues
```

Note the `dart test` vs `flutter test` split: `app_core`,
`pokemon_api_client` and `pokemon_repository` are **pure Dart** and have no
Flutter dependency, so they run on the plain Dart VM — which is both faster and
a structural guarantee that no UI concern leaked into the domain or data layer.
Only `app_ui` (and the app itself) needs `flutter test`.

Coverage spans model serialization, the API client's error mapping, the
repository's business rules, every bloc/cubit (via `bloc_test`), the
`BlocObserver`, and the main widgets.

## A note on generated files

⚠️ **The `*.g.dart` files are committed to this repository on purpose, and that
is *not* standard practice.**

In a normal team repository, `build_runner` output is treated as a build
artifact: it is gitignored and regenerated in CI before analyze and test. It is
committed here for one reason only, so that you, can clone the repo and run it 
immediately, with no code-generation step and no wall of red squiggles in the 
IDE while `build_runner` warms up. Doing it properly would have meant running 
the generator in two separate places (the root and `packages/pokemon_api_client`),
because the project has no monorepo tool wired up to fan that out.

The generated files are:

- `packages/pokemon_api_client/lib/src/models/*.g.dart` — `json_serializable`
  JSON codecs for the API DTOs.
- `lib/router/app_router.g.dart` — `go_router_builder` type-safe routes.

They are excluded from analysis in `analysis_options.yaml`, so they contribute
no lint noise. To regenerate them:

```sh
dart run build_runner build --delete-conflicting-outputs
(cd packages/pokemon_api_client && dart run build_runner build --delete-conflicting-outputs)
```

The localizations under `lib/l10n/gen/` are handled the conventional way — they
**are** gitignored, because `pubspec.yaml` sets `generate: true`, which makes
`flutter pub get` regenerate them automatically. You can also force it with
`flutter gen-l10n`.

---

## Architecture

Four layers, with dependencies pointing in one direction only. Each layer is
a separate package (or, for the two app-side layers, a separate part of `lib/`),
so an illegal dependency is a compile error rather than a code-review comment.

| Package | Layer | Responsibility | May depend on |
|---|---|---|---|
| [`pokemon_api_client`](packages/pokemon_api_client) | Data | Issues HTTP requests with Dio and decodes responses into typed DTOs. Maps transport failures to `PokemonApiException` / `NetworkException`. Contains **no** business logic. | Dio, `json_annotation` |
| [`pokemon_repository`](packages/pokemon_repository) | Domain | The product boundary. Owns the business rules and translates DTOs into domain models (`Pokemon`, `PokemonSummary`, `PokemonPage`, `PokemonType`, `PokemonSort`). | `pokemon_api_client`, `app_core` |
| `lib/` | Business logic + presentation | Blocs/cubits and widgets. | `pokemon_repository`, `app_ui`, `app_core` |
| [`app_ui`](packages/app_ui) | Design system | Colors, spacing, radii, typography, theme, and *generic* widgets. No product-specific widgets. | Flutter only |
| [`app_core`](packages/app_core) | Shared | Framework-agnostic Dart extensions. Deliberately Flutter-free so the domain layer can use it too. | Dart only |

### Composition root

`lib/app/app.dart` is the **only** file in `lib/` that imports the data layer,
and the only place the dependency graph is wired:

```dart
RepositoryProvider(
  create: (_) => PokemonRepository(apiClient: PokemonApiClient()),
  ...
)
```

Every widget and bloc below it receives the `PokemonRepository` through
`context.read<PokemonRepository>()` and never sees `PokemonApiClient`,
`Dio`, or a single API DTO. Swapping the data source (a different API, a local
cache, a mock) means changing one line in one file.

### State management

| Class | Type | Purpose |
|---|---|---|
| `PokemonListBloc` (`lib/pokemon_list/bloc/`) | Bloc | Paginated, searchable, sortable list |
| `PokemonDetailCubit` (`lib/pokemon_detail/cubit/`) | Cubit | Loads one Pokémon; steps to previous/next in place |
| `AppSettingsCubit` (`lib/app/cubit/`) | Cubit | Theme and locale overrides |

The list is a **Bloc** rather than a Cubit because its inputs are genuinely
discrete events that need different concurrency behavior, expressed with
`bloc_concurrency` transformers:

- `PokemonListSearchChanged` → `restartable()`. Each keystroke cancels the
  in-flight handler, so the 300 ms delay at the top of the handler becomes a
  debounce for free.
- `PokemonListNextPageRequested` → `droppable()`. Scroll events fire far faster
  than a page loads; extra requests are dropped rather than queued, so a fast
  scroll can never fetch the same page twice.

Both features use an enum-status state (`status`, plus the accumulated data)
rather than a sealed/union state, because pagination has to keep the already
loaded Pokémon, the active sort, and the current query alive *across* loading
transitions, the list must stay on screen while the next page loads.

Every bloc and cubit is watched by `AppBlocObserver`
(`lib/app/observer/`), registered from `bootstrap.dart` before `runApp`.
Handlers that fail call `addError(error, stackTrace)` before emitting their
failure state, so the failure both updates the UI *and* reaches the observer,
the seam a crash reporter would plug into. Create/change/transition/close lines
are logged in debug builds only; errors are always logged. `bootstrap` also
installs `FlutterError.onError` and a `runZonedGuarded` handler, so framework
and uncaught async errors land in the same place.

### Routing

`go_router` with `go_router_builder` for type-safe routes
(`lib/router/app_router.dart`):

| Route | Path | Screen |
|---|---|---|
| `PokedexRoute` | `/` | Pokémon list |
| `PokemonDetailRoute` | `/pokemon/:number` | Pokémon detail |

Navigation is typed, so a route parameter can't be misspelled or forgotten:
`PokemonDetailRoute(number: 25).go(context)`.

### Localization and theming

Strings live in ARB files under `lib/l10n/arb/` (`app_en.arb`, `app_es.arb`)
and are reached through a `BuildContext` extension in `lib/l10n/l10n.dart`:

```dart
Text(context.l10n.searchHint)
```

**To add a string:** add the key and an `@key` description to `app_en.arb`,
translate it in `app_es.arb`, then run `flutter pub get` (or `flutter gen-l10n`).

**To add a language:** drop an `app_<code>.arb` next to the others and add the
locale to `supportedLocales`; `flutter_localizations` handles the rest.

Theme and language both **follow the device by default** and can be overridden
in-app from the app bar (`lib/pokemon_list/widgets/app_settings_actions.dart`).
Themes come from `AppTheme.light` / `AppTheme.dark` in `app_ui`, built from the
design tokens rather than from inline colors.

---

## Key design decisions

**The repository fetches the entire Pokémon index once and caches it.**
The PokeAPI list endpoint supports neither search nor sorting — it only takes
`limit` and `offset`. Sorting by name or searching across the whole Pokédex is
therefore impossible with server-side pagination alone. The repository instead
fetches the full name/number index on first use (~12 KB gzipped, CDN-cached,
less than a *single* detail request, and far cheaper than the ~45 paged round
trips the alternative needs), then searches, sorts, and paginates in memory.
`getPokemonSummaries()` is intent-based (`sort`, `query`, `page`, `pageSize`),
so if the API ever grows server-side search, the implementation can change
without touching a single caller.

**Alternate forms are excluded from the index.** PokeAPI assigns ids ≥ 10000 to
megas and regional variants rather than national dex numbers. The rest of the
app treats a Pokémon's number as its dex number (for routing, artwork URLs, and
previous/next stepping) so those entries are filtered out at the repository
boundary instead of leaking a second meaning for "number" into the UI.

**Data is trimmed at the domain boundary, not in the widgets.** A detail
response carries ~100 moves and flavor text in dozens of languages. The
repository keeps 3 moves and only `en`/`es` descriptions, converts hectograms
and decimetres to kg and m, and collapses the line breaks and form feeds PokeAPI
embeds in flavor text. The UI receives exactly what it renders and never has to filter,
convert, or sanitize.

**Artwork URLs are derived, not fetched.** `pokemonArtworkUrl(number)` builds
the sprite URL deterministically from the dex number, so the detail screen can
render a Pokémon's image *before* its detail request resolves, which is what
keeps the Hero transition from the list seamless.

**App settings are intentionally in-memory only.** Theme and locale overrides
reset on restart, at which point the device settings take over again. Persisting
them would have meant adding a storage dependency for behavior that isn't part
of what this project is meant to show.

**Skeletons, not spinners.** Loading states use `AppShimmer` with skeleton
widgets shaped like the real content (`pokemon_card_skeleton.dart`,
`pokemon_detail_skeleton.dart`), so the layout doesn't jump when data arrives.

**`#dc0a2d` is duplicated in the icon and splash YAMLs.** `AppColors.primary`
is the source of truth, but Gradle and Xcode cannot resolve a Dart constant, so
`flutter_launcher_icons.yaml` and `flutter_native_splash.yaml` hardcode the same
red. Both files carry a comment saying so, if the brand color changes, all
three need updating.

---

## Branding assets

Launcher icon and splash artwork live in `assets/branding/`. They are design
*source* files, not runtime assets — nothing loads them at runtime, so they are
deliberately absent from the `flutter: assets:` list.
[`assets/branding/README.md`](assets/branding/README.md) documents the required
canvas sizes and safe zones, and why each one is what it is (iOS strips alpha
from app icons; Android only shows the inner 66% of an adaptive foreground; and
so on).

After replacing any of them:

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

The app's runtime logo is separate, at `packages/app_ui/assets/logo_white.png`.

---

## Project structure

```
lib/
├── app/                     # Composition root + app-wide settings cubit
│   ├── cubit/
│   └── observer/            # BlocObserver for every bloc/cubit
├── l10n/                    # ARB files, generated output, context.l10n
├── pokemon_list/            # Feature: list
│   ├── bloc/
│   ├── view/                # Page (wiring) + View (UI)
│   └── widgets/
├── pokemon_detail/          # Feature: detail
│   ├── cubit/
│   ├── view/
│   └── widgets/
├── router/                  # go_router configuration
├── theme/                   # Pokémon-type → color mapping
├── bootstrap.dart           # Error hooks + Bloc.observer, then runApp
└── main.dart

packages/
├── app_core/                # Pure Dart extensions
├── app_ui/                  # Design system
├── pokemon_api_client/      # Data layer
└── pokemon_repository/      # Domain layer
```

## Conventions

- **Lints:** [`very_good_analysis`](https://pub.dev/packages/very_good_analysis)
  `^10.3.0`, a strict rule set, applied to the app and every package.
- **Page / View split:** each screen has a `Page` that provides the bloc and a
  `View` that only renders state. The View can be widget-tested against a mocked
  bloc without touching the repository.
- **Barrel files:** each feature and package exposes a single entry point, so
  imports never reach into `src/`.
- **Documentation:** public APIs use `{@template}` / `{@macro}` doc comments, so
  the explanation lives once next to the declaration and is reused at each use
  site.
