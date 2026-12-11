# Feature list — Nonoki (nonogram-no-ads)

Source: [mvp-spec.md](mvp-spec.md) (version 2026-12-11). When the spec changes, update this file at the same time.

**Free / paid principle:** every **play tool** is free and unlimited. Only **content** (mosaic pictures, single puzzles) is locked behind a one-time purchase.
Reason: Nonogram Galaxy gets criticized because users who already paid still have to watch ads to get hints ([`signals.md`](signals.md)). The app has no ads, no virtual currency, no lives, no subscription.

Free = the usable free version. Pro = after buying "Unlock everything".

## 1. Play board

| Feature | How it works | Free / Pro | Screen |
|---|---|---|---|
| Fill a cell | Tap a cell to fill it black; tap again to clear | Free | S3 |
| Mark X | Switch the tool to X, tap a cell to mark it empty. Placing an X anywhere is **never penalized** | Free | S3 |
| Drag to fill a line | Hold and drag a finger along a row/column to fill or X cells in a row; one straight direction only | Free | S3 |
| Zoom / pan grid | Two fingers to zoom (up to ~3×) and pan; one finger still fills | Free | S3 |
| Sticky clue numbers | When zoomed, row/column clue numbers stay pinned to the screen edge | Free | S3 |
| Undo / redo | Unlimited steps within a puzzle | Free | S3 |
| No lives | No hearts/lives; a wrong fill costs nothing, you cannot lose | Free | S3 |
| Solve detection | When the grid matches the solution, go to the Complete screen | Free | S3 → S4 |
| Logic hint | Tap the hint button: highlights rows/columns where at least one more cell can still be deduced by logic. Does not reveal the answer, **unlimited uses** | Free | S3 |
| Autosave | Cell state is saved about 0.5 seconds after the last action and when the app goes to the background; quit and reopen the app and you are exactly where you left off. Undo history is not saved; it is lost when the puzzle is closed | Free | – |

## 2. Content

| Feature | How it works | Free / Pro | Screen |
|---|---|---|---|
| Single puzzles | ~100 puzzles, sizes 5×5, 10×10, 15×15; each has exactly one solution | Free: first **30 puzzles** · Pro: the remaining ~70 | S2 tab "Single puzzles" |
| Mosaic pictures | ~20 large pictures (30×30 → 45×45), each split into 4–9 pieces of 15×15. Each piece is a puzzle; solve pieces in any order | Free: **2 pictures** (1 Vietnamese, 1 international) · Pro: the remaining ~18 | S2 tab "Mosaics", S2b |
| Piece drops into picture | Solve a piece: the piece image (black and white) flies into its place in the big picture, ≤ 1 second | Free | S4 |
| Completed picture | All pieces done: the picture switches from black and white to color | Free (for unlocked pictures) | S4 |
| Album | Review every completed picture in color; tap to view large | Free | S7 |
| Vietnam picture set | About half the pictures are Vietnamese scenes/objects (Hoi An lantern, áo dài, nón lá, bánh chưng, phở…) | Per picture: 1 free, the rest Pro | S2, S2b |
| Daily puzzle | One single puzzle per day, picked from the library by date; also draws from Pro puzzles | Free (even when that puzzle is in the Pro part) | S1 |
| Later picture packs | New picture sets released after launch | Pro (bought once, no extra charge) | S2 |

## 3. Appearance & settings

| Feature | How it works | Free / Pro | Screen |
|---|---|---|---|
| Light / dark / paper theme | Chosen in settings; defaults to the OS setting (light/dark) | Free | S6 |
| Large numbers, high contrast | Applies in all 3 themes; picture colors are color-blind safe | Free | S3 |
| Turn off sound / haptics / effects | Three separate switches; turning off effects removes all animation, including the piece dropping into the picture | Free | S6 |
| Language vi / en | Changes immediately, no restart; defaults to device language | Free | S6 |
| Export progress | Export a JSON file via the system share sheet (save to Drive, send by mail…) | Free | S6 |
| Import progress | Pick an exported JSON file; overwrites current progress (asks for confirmation first) | Free | S6 |
| Share anonymous usage data | Switch that turns Analytics and Crashlytics on or off; on by default, no consent pop-up | Free | S6 |

## 4. Purchase

| Feature | How it works | Free / Pro | Screen |
|---|---|---|---|
| Unlock everything | One purchase (non-consumable `nonogram_full_unlock`): **$3.99** (en) / **49,000 ₫** (vi). Unlocks every picture, every single puzzle, and every picture set added later | – | S5 |
| When the paywall appears | Only when tapping a locked picture/puzzle, or when opened manually in settings. Never pops up mid-game or on app open | – | S2 → S5 |
| Restore purchases | Button in S5 and S6; use after reinstalling or changing device on the same store account | Free | S5, S6 |
| Works offline after purchase | Purchase state is stored on the device; everything stays unlocked without a network | Pro | – |

## 5. Not in the MVP

| Feature | Reason |
|---|---|
| Ads (any kind) | Contradicts the main keyword "nonogram no ads" |
| Virtual currency, events, daily rewards, quests | Users criticize gamification in Nonogram.com |
| Subscription | No recurring value that justifies periodic payment |
| Color puzzles (nonogram color) | After the MVP, if the numbers are good |
| Any single grid > 15×15 | Large pictures go through mosaics |
| Error-check button (mark wrong cells) | Cut to buy time for mosaics |
| Accounts, cloud sync, leaderboards, Play Games / Game Center achievements | Need a backend or out of scope; file export/import replaces them |
| User-created / shared puzzles | Needs content moderation, violates a hard filter |
| Characters, story, room decorating | Over the MVP hour budget; Meow Tower is already strong there |
| Widgets, play-reminder notifications | Out of MVP scope |
| Dedicated tablet/iPad layout | Only needs to run; the layout is flexible |
