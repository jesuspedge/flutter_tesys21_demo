# app_ui

The **design system**: tokens, themes, and generic widgets. It is what keeps the
app's look consistent and brand-adaptable — a rebrand should mean editing this
package, not hunting for colors across feature widgets.

## Public API

### Tokens

| Token | Contents |
|---|---|
| `AppColors` | `primary` (`#DC0A2D`), `white`, `darkSurface`, `darkCard` |
| `AppSpacing` | `xxs` 4 · `xs` 8 · `sm` 12 · `md` 16 · `lg` 24 · `xl` 32 |
| `AppRadius` | `xs` 4 · `sm` 8 · `md` 12 · `lg` 16 · `pill` 999 |
| `AppTextTheme.textTheme` | The app's `TextTheme` |

### Theme

```dart
MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
);
```

Both are built from the tokens above by a single private `_themeFor(brightness)`
builder, so light and dark can never drift apart.

### Widgets

| Widget | Purpose |
|---|---|
| `AppLogo` | The brand logo, so call sites never hardcode an asset path |
| `AppShimmer` | The pulse animation for loading states |
| `AppSkeletonBlock` | A rectangular or circular placeholder block; compose these into skeletons |

### Extensions

- `context.theme` / `context.colorScheme` / `context.textTheme`
- `context.screenSize`
- `Color.contrastRatio(other)` — the WCAG contrast ratio, `1.0`–`21.0`
- `Color.onColor` — black or white, whichever reads better on this color
- `Color.readableOn(surface)` — darkens the color, preserving hue, until it
  clears a minimum contrast against `surface`. This is what keeps a pale
  Pokémon type color (electric yellow, ice blue) legible as text on a light
  background.

## Dependency rule

Flutter only. It must contain **no product-specific widgets** — nothing that
knows what a Pokémon is. Anything that mentions the domain belongs in `lib/`,
not here. It has no dependency on `pokemon_repository` or
`pokemon_api_client`, which is what makes it reusable in another app as-is.

## Tests

```sh
flutter test
```

8 tests, covering the contrast/readability logic in `ColorX` — the part of the
package with real behavior rather than constants.
