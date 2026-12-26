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

## Screens on sample data

Every customer and staff screen from the design runs on in-memory sample data until the backend API lands. The sample repositories live in each feature's `data/` folder and are shared, so a ticket moved on the barista queue updates the customer's live order screen, and a POS sale appears on the queue.

| Who | Phone number | Code |
|---|---|---|
| Returning customer (Sara) | 300 1234567 | 1234 |
| Barista (Nida) | 300 0000000 | 1234 |
| New customer | any other 10-digit number | 1234 |

Customer: onboarding, sign in, home, menu, customize, cart and pickup time, live order status, orders, receipt, rewards, account, delete account. Staff (tablet): barista queue with app-ordering switch and sold-out items, counter POS with loyalty lookup and tips. In sample mode the bar moves a new app order to Making after 12 s and to Ready after 25 s. The owner panel is a separate web project.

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
