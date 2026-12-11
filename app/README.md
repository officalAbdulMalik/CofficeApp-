# Brewline app

One Flutter project for customer, staff, manager, and owner roles. Role access is controlled by the permission model and router.

Flutter and Dart are pinned in `.fvmrc` and `pubspec.yaml`.

Development run configuration:

```sh
flutter run --dart-define=APP_ENV=dev --dart-define-from-file=../brand.example.json
```

Production builds should use an untracked `../brand.json` supplied by the deploy environment:

```sh
flutter build appbundle --dart-define=APP_ENV=prod --dart-define-from-file=../brand.json
```

## Design system

Everything visual comes from `lib/core/theme` and `lib/core/widgets`; the values are taken from the design canvas (INSTRUCTIONS.md §0 and §4).

| File | What it holds |
|---|---|
| `theme/app_palettes.dart` | The only hex values: `light` (customer, POS, owner) and `barDark` (barista queue) |
| `theme/app_palette.dart` | `AppPalette` theme extension, read with `context.colors` |
| `theme/app_typography.dart` | Text roles (`context.text.*`) and `AppTypography.numeric()` |
| `theme/app_spacing.dart`, `app_radius.dart`, `app_sizes.dart` | Spacing scale, radii, fixed component sizes (design px) |
| `theme/app_theme.dart` | `AppTheme.build(palette)`, the only palette → `ThemeData` mapping |
| `config/app_config.dart` | `AppConfig.designSizeFor()` for `flutter_screenutil` |

Fonts (Bricolage Grotesque 600–800, Inter 400–700) are bundled from Google Fonts in `assets/fonts/` with their OFL licences.

The app currently opens a design gallery (`features/design_gallery`) that shows every token and shared widget in both palettes.

Golden images live in `test/core/widgets/goldens/`. After an intentional visual change, regenerate them with `fvm flutter test --update-goldens` and review the diffs.
