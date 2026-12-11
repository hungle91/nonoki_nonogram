# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Nonoki: ad-free, fully offline nonogram app for Android and iOS (`com.xocami.nonoki`), Flutter, portrait only, bilingual vi/en.

## Rules

- Communicate with the user in Vietnamese. Use another language only when the user requests it.
- All generated documents should be saved in the `docs/` folder. If you need to save them elsewhere, ask the user before saving.
- Limit comments in the code. Only include comments when necessary to explain something the code does not make clear on its own.

## Commands

```powershell
flutter pub get
dart run tool/gen_puzzles.dart   # art/ -> assets/puzzles/catalog.json + assets/mosaics/*.png; exit 1 on any bad picture
flutter analyze
flutter test
flutter test test/line_solver_test.dart                 # one file
flutter test test/line_solver_test.dart --name "empty"  # one test by name substring
flutter gen-l10n                 # regenerate lib/l10n/app_localizations*.dart after editing the .arb files
flutter run
```

Run `gen_puzzles` after any change in `art/` and commit the regenerated `assets/`. `test/catalog_test.dart` is the build gate: every shipped puzzle and mosaic piece must be solvable by the line solver alone.

## Source of truth

- `docs/system_design/system-design.md` is the authoritative design (decisions D1–D14, data formats, lock rule, board input). Where code and it disagree, fix one of them. It wins over `mvp-spec.md`.
- `docs/ui_ux_design/design-system.md` + `tokens.json` define visuals. `lib/theme.dart` is typed by hand from `tokens.json` (light, dark, paper); board colors live in the `BoardColors` `ThemeExtension`. `tool/gen_puzzles.dart` also reads `tokens.json` to validate mosaic color PNGs against the picture palette.
- Other files under `docs/system_design/` are exported copies; their originals live outside this repo.

## Architecture

Three layers with a strict dependency rule: `lib/puzzle` imports nothing from Flutter or the other folders; `lib/data` never imports `lib/screens`.

- **`lib/puzzle`** (pure Dart): puzzle model, line solver, grid solver, hint. Shared by two programs: the build-time generator `tool/gen_puzzles.dart` (rejects anything not line-solvable, D5) and the in-app hint. The hint never points at a cell when the board has a mistake (D9).
- **Content pipeline**: `art/manifest.json` + mask PNGs (singles 5/10/15 square; mosaics 30×30/30×45/45×30/45×45 cut into 15×15 pieces, with a separate `.color.png`) → `assets/`. All current art is placeholder noise. Puzzle IDs are stable keys into progress and are frozen once released. All content ships in the bundle; no backend.
- **`lib/data`**: four long-lived objects built in `main()` and exposed through the `AppScope` `InheritedWidget` (`lib/app.dart`): `Catalog` (immutable; puzzles, lock rule, daily pick), `ProgressStore`, `SettingsStore`, `PurchaseStore` (`ChangeNotifier`s), plus stateless `Analytics` (Firebase; a no-op until Firebase config files are added).
- **`lib/screens`**: plain `Navigator` routes and `ListenableBuilder`. No state-management, router, database or audio packages (D2, section 14). `BoardController` is the one short-lived `ChangeNotifier`, one per open puzzle: cells, tool, undo/redo stacks, timer, hint.

Key invariants:

- **Locking**: `Catalog.canOpen` (wrapped by `canOpen` in `lib/screens/navigation.dart`) is the only place that decides locking: free, or unlocked, or today's daily. Open puzzles through `openPuzzle`/`openMosaic`, which route through the paywall.
- **Purchase flag** only goes locked → unlocked, never revoked (D11). Product: non-consumable `nonogram_full_unlock`.
- **Progress** is one versioned JSON file `progress.json` (format `nonoki-progress`). Writes are debounced ~0.5 s, plus immediate flush on app pause and board close; atomic via `.tmp` + rename. A corrupt file is renamed, never deleted. Unknown IDs are kept. `completedAt` is never cleared. Undo history is memory-only (D8). Import replaces, never merges, and rejects bad files while keeping current progress.
- **Board input**: one scale-gesture handler, not `InteractiveViewer`. One finger = stroke locked to a row/column that only changes cells matching the first cell's original state. Two fingers = zoom/pan (1×–3×). Solve detection compares filled cells only.
- **Motion**: wrap animation durations in `motion(context, d)` from `lib/app.dart`; it returns zero when Effects is off or the OS requests reduced motion.

## Conventions

- UI imports `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`. Localization delegates come from it too (the generated list misses vi for Material widgets).
- Strings go in `lib/l10n/app_en.arb` and `app_vi.arb`; access via `context.l10n`. Puzzle titles come from the catalog, not ARB. Generated `app_localizations*.dart` files are committed and excluded from analysis.
- Pending setup (Firebase config files, store product, real art, device checks) is listed in `README.md` under "Not done yet".

## Agent skills

### Issue tracker

Issues live in GitHub Issues (`hungle91/nonoki_nonogram`, via `gh`). See `docs/agents/issue-tracker.md`.

### Triage labels

Default five-label vocabulary (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` + `docs/adr/` at the repo root. See `docs/agents/domain.md`.
