# Design system — Nonoki

Written 2026-12-11. Values live in [tokens.json](tokens.json); this file says how to use them.
Related: [../system_design/system-design.md](../system_design/system-design.md) (architecture), [../system_design/mvp-spec.md](../system_design/mvp-spec.md) section 2.3 (graphics brief), [../system_design/features.md](../system_design/features.md).

Scope: tokens, components, and rules. Not included: per-screen mockups, user flows, app icon, store screenshots.

## 1. Decisions

Agreed with the studio owner on 2026-12-11.

| # | Decision | Reason |
|---|---|---|
| G1 | Two files: this one and `tokens.json`. The Dart theme is typed by hand from the tokens; no generator. | About 60 values; a generator costs more than typing them once. |
| G2 | Nonoki has its own near-monochrome look. The Xocami blue and teal appear only in a studio credit. | Color is the reward for finishing a picture; a colored interface would compete with it. |
| G3 | Inter, bundled as a font asset, for all text and clue numbers. | Same look on Android and iOS, good Vietnamese diacritics, tabular figures. |
| G4 | Material 3 widgets and Flutter's built-in Material icons on both platforms. No Cupertino variant. | One widget set, no icon package. |
| G5 | Two token layers: primitives and per-theme roles. Plus board-only tokens. | Three themes need roles; the board is the only custom component. |
| G6 | A fixed 16-color palette for mosaic pictures. | Color-blind safety and one visual family across all pictures. |
| G7 | One accent: ink indigo. | Reads as pen ink on all three backgrounds and carries no "right" or "wrong" meaning. |
| G8 | Light is warm off-white, dark is soft near-black (not pure black), paper is sepia with brown ink. | Thin grid lines stay visible; no OLED smear when panning. |
| G9 | Filled cell = solid full-cell square. X = thin muted cross. Heavier line every 5 cells. Hint = tinted band plus a solid edge bar. | The solved board looks exactly like the picture; the hint does not rely on color alone. |
| G10 | 8px radius (0 on the board), no shadows, 4px spacing grid, six type steps, four motion durations. | Matches "minimal, flat" in the spec. |
| G11 | Two accessibility exceptions on the board: cells may be under 48px at 1× zoom, and clue numbers scale with zoom instead of OS text size. | A 15×15 grid cannot give 48px cells on a phone; zoom is the remedy. |

## 2. Principles

1. **The picture is the only color.** Interface chrome is ink, paper, and one accent. Saturated color appears only in a completed mosaic.
2. **Quiet.** No shadows, gradients, badges, counters, streaks, confetti, or praise text. Nothing moves unless the player caused it.
3. **Fingers first.** The board gets the most space. Every control outside the board is at least 48px.
4. **Nothing punishes.** No red error states during play. The only use of the danger color is confirming a destructive action (import overwrites progress).
5. **Every effect can be turned off**, and the app is complete without it.

## 3. Token structure

```
primitive.color.*        raw palette (grey, sepia, indigo, red)
theme.{light|dark|paper} roles; every theme has the same keys
  ├ surface, surfaceRaised, surfacePressed
  ├ text, textMuted, textDisabled, outline
  ├ accent, onAccent, accentTint
  ├ danger, onDanger, scrim
  └ board.{cellFilled, cellX, line, lineMajor, clue}
picture.*                16 colors for mosaic art (theme-independent)
font, type, space, radius, border, size, board, motion
```

Rules:

- UI code reads **roles**, never primitives. A new theme is a new set of role values and nothing else.
- `px` in the tokens is one Flutter logical pixel.
- Colors with 8 hex digits carry alpha (`accentTint`, `textDisabled`, `scrim`).

## 4. Color

### 4.1 Roles

| Role | Use | Light | Dark | Paper |
|---|---|---|---|---|
| `surface` | Page background, empty cells | `#FAFAF7` | `#121416` | `#F3EAD8` |
| `surfaceRaised` | Cards, dialogs, sheets | `#FFFFFF` | `#1C1F22` | `#FAF3E3` |
| `surfacePressed` | Pressed and disabled fills, unsolved mosaic pieces | `#EEEFEC` | `#25292D` | `#E6DAC2` |
| `text` | Body text, titles | `#1A1C1E` | `#E6E8EA` | `#3A2F22` |
| `textMuted` | Secondary text, inactive icons | `#5C6066` | `#9BA1A8` | `#665947` |
| `textDisabled` | Disabled labels and icons (text at 38%) | `#1A1C1E61` | `#E6E8EA61` | `#3A2F2261` |
| `outline` | Card borders, dividers | `#D8DADD` | `#33383D` | `#D5C7AC` |
| `accent` | Primary button, selected state, links, hint edge | `#3D4FB8` | `#9AA8FF` | `#2F4A8A` |
| `onAccent` | Text and icons on `accent` | `#FFFFFF` | `#121416` | `#FAF3E3` |
| `accentTint` | Hint band, selected tool background (accent at 16%) | `#3D4FB829` | `#9AA8FF29` | `#2F4A8A29` |
| `danger` | Destructive confirm button only | `#B3261E` | `#F2B8B5` | `#9C2B1F` |
| `onDanger` | Text on `danger` | `#FFFFFF` | `#601410` | `#FAF3E3` |
| `board.cellFilled` | Filled cell | `#1A1C1E` | `#E6E8EA` | `#3A2F22` |
| `board.cellX` | X mark | `#8A9097` | `#7A828A` | `#8C7B62` |
| `board.line` | Thin grid line | `#C9CCD1` | `#33383D` | `#D5C7AC` |
| `board.lineMajor` | Every fifth line, board border | `#6B7078` | `#7A828A` | `#8C7B62` |
| `board.clue` | Clue numbers | `#1A1C1E` | `#E6E8EA` | `#3A2F22` |

Accent rules: at most one filled accent button per screen. Accent never fills large areas. Do not use accent for decoration.

### 4.2 Contrast

WCAG 2 contrast ratios, computed from `tokens.json` on 2026-12-11. Target: 4.5:1 for text, 3:1 for graphics that carry meaning.

| Pair | Target | Light | Dark | Paper |
|---|---|---|---|---|
| `text` on `surface` | 4.5 | 16.3 | 15.0 | 10.9 |
| `text` on `surfacePressed` | 4.5 | 14.8 | 11.9 | 9.4 |
| `textMuted` on `surface` | 4.5 | 6.1 | 7.1 | 5.7 |
| `textMuted` on `surfacePressed` (lowest case) | 4.5 | 5.5 | 5.6 | 4.9 |
| `accent` on `surface` | 4.5 | 6.7 | 8.3 | 7.1 |
| `onAccent` on `accent` | 4.5 | 7.0 | 8.3 | 7.7 |
| `danger` on `surface` | 4.5 | 6.3 | 10.8 | 6.3 |
| `onDanger` on `danger` | 4.5 | 6.5 | 7.7 | 6.8 |
| `board.clue` on hint band | 4.5 | 12.8 | 11.3 | 8.5 |
| `board.cellX` on `surface` | 3 | 3.1 | 4.7 | 3.4 |
| `board.lineMajor` on `surface` | 3 | 4.8 | 4.7 | 3.4 |

Deliberately below 3:1: `board.line` (1.4–1.6) and `outline` (1.3–1.6). Both are separators, not information. The filled cells and the heavier fifth lines carry the structure.

`textDisabled` is exempt from contrast targets, as WCAG allows for disabled controls.

### 4.3 Mapping to Flutter `ColorScheme`

| `ColorScheme` field | Role |
|---|---|
| `surface` | `surface` |
| `surfaceContainerLowest` … `surfaceContainerHigh` | `surfaceRaised` |
| `surfaceContainerHighest` | `surfacePressed` |
| `surfaceTint` | transparent (no elevation tint) |
| `onSurface` | `text` |
| `onSurfaceVariant`, `outline` | `textMuted` |
| `outlineVariant` | `outline` |
| `primary` / `onPrimary` | `accent` / `onAccent` |
| `primaryContainer`, `secondaryContainer` | `accentTint` |
| `onPrimaryContainer`, `onSecondaryContainer` | `text` |
| `error` / `onError` | `danger` / `onDanger` |
| `scrim` | `scrim` |

Board roles go in a `ThemeExtension` named `BoardColors`. Set `elevation: 0` and `shadowColor: transparent` in the component themes. Check this table against the widgets actually used when the theme is built; Material widgets do not all read the same container field.

## 5. Picture palette

Mosaic color PNGs may use only these 16 colors. The build script rejects any other pixel color (see `../system_design/system-design.md` section 6.2).

| Name | Hex | L* | | Name | Hex | L* |
|---|---|---|---|---|---|---|
| black | `#000000` | 0 | | purplePink | `#CC79A7` | 61 |
| navy | `#1B2A4A` | 17 | | skyBlue | `#56B4E9` | 70 |
| darkGreen | `#0B5D45` | 35 | | orange | `#E69F00` | 71 |
| brown | `#7A4A21` | 36 | | tan | `#CFAA78` | 72 |
| blue | `#0072B2` | 46 | | lightGrey | `#B0B0B0` | 72 |
| grey | `#6E6E6E` | 46 | | palePink | `#F4C6D7` | 84 |
| vermilion | `#D55E00` | 54 | | yellow | `#F0E442` | 89 |
| green | `#009E73` | 58 | | white | `#FFFFFF` | 100 |

Basis: the eight Okabe–Ito colors (black, orange, sky blue, green, yellow, blue, vermilion, purple-pink), a published color-blind-safe set, plus eight additions.

Check done on 2026-12-11: each color was run through a simulation of protanopia, deuteranopia, and tritanopia (Machado, Oliveira and Fernandes 2009 matrices, full severity), and every pair was compared by CIE76 color difference. The closest pair in any condition is lightGrey and purplePink under deuteranopia at 11.3; in normal vision the closest pair is 22.8. This is a model, not a test with color-blind players.

Changes from the previewed draft, made to pass that check: grey `#8C8C8C` → `#6E6E6E`, light grey `#D9D9D9` → `#B0B0B0`, and cream `#F6E3B4` replaced by tan `#CFAA78`. The draft had light grey and pale pink nearly identical under deuteranopia (1.5).

Drawing rules:

- No anti-aliasing, no gradients, no semi-transparent pixels.
- Prefer neighbors that differ in L* by 10 or more, so the picture also reads in greyscale. This is a guideline, not a build check.
- A picture is shown on `surfaceRaised` with a `board.lineMajor` 1px border, so black pixels in dark theme and white pixels in light theme keep an edge.

## 6. Typography

Typeface: **Inter**, weights 400, 500, 600. Bundle three static files (`Inter-Regular`, `Inter-Medium`, `Inter-SemiBold`) and its licence file (SIL Open Font License 1.1), and register the licence with Flutter's `LicenseRegistry`. No italics. Do not use the `google_fonts` package; it fetches at run time and the app is offline.

| Style | Size / line | Weight | Use |
|---|---|---|---|
| `display` | 32 / 40 | 600 | Home title, completed-picture title |
| `title` | 22 / 28 | 600 | Screen titles |
| `heading` | 18 / 24 | 600 | Section headers, dialog titles |
| `body` | 16 / 24 | 400 | Body text, list rows |
| `label` | 14 / 20 | 500 | Buttons, tabs, chips |
| `caption` | 12 / 16 | 500 | Progress counts, footnotes |

Rules:

- 12px is the smallest text outside the board.
- Sentence case everywhere. No all-caps, no exclamation marks.
- Numbers that change or line up (progress "3 / 9", clue numbers) use tabular figures: `FontFeature.tabularFigures()`.
- All text outside the board follows the OS text size. Layouts must hold at 2× scale: text wraps, rows grow, nothing clips.
- Vietnamese stacks diacritics (for example "Ễ"); do not set line height below the table values.

## 7. Space, shape, size

- **Spacing** (4px grid): `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 24, `2xl` 32, `3xl` 48. Screen side margin: 16. Gap between cards: 12.
- **Radius**: `md` 8 for buttons and cards, `lg` 16 for dialogs and sheets, `none` on the board and on pixel pictures. Pixel art is never clipped to rounded corners.
- **Elevation**: none. Layers are separated by a 1px `outline` border or by the `surface` / `surfaceRaised` step. Dialogs sit on `scrim`.
- **Touch targets**: 48×48 minimum for every control outside the board grid. Icons are 24.
- **Focus**: 2px `accent` ring, for keyboard and switch access.

## 8. The board

The only custom component. Geometry tokens are under `board.*`.

### 8.1 Layout

```
┌────────┬──────────────────────┐
│ corner │  column clues (top)  │
├────────┼──────────────────────┤
│  row   │                      │
│ clues  │        grid          │
│ (left) │                      │
└────────┴──────────────────────┘
        [ fill | X ]  undo  redo  hint
```

- The board spans the screen width minus `board.margin` (8) on each side.
- Row clue strip width = (largest clue count in any row) × `clueSlotRatio` (0.7) × cell size. Column strip height is the same rule with columns.
- Cell size = available width ÷ (columns + strip width in cells), rounded down to a whole pixel.
- Example (estimate): 360px-wide phone, 15×15 puzzle, at most 5 clues in a row → cell ≈ 18px, clue number ≈ 11px at 1× zoom. At 3× zoom the cell is ≈ 55px.

### 8.2 Cells and lines

| Element | Spec |
|---|---|
| Empty cell | `surface`, no fill |
| Filled cell | Solid `board.cellFilled` square covering the whole cell, no inset, no radius |
| X mark | Two diagonal strokes, `board.cellX`, 1.5px, round caps, starting 30% of the cell in from each corner |
| Thin line | 1px `board.line` |
| Major line | 1.5px `board.lineMajor`, every 5th line and the outer border |
| Clue number | Inter 600, tabular, size = 0.6 × cell size, color `board.clue`. Row clues right-aligned, column clues bottom-aligned |

On a 5×5 puzzle the only major lines are the border.

### 8.3 Hint

- Each deducible row or column gets a band of `accentTint` across the full line **and** its clue strip.
- A solid `accent` bar, 3px wide, marks the outer end of the band in the clue strip. The bar is the non-color signal.
- The band fades in over `duration.base` and stays until the next stroke.
- Board with a mistake: no band. A `SnackBar` shows "There is a mistake on the board" for 4 seconds. Neutral styling, not `danger`.

### 8.4 Zoom

- Range 1×–3×. Clue strips scale with the grid and stay pinned to the edges.
- Line widths do not scale; they stay 1px and 1.5px at every zoom.

### 8.5 Toolbar

Height 64. Five controls, each 48×48 or larger, evenly spaced:

| Control | Icon (`Icons.*`) | States |
|---|---|---|
| Fill / X | `square`, `close` | Two-segment toggle. Selected: `accentTint` background, `accent` icon. Other: `textMuted` icon |
| Undo | `undo` | Disabled (`textDisabled`) when the stack is empty |
| Redo | `redo` | Disabled when the stack is empty |
| Hint | `lightbulb_outline` | Always enabled |

Every control has a tooltip and a semantic label in vi and en.

## 9. Other components

All are stock Material 3 widgets styled through the theme. Only the points that differ from the defaults are listed.

| Component | Widget | Spec |
|---|---|---|
| Primary button | `FilledButton` | Height 48, radius 8, `accent` / `onAccent`, `label` style. One per screen at most |
| Secondary button | `OutlinedButton` | Height 48, radius 8, 1px `textMuted` border, `text` label |
| Text button | `TextButton` | `accent` label. For "Restore purchases", "Cancel" |
| Icon button | `IconButton` | 48×48, 24 icon, `text` color |
| Card | `Card` | `surfaceRaised`, 1px `outline`, radius 8, no shadow, padding 12 |
| Tabs | `TabBar` | `label` style; selected `text` with a 2px `accent` indicator; unselected `textMuted` |
| Settings row | `ListTile` | Min height 56; `body` title; optional `caption` subtitle in `textMuted` |
| Switch | `Switch` | On: `accent` track. Off: `surfacePressed` track with `textMuted` border |
| Choice of 2–3 | `SegmentedButton` | Theme (light / dark / paper), language (vi / en). Selected: `accentTint` |
| Dialog | `AlertDialog` | `surfaceRaised`, radius 16. Destructive confirm uses a `danger` filled button |
| Message | `SnackBar` | `text` background, `surface` text (inverted), radius 8, 4 seconds |
| Progress | `LinearProgressIndicator` | 4px high, `accent` on `surfacePressed`. Always paired with a count such as "3 / 9" |

### Puzzle card (Library, single puzzles)

Square card. Unsolved: puzzle size in `heading` ("15×15"), centered. In progress: the same plus a thin progress bar. Solved: the black-and-white picture drawn with `board.cellFilled` on `surfaceRaised`. Locked: a `lock_outline` icon (24, `textMuted`) in the top-right corner; the card is otherwise unchanged and not dimmed.

### Mosaic card and mosaic view

- The picture is a grid of pieces separated by 1px `outline` lines.
- Unsolved piece: `surfacePressed`. Solved piece: its black-and-white pixels. Piece in progress: `surfacePressed` with a 2px `accent` border.
- Caption under a mosaic card: title in `label`, "3 / 9" in `caption` `textMuted`.
- Complete mosaic: the color PNG replaces the pieces. Scaling uses nearest-neighbor so pixels stay sharp.
- Locked mosaic: same lock icon rule as puzzle cards. The silhouette of unsolved pieces is never shown for a locked picture.

### Complete screen

Picture centered, title in `display`, one primary button ("Next piece" or "Next puzzle"), one text button back to the mosaic or library. No score, time, stars, or praise text.

### Paywall

One `surfaceRaised` card: title in `title`, three or four plain `body` lines saying what unlocks, the store's price string in `heading`, a primary button "Unlock everything", a text button "Restore purchases". No countdowns, crossed-out prices, or "best value" tags.

### Album

Two-column grid of completed pictures, 12 gap, each with its title in `label`. Tap opens the picture full width on `surface`.

## 10. Icons

Flutter's built-in Material icons, outlined variants where they exist, 24px, colored `text` or `textMuted`. No custom icon set in the MVP. An icon never appears without a tooltip and semantic label, except when it sits next to visible text that says the same thing.

## 11. Motion, sound, haptics

| Token | Value | Use |
|---|---|---|
| `duration.fast` | 120ms | Cell fill, press feedback |
| `duration.base` | 200ms | Hint band, tabs, switches |
| `duration.slow` | 400ms | Page transitions, black-and-white to color reveal |
| `duration.pieceDrop` | 800ms | Solved piece drops into the mosaic |
| `easing.standard` | `cubic-bezier(0.2, 0, 0, 1)` | Everything that moves on screen |
| `easing.enter` | `cubic-bezier(0.05, 0.7, 0.1, 1)` | Elements arriving (piece drop, dialogs) |

- All durations become zero when the Effects switch is off **or** the OS asks for reduced motion (`MediaQuery.disableAnimations`).
- Nothing loops, bounces, or plays on its own.
- Haptics (when the switch is on): `HapticFeedback.selectionClick` per cell changed in a stroke; `HapticFeedback.mediumImpact` once on puzzle complete. Nothing else.
- Sound (when the switch is on): `SystemSound.click` on cell change. See `../system_design/system-design.md` section 11 for the limit.

## 12. Accessibility

- Contrast: section 4.2.
- Touch targets: 48px everywhere except board cells (exception G11).
- Text scaling: everything except clue numbers (exception G11). Clue numbers grow with zoom, up to 3×.
- Color is never the only signal: the hint has an edge bar, locks have an icon, the selected tool has a filled background, progress has a count.
- Reduced motion is honored (section 11).
- Screen readers: all screens and controls outside the grid are labeled. **The grid itself is not playable by screen reader in the MVP.** This is a known limit, not a design goal.

## 13. Open items

- The picture-palette check is a simulation; no color-blind player has tested it.
- Cell and clue sizes in section 8.1 are estimates; confirm on a ≤ 6-inch device in T08.
- The `ColorScheme` mapping (section 4.3) needs a check against the real widgets in T02.
- Inter's three static files add to the bundle size; the amount has not been measured.
- No app icon, logo, or store-screenshot style is defined yet.
