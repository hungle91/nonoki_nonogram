# System design — Nonoki (nonogram-no-ads)

Written 2026-12-11. Scope: the Nonoki app only, not the idea-lab tools.
Inputs: [mvp-spec.md](mvp-spec.md), [features.md](features.md), [metrics.md](metrics.md), plus the design decisions in section 1.
Visual design (colors, type, components): [ui_ux_design/design-system.md](../ui_ux_design/design-system.md) and [ui_ux_design/tokens.json](../ui_ux_design/tokens.json).
This file exists only in `docs/`; it has no original under `launch/nonogram-no-ads/`.

Where this file and `mvp-spec.md` disagree, this file wins. Section 15 lists the changes already made to the other docs to match.

## 1. Decisions

Agreed with the studio owner on 2026-12-11.

| # | Decision | Reason |
|---|---|---|
| D1 | Standalone project. Plain `flutter create` in `nonoki_nonogram`, package id `com.xocami.nonoki`. No code copied from another Xocami app, no `xocami_core` package. | Owner's call. Replaces the "Shared Xocami shell" part of `mvp-spec.md` section 4. |
| D2 | State and navigation use Flutter built-ins only: `ChangeNotifier` + `ListenableBuilder`, plain `Navigator` routes. No state-management or router package. | Four pieces of state, eight screens, no deep links. |
| D3 | Code splits into `lib/puzzle` (pure Dart), `lib/data`, `lib/screens`. `tool/gen_puzzles.dart` imports `lib/puzzle`. | One solver serves the build check and the in-app hint. |
| D4 | Progress is one versioned JSON file. Settings and the purchase flag live in `shared_preferences`. No database. | The save file and the export file are the same thing. |
| D5 | A puzzle is accepted only if the line solver alone solves it fully. Unique puzzles that need guessing are dropped. | Line-solvable implies unique, and it gives the hint a guarantee (section 5.3). |
| D6 | Firebase Analytics + Crashlytics behind one `Analytics` class, ad-ID collection off. | `metrics.md` needs D1/D7/D30 and purchase rate. |
| D7 | All puzzles, Pro ones and later packs included, ship in the app bundle. New content arrives only by app update. Progress is keyed by a stable puzzle ID. | No backend, fully offline. |
| D8 | Only cell state is saved, about 0.5 s after the last change and when the app goes to the background. Undo history is memory-only. | Avoids a file write per cell during a drag. |
| D9 | When the board has a wrong cell, the hint shows "There is a mistake on the board" with no location and highlights nothing. | The solver gives wrong hints from a wrong board. Naming the cell would be the error-check button the spec cut. |
| D10 | The daily puzzle is an existing single puzzle picked by local date. It shares progress with the library copy. A free user can open a Pro puzzle only through the daily entry on its day. A solved daily offers "Play again". | No second progress record, no server clock. |
| D11 | The unlocked flag only goes from locked to unlocked. Android checks silently on launch, iOS only from the Restore button. It is never revoked. | An offline launch returns no purchases; revoke logic would lock paying users. |
| D12 | Mosaic pictures are 30×30, 30×45, 45×30 or 45×45 (4, 6 or 9 pieces). The build rejects a picture if any piece is blank, fully filled, or not line-solvable. | Other sizes do not cut into 15×15 pieces. |
| D13 | Each mosaic has two same-size PNG files: a black-and-white mask and a color version. Single puzzles have a mask only. | No color-to-fill guessing in the script. |
| D14 | Portrait only. Play time is counted but never shown. Solve detection compares filled cells only. Import rejects a bad file and keeps current progress. The export holds progress only. A "Share anonymous usage data" switch sits in Settings, on by default, with no consent pop-up. | Smallest set of rules that covers the spec. |

## 2. Constraints

- Android and iOS phones, portrait. Tablets only need to run.
- Fully offline. No backend, no accounts, no ads SDK.
- Bilingual vi/en; language changes without a restart.
- One non-consumable product: `nonogram_full_unlock`.
- Hour ceiling: 60, the `filters.md` limit for an app built without a shared shell (see section 14).

## 3. Architecture

Two separate programs share one library, `lib/puzzle`.

```mermaid
flowchart LR
  subgraph Build["Build time (developer machine)"]
    ART["art/*.png + art/manifest.json"] --> GEN["tool/gen_puzzles.dart"]
    GEN --> CAT["assets/puzzles/catalog.json"]
    GEN --> COL["assets/mosaics/*.png"]
  end

  subgraph App["Run time (device)"]
    SCREENS["lib/screens"] --> DATA["lib/data"]
    SCREENS --> PUZ["lib/puzzle"]
    DATA --> PUZ
    DATA --> FILE[("progress.json")]
    DATA --> PREFS[("shared_preferences")]
    DATA --> STORE["Play Billing / StoreKit"]
    DATA --> FB["Firebase Analytics + Crashlytics"]
  end

  GEN -. imports .-> PUZ
  CAT --> DATA
  COL --> SCREENS
```

Dependency rule: `lib/puzzle` imports nothing from Flutter or from the other two folders. `lib/data` never imports `lib/screens`.

## 4. Code layout

```
nonoki_nonogram/
  art/
    manifest.json          order, free flags, titles, themes
    SOURCES.md             origin and licence of every picture
    singles/<id>.png       mask
    mosaics/<id>.mask.png
    mosaics/<id>.color.png
  assets/
    puzzles/catalog.json   generated, committed
    mosaics/<id>.png       generated copy of the color PNG
  tool/
    gen_puzzles.dart
  lib/
    main.dart              creates the stores, runs the app
    app.dart               MaterialApp, themes, locale, AppScope
    puzzle/
      puzzle.dart          Puzzle, Cell, clues from a solution
      line_solver.dart     solveLine
      grid_solver.dart     solveGrid, deducibleLines, hasMistake
    data/
      catalog.dart         loads catalog.json; lock rules; daily pick
      progress_store.dart  progress.json: load, save, export, import
      settings_store.dart  shared_preferences
      purchase_store.dart  in_app_purchase
      analytics.dart       one method per event
    screens/
      home/  library/  mosaic/  board/  complete/  album/  paywall/  settings/
    l10n/
      app_en.arb  app_vi.arb
  test/
```

## 5. Puzzle core (`lib/puzzle`)

### 5.1 Model

```dart
enum Cell { unknown, filled, empty }   // empty = the player's X

class Puzzle {
  final String id;
  final int width, height;
  final List<bool> solution;           // row-major, width * height
  final List<List<int>> rowClues;      // derived from solution
  final List<List<int>> colClues;      // derived from solution
}
```

Clues are computed from the solution when the catalog loads. They are not stored, so a clue can never disagree with its solution.

### 5.2 Line solver

```dart
/// Returns the line with every forced cell set, or null if no
/// arrangement of [clue] fits [line] (a contradiction).
List<Cell>? solveLine(List<int> clue, List<Cell> line);
```

Method: dynamic programming over (cell position, clue index). One forward pass and one backward pass mark which prefixes and suffixes can be completed. A cell is forced `filled` if no valid arrangement leaves it empty, forced `empty` if none fills it. The longest line is 15 cells, so cost is negligible.

### 5.3 Grid functions

```dart
enum SolveStatus { solved, stuck, contradiction }

SolveStatus solveGrid(Puzzle p);                     // from an empty grid
bool hasMistake(Puzzle p, List<Cell> cells);         // vs. the solution
List<LineRef> deducibleLines(Puzzle p, List<Cell> cells);
bool isSolved(Puzzle p, List<Cell> cells);           // filled set == solution
```

- `solveGrid` runs `solveLine` over rows and columns until nothing changes. The build accepts a puzzle only on `solved` (D5).
- `hasMistake` is true when a cell is `filled` where the solution is empty, or `empty` where the solution is filled.
- `deducibleLines` returns every row and column where `solveLine` sets at least one cell the player has left `unknown`.
- `isSolved` ignores X marks (D14).

**Hint guarantee.** For a line-solvable puzzle, if the board has no mistake and is not solved, `deducibleLines` is never empty. Reason: line solving is monotone. Extra correct cells only remove arrangements, so any cell the solver could force from less information is still forced. Take the first cell in the build-time solve order that the player has not set; its line is deducible.

**Hint behavior (S3).**
1. `hasMistake` → show the message "There is a mistake on the board". Highlight nothing (D9).
2. Otherwise highlight every line from `deducibleLines`. Uses are unlimited and free.

## 6. Content pipeline

### 6.1 Source art

- Single puzzle: one PNG, 5×5, 10×10 or 15×15. A pixel is filled when it is opaque and dark (luminance below 50%).
- Mosaic: `<id>.mask.png` (same rule) and `<id>.color.png`, identical dimensions, one of the four sizes in D12.
- `art/manifest.json` lists every picture in library order:

```json
{
  "singles": [
    { "id": "s-cat-01", "free": true, "title": { "en": "Cat", "vi": "Mèo" } }
  ],
  "mosaics": [
    { "id": "m-hoi-an-lantern", "free": true, "theme": "vietnam",
      "title": { "en": "Hoi An lantern", "vi": "Đèn lồng Hội An" } }
  ]
}
```

- `art/SOURCES.md` records where each picture came from (hand-drawn, or the CC0 set and its URL).

### 6.2 `tool/gen_puzzles.dart`

Run with `dart run tool/gen_puzzles.dart`. Steps:

1. Read the manifest. Fail if a listed file is missing or an unlisted PNG exists.
2. Decode each mask to a boolean grid. Fail on a wrong size.
3. Single puzzle: run `solveGrid`. Not `solved` → report it and exit non-zero.
4. Mosaic: check the color PNG has the same size and uses only the 16 colors under `picture` in `ui_ux_design/tokens.json`. Cut the mask into 15×15 pieces. For each piece: fail if blank or fully filled; run `solveGrid`; fail if not `solved` (D12). Report the piece position so the artist knows where to redraw.
5. Check the free set: exactly 30 free singles, and exactly 2 free mosaics, one with theme `vietnam` and one without.
6. Write `assets/puzzles/catalog.json` and copy color PNGs to `assets/mosaics/`.

The script never drops a picture silently. It fails, and the manifest or the art is fixed by hand.

### 6.3 `catalog.json`

```json
{
  "version": 1,
  "singles": [
    { "id": "s-cat-01", "w": 5, "h": 5, "free": true,
      "title": { "en": "Cat", "vi": "Mèo" },
      "rows": ["01110", "11011", "11111", "01110", "01010"] }
  ],
  "mosaics": [
    { "id": "m-hoi-an-lantern", "w": 30, "h": 45, "free": true, "theme": "vietnam",
      "title": { "en": "Hoi An lantern", "vi": "Đèn lồng Hội An" },
      "color": "assets/mosaics/m-hoi-an-lantern.png",
      "pieces": [
        { "id": "m-hoi-an-lantern#r0c0", "row": 0, "col": 0, "rows": ["..."] }
      ] }
  ]
}
```

- `rows` holds the solution, one string per row, `1` = filled.
- A piece is an ordinary 15×15 puzzle. Its clues come from its own 15×15 cells, not from the large picture.
- **IDs are frozen after release.** Progress is keyed by ID (D7). Changing a released mask needs a new ID.

### 6.4 Build gate

`test/catalog_test.dart` loads the committed `catalog.json` and asserts `solveGrid` returns `solved` for every puzzle and piece. `flutter test` therefore covers the definition-of-done item "every puzzle passes the unique-solution check" with no separate CI step.

## 7. Run-time data

### 7.1 Progress file

Path: `<app documents dir>/progress.json` (`path_provider`).

```json
{
  "format": "nonoki-progress",
  "version": 1,
  "savedAt": "2026-12-11T13:15:00Z",
  "last": "m-hoi-an-lantern#r0c1",
  "puzzles": {
    "s-cat-01": {
      "cells": "0120011200...",
      "seconds": 312,
      "hints": 2,
      "undos": 14,
      "startedAt": "2026-12-10T12:00:00Z",
      "completedAt": null
    }
  }
}
```

- `cells`: one character per cell, row-major: `0` unknown, `1` filled, `2` X. Omitted when the puzzle has no marks.
- `completedAt` is set once and never cleared. "Play again" resets `cells` only, so a replayed piece stays in its mosaic and Album.
- `last` drives the "Continue" button on S1.
- A mosaic is complete when every piece has `completedAt`. This is derived, not stored. The Album lists complete mosaics.
- Entries for IDs missing from the current catalog are kept untouched. An entry whose `cells` length does not match the puzzle has its `cells` dropped.

**Saving (D8).** `ProgressStore` holds the map in memory. A change starts a 0.5 s timer; when it fires the file is written. The store also writes at once when the app is paused and when the board screen closes. Each write goes to `progress.json.tmp` and is then renamed over the real file, so a crash mid-write cannot leave a half file.

**Load failure.** If the file does not parse, it is renamed to `progress.corrupt-<timestamp>.json` and the app starts with empty progress. The broken file is never deleted.

**Export.** Flush, then hand `progress.json` to the system share sheet (`share_plus`). The file holds no purchase state and no settings (D14).

**Import.** Pick a file (`file_picker`), parse it, and check: `format` is `nonoki-progress`, `version` is known, `puzzles` is a map, every `cells` string contains only `0`–`2`. Any failure → show an error and keep current progress. On success, ask for confirmation, then replace the whole map and save. Import replaces; it does not merge.

### 7.2 Settings (`shared_preferences`)

| Key | Values | Default |
|---|---|---|
| `locale` | `vi`, `en`, unset | unset = device language |
| `theme` | `light`, `dark`, `paper`, unset | unset = OS light/dark |
| `sound`, `haptics`, `effects` | bool | true |
| `analytics` | bool | true |
| `unlocked` | bool | false |

## 8. App state (`lib/data`)

Four long-lived objects are created in `main()` before `runApp` and exposed through one `InheritedWidget`, `AppScope`. Screens rebuild with `ListenableBuilder`.

| Object | Type | Owns |
|---|---|---|
| `Catalog` | immutable | Puzzles, mosaics, lock rules, daily pick |
| `ProgressStore` | `ChangeNotifier` | The progress map and its file |
| `SettingsStore` | `ChangeNotifier` | Locale, theme, switches |
| `PurchaseStore` | `ChangeNotifier` | `unlocked`, buy, restore |

`Analytics` is a plain class with one method per event; it holds no state.

`BoardController` (`ChangeNotifier`) is short-lived: one per open puzzle, created by the board screen. It owns the cells, the current tool (fill or X), the undo and redo stacks, the timer, and the hint highlight. It writes through to `ProgressStore` after each stroke.

### 8.1 Lock rule

```dart
bool canOpen(String puzzleId) =>
    isFree(puzzleId) || purchase.unlocked || puzzleId == dailyId(today);
```

A piece is free when its mosaic is free. This one function is the only place that decides locking.

### 8.2 Daily puzzle (D10)

`dailyId(date)` maps the local calendar day to an index into `catalog.singles`: `(dayNumber × 2654435761) mod count`, where `dayNumber` is days since 1970-01-01 in local time. The multiplier spreads consecutive days across the library instead of walking it in order.

- The pick is stable for a day on one install. It can change after an app update that adds singles.
- Changing the device date opens other days' puzzles. Accepted.
- Progress is the library puzzle's own entry. On the next day a Pro puzzle is locked again for a free user; its progress stays.

### 8.3 Purchases (D11)

- Product details come from the store; the paywall shows the store's localized price string, never a hard-coded price.
- `PurchaseStore` listens to `InAppPurchase.instance.purchaseStream` for the whole app life. On status `purchased` or `restored` for `nonogram_full_unlock` it sets `unlocked = true`, saves it, and calls `completePurchase`. Status `pending` does not unlock.
- Launch: Android calls `restorePurchases()` silently. iOS does not, because it can raise an Apple ID prompt; iOS restores only from the Restore button (S5, S6).
- `unlocked` is never set back to false.
- No server-side receipt check (`mvp-spec.md` section 4 accepts this at this price).

## 9. Screens and navigation

Plain `Navigator.push` with `MaterialPageRoute`. No named routes.

| Screen | Folder | Opens | Notes |
|---|---|---|---|
| S1 Home | `home/` | Board (continue, daily), Library, Album, Settings | "Continue" uses `progress.last` |
| S2 Library | `library/` | Mosaic, Board, Paywall | Two tabs; locked items show a lock |
| S2b Mosaic | `mosaic/` | Board | Pieces in any order |
| S3 Board | `board/` | Complete | Section 10 |
| S4 Complete | `complete/` | Board (next), back | Replaces the board route |
| S7 Album | `album/` | Full-size view | Complete mosaics, in color |
| S5 Paywall | `paywall/` | – | From a locked item or Settings |
| S6 Settings | `settings/` | Paywall | Export, import, restore |

Purchase flow: tap a locked item → `locked_puzzle_tap` → S5 → `paywall_view` → buy → `unlocked` becomes true → S5 closes and the tapped puzzle opens.

## 10. Board (S3)

### 10.1 Rendering

One `CustomPainter` draws the grid and cells. Two more draw the column clues (top) and row clues (left). The clue strips stay pinned to the screen edges: the top strip follows the grid's horizontal offset and scale only, the left strip the vertical ones. This gives "sticky clue numbers" with one shared transform.

Colors come from a `ThemeExtension` (`BoardColors`) so the three themes differ only in data.

### 10.2 Input

One scale-gesture handler on the grid decides by finger count:

- **One finger: a stroke.** The first cell touched fixes the action. With the fill tool, an unknown cell means "fill", a filled cell means "clear"; the X tool works the same way with X. The stroke then locks to the row or column of the second cell touched and changes only cells in that line whose state equals the first cell's state before the stroke. It never overwrites other marks.
- **Two fingers: zoom and pan.** Scale is clamped to 1×–3×, translation to the grid bounds. If a second finger lands during a stroke, the stroke is reverted.

`mvp-spec.md` T08 names `InteractiveViewer`. This design uses a single handler instead, because `InteractiveViewer` pans with one finger, which is the fill gesture. Not yet verified on a device; settle it in T08.

### 10.3 Undo and redo

A stroke is one undo step: a list of `(cell index, before, after)`. Undo and redo are two stacks in `BoardController`, unlimited, cleared when the board closes (D8). Each undo increments the persisted `undos` counter.

### 10.4 Completion

After every stroke the controller calls `isSolved`. On true:

1. Set `completedAt`, save at once.
2. Log `puzzle_complete`.
3. Replace the board with S4. For a piece, S4 plays the drop-into-picture animation (≤ 1 s). If the mosaic is now complete, the picture crossfades from black and white to its color PNG and `mosaic_complete` is logged.

### 10.5 Timer

`seconds` counts while the board is the top route and the app is resumed. It is saved with progress and sent in `puzzle_complete`. It is never shown.

## 11. Themes, language, feedback

- Three `ThemeData`: light, dark, paper, built from `ui_ux_design/tokens.json`. Unset follows the OS (light or dark).
- Typeface: Inter, bundled as three static font files (400, 500, 600). No font package.
- Language: `flutter_localizations` + ARB. `MaterialApp.locale` reads `SettingsStore`, so a change applies at once. Puzzle titles come from the catalog, not from ARB.
- Effects switch off → every animation duration is zero, including the piece drop.
- Haptics: Flutter's `HapticFeedback`. Sound: Flutter's `SystemSound` click. No audio package and no sound files in the MVP. Limit: no custom completion chime; add an audio package only if one is wanted.
- Color PNGs are drawn with `FilterQuality.none` so pixels stay sharp when scaled.

## 12. Analytics

Events and parameters are those in `mvp-spec.md` section 6. `rewarded_ad_view` is not implemented.

| Event | Fired by |
|---|---|
| `puzzle_start` | `BoardController`, when a puzzle with no marks is opened |
| `puzzle_complete` | `BoardController`, section 10.4 |
| `mosaic_complete` | Complete screen, first time the last piece completes |
| `album_view`, `paywall_view` | The screen's `initState` |
| `theme_change` | `SettingsStore` |
| `zoom_used` | Board, first zoom in a puzzle session |
| `hint_used` | `BoardController` |
| `locked_puzzle_tap` | Library and Mosaic screens |
| `purchase`, `purchase_restore` | `PurchaseStore` |
| `progress_export`, `progress_import` | `ProgressStore` |

- `days_to_complete` = days from the earliest piece `startedAt` to the last piece `completedAt`.
- The `analytics` switch calls `setAnalyticsCollectionEnabled` and the Crashlytics equivalent.
- Ad-ID collection is turned off in the Android manifest and the iOS plist. Check the exact keys against the Firebase docs in T02.

## 13. Tests

| Test | Checks |
|---|---|
| `line_solver_test` | 10 sample lines, including a contradictory one and an empty clue |
| `grid_solver_test` | A solvable puzzle → `solved`; a two-solution puzzle → `stuck` |
| `hint_test` | Mistake → no lines; clean partial board → at least one line; only truly deducible lines |
| `catalog_test` | Every shipped puzzle and piece is line-solvable (section 6.4) |
| `gen_puzzles_test` | 30×30 mask → 4 pieces in the right positions; blank piece and multi-solution piece are reported |
| `progress_store_test` | Save → load round trip; corrupt file is renamed; import rejects bad format, version, cells |
| `catalog_rules_test` | `canOpen` for free, Pro, daily; `dailyId` is stable for a date |
| `board_controller_test` | 50 undos return to the initial state; a stroke never overwrites other marks |

Device checks stay as listed in `mvp-spec.md` section 9.

## 14. Dependencies

Runtime: `flutter_localizations`, `intl`, `shared_preferences`, `path_provider`, `share_plus`, `file_picker`, `in_app_purchase`, `firebase_core`, `firebase_analytics`, `firebase_crashlytics`.
Dev only: `flutter_test`, `flutter_lints`, `image` (PNG decoding in `tool/gen_puzzles.dart`).
Not used: any ads SDK, any state-management or router package, any database, any audio package.

**Hours.** The earlier 39-hour plan assumed a shared shell. With D1 the l10n setup, settings screen, theme, and purchase layer are written new, so T01, T02 and T14 are marked UNKNOWN in `mvp-spec.md` section 7 until re-estimated. The other tasks sum to 33 hours (estimate). The ceiling is 60 hours.

## 15. Changes made in other docs

Applied 2026-12-11 to both the originals in `launch/nonogram-no-ads/` and the copies in `docs/`.

| File | Where | Change made |
|---|---|---|
| `mvp-spec.md` | Section 4, "Shared Xocami shell"; T01 | No shell, no `xocami_core` (D1) |
| `mvp-spec.md` | Section 4, "multi-solution puzzles are dropped" | The script fails instead of dropping; rule is line-solvable (D5, section 6.2) |
| `mvp-spec.md` | T03 | Clues are derived, not stored in JSON |
| `mvp-spec.md` | T08 | `InteractiveViewer` replaced by one gesture handler, pending a device check |
| `mvp-spec.md` | Section 7 | T01, T02, T14 and the total marked UNKNOWN; ceiling 60 (section 14) |
| `features.md` | Autosave row | Saved within about 0.5 s and on background (D8) |
| `features.md` | Settings table | "Share anonymous usage data" switch added (D14) |

Not yet reflected there: the hint's mistake message (D9), the daily-puzzle rules (D10), and the never-revoke purchase rule (D11). Those docs are silent on these points, not in conflict.

## 16. Risks and open items

- **Analytics consent.** Analytics is on by default with a switch and no consent pop-up (D14). Whether that is enough for EU users has not been checked with a lawyer.
- **Gesture handling.** One-finger stroke against two-finger zoom is unproven on a device (section 10.2).
- **iOS click sound.** `SystemSound` may be silent on iOS. If so the app has haptics only until an audio package is added.
- **Android silent restore.** Confirm in T14 that `restorePurchases()` on Android shows no UI.
- **Art rejection rate.** Pictures with large plain areas fail the blank-piece rule (D12); how many of the ~20 planned pictures need redrawing is unknown until the script runs on real art.
- **Local unlock flag.** Pro content sits in the bundle behind a `shared_preferences` bool. Accepted at this price.
- **Refunds.** A refunded purchase stays unlocked on that device (D11).
