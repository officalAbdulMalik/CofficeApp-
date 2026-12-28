# Brewline app

One Flutter project for customer, staff, manager, and owner roles. Role access is controlled by the permission model and router.

Flutter and Dart are pinned in `.fvmrc` and `pubspec.yaml`.

## Run it

Start the server first ([`backend/README.md`](../backend/README.md)), then:

```sh
flutter run --dart-define-from-file=../brand.example.json
```

| Running on | Add |
|---|---|
| iPhone simulator | nothing; it uses `http://localhost:3000/api/v1` |
| Android emulator | `--dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1` |
| A real phone or tablet | `--dart-define=API_BASE_URL=http://<your computer's address>:3000/api/v1`, on the same Wi-Fi |

Sign in with a phone number. The role comes from the account:

| Who | Phone number | Code |
|---|---|---|
| Returning customer (Sara) | 300 1234567 | 1234 |
| Barista (Nida) | 300 0000000 | PIN 1234 |
| New customer | any other mobile number, 3xx xxxxxxx | 1234 |

**Customer:** onboarding, sign in, home, menu, customize, cart with pickup time and free drinks, live order status, orders, receipt, rewards and invite code, messages, help, profile, delete account.

**Staff (tablet):** bar queue with payment at hand-over and refunds, sold-out items, app-ordering switch, counter with stamps, tips and tables, clock in and out, day close.

## Release builds

```sh
flutter build appbundle --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL=https://cafe.example.com/api/v1 \
  --dart-define-from-file=../brand.json
```

Use `flutter build ipa` with the same options for iPhone. `../brand.json` stays out of git.

Android needs your upload key: put `storeFile`, `storePassword`, `keyAlias` and `keyPassword` in `android/key.properties` (git ignores it). Without it the build uses the debug key, which Google Play refuses. For iPhone, pick your team under Signing in Xcode.

## How it stays live

`core/network/live_updates.dart` keeps one WebSocket to the server and fetches every 5 seconds while it is down. `liveQuery` refetches a repository's data when its topic changes and keeps the last data on screen through a failed refresh. Orders carry an idempotency key, so trying again after a lost connection never makes a second one.

The bearer token is in the Keychain or Android Keystore (`flutter_secure_storage`); the signed-in name, chosen branch and currency are in `shared_preferences`.

Not built yet: the offline order store for the tablet (ADR-008). Without internet the queue stays visible, marked "Offline", and changes have to wait until it is back.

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

The design gallery (`features/design_gallery`) shows every token and shared widget in both palettes.

Golden images live in `test/core/widgets/goldens/`. After an intentional visual change, regenerate them with `fvm flutter test --update-goldens` and review the diffs. They were made on macOS; other systems draw text slightly differently, so `test/flutter_test_config.dart` allows a 5% pixel difference there.
