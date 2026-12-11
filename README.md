# Nonoki

Ad-free nonogram for Android and iOS (`com.xocami.nonoki`). Flutter, fully offline.
Design docs: [docs/system_design/](docs/system_design/README.md) and [docs/ui_ux_design/](docs/ui_ux_design/design-system.md).
Where code and `system-design.md` disagree, fix one of them.

## Layout

```
art/                    source pictures + manifest.json + SOURCES.md
assets/puzzles/         catalog.json (generated, committed)
assets/mosaics/         color PNGs (generated, committed)
tool/gen_puzzles.dart   art/ → assets/ ; fails on any bad picture
lib/puzzle/             pure Dart: model, line solver, grid solver, hint
lib/data/               catalog, progress file, settings, purchase, analytics
lib/screens/            home, library, mosaic, board, complete, album, paywall, settings
lib/l10n/               app_en.arb, app_vi.arb (+ generated Dart)
lib/theme.dart          the three themes, typed by hand from tokens.json
assets/fonts/           Inter 4.1 static 400/500/600 + OFL licence (github.com/rsms/inter)
test/                   unit tests + one app smoke test
```

Dependency rule: `lib/puzzle` imports nothing from Flutter or the other folders; `lib/data` never imports `lib/screens`.

## Commands

```powershell
flutter pub get
```

```powershell
dart run tool/gen_puzzles.dart
```

```powershell
flutter test
```

```powershell
flutter run
```

Run `gen_puzzles` after any change in `art/`, then commit `assets/`. `test/catalog_test.dart` is the build gate: every shipped puzzle and piece must be line-solvable.

## Not done yet

- **Art.** Everything in `art/` is random placeholder noise (see `art/SOURCES.md`). Replace with the real set (T06).
- **Firebase.** Add `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist` (e.g. `flutterfire configure`). Until then `Analytics` is a no-op. On iOS, set `$FirebaseAnalyticsWithoutAdIdSupport = true` in the Podfile after the first `pod install` so no ad ID is linked.
- **Store product.** Create the non-consumable `nonogram_full_unlock` in Play Console and App Store Connect. Without it the paywall says the store is unavailable.
- **Device checks.** One-finger stroke vs. two-finger zoom, cell size on a ≤ 6-inch phone, iOS click sound, Android silent restore (system-design.md section 16).
