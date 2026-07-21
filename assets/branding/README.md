# Branding source images

The four PNGs in this directory are **design deliverables**. They
are the source artwork for the app's launcher icon and native splash; the
generators read them and write the platform assets under `android/app/src/main/res/`
and `ios/Runner/Assets.xcassets/`.

Nothing here is loaded at runtime, so these files are deliberately not declared in
`pubspec.yaml`'s `flutter: assets:` list. The design system's runtime logo lives
separately at `packages/app_ui/assets/logo_white.png`.

## What design needs to deliver

| File | Canvas | Background | Max logo coverage |
|---|---|---|---|
| `app_icon.png` | 1024×1024 | opaque `#dc0a2d` | 72% |
| `app_icon_foreground.png` | 1024×1024 | transparent | 48% |
| `splash_logo.png` | 768×768 | transparent | — (sized to taste) |
| `splash_icon_android12.png` | 960×960 | transparent | 60% |

## Why these constraints

Each of these is wrong-by-default — artwork that ignores them looks fine in a
preview and breaks on device.

- **`app_icon.png` must be opaque.** iOS strips the alpha channel from app icons;
  a transparent source renders black. This is the only file with a baked-in
  background.
- **48% on the adaptive foreground.** Android lays out 108dp of foreground but
  only ever shows the inner ~72dp (66.7%) — the rest is reserved for parallax and
  the launcher's mask. Anything larger gets clipped by the circular/squircle
  shape. 48% is what makes the mark *read* at the same 72% as the legacy icon
  (`0.72 × 0.667`).
- **`app_icon_foreground.png` doubles as the Android monochrome (themed) icon.**
  Android derives that layer from the alpha channel alone, so the artwork must
  still read as a flat silhouette with all color removed.
- **768px splash source.** `flutter_native_splash` treats the image as 4x and
  downsamples it for lower densities, so 768px lands at roughly 192dp on screen.
- **960×960 / 60% for the Android 12+ splash icon.** The platform spec for a
  splash icon *with* an icon background is a 960px canvas containing a 640px
  (66%) safe circle; 60% leaves a little margin inside it.

## After replacing any of these files

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Both are configured at the repo root in `flutter_launcher_icons.yaml` and
`flutter_native_splash.yaml`. Those files also hardcode `#dc0a2d`, which mirrors
`AppColors.primary` (`packages/app_ui/lib/src/colors/app_colors.dart`) — if the
brand color changes, update the YAMLs too, not just the artwork.
