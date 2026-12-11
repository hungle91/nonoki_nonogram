# MVP spec — Nonoki: quiet nonogram (nonogram-no-ads)

Source: [validation.md](validation.md) (GO 2026-12-10, money gate rests on an estimate), [signals.md](signals.md).
No one-pager `ideas/nonogram-no-ads.md` yet; keywords and differentiators come from signals + validation.
Detailed feature table (how each works, free / Pro): [features.md](features.md).
System design (architecture, data formats, solver, purchases): [system-design.md](system-design.md). Where the two differ, that file wins.

## 1. MVP goal

Let nonogram players solve a whole large puzzle on a phone without mis-taps, penalties, or interruptions, then pay once to unlock all puzzles.
**Primary action:** finish a puzzle (event `puzzle_complete`).

## 2. Differentiators (re-assessed 2026-12-11)

### 2.1 The old version wasn't enough to make players switch apps
The 2026-12-10 spec relied on zoom, undo, no lives, hints, no ads. After also reading the 4–5 star reviews of 6 competitors
([`reviews-2026-12-11-all-stars.md`](data/reviews-2026-12-11-all-stars.md), ~2,200 reviews, raw keyword counts):
- Those are **hygiene features**: missing, they get criticized; present, they get praised for controls (Galaxy: 68 reviews at 4–5 stars mention controls), but they are rarely why players stay for years. Someone who has played Katana or Nonogram.com for years won't abandon their progress just because another app has zoom.
- **What keeps players is the "content + meaning" layer around the puzzle**, not the tools:
  - Meow Tower (170,895 ratings, 4.77): **221/516** reviews at 4–5 stars mention cats, story, room decorating. "I like that the narrative and decorating gives the game more content." — https://play.google.com/store/apps/details?id=com.grapetree.meowtower&hl=en&gl=us
  - Nonograms Katana: 42 reviews at 4–5 stars mention quests/story, plus very large puzzles: "the biggest puzzles I've seen (55x75…)" — https://play.google.com/store/apps/details?id=com.ucdevs.jcross&hl=en&gl=us
  - CrossMe Color Premium: 61 reviews at 4–5 stars mention buying/worth the money; one review says explicitly it's because of the "mega" puzzles: "It's hard to find games of this genre that have the "mega" puzzles" — https://play.google.com/store/apps/details?id=com.mobiledynamix.crossmecolor.premium&hl=en&gl=us
- **Two contradictions none of the 6 competitors fully resolves**: players want large puzzles ("mega/huge/large/bigger": 59 mentions) but large puzzles on a phone cause mis-taps ("zoom": 63 mentions). And they want to play in the evening but the main app has no dark background ("dark mode/night mode": 46 mentions), for example "I would upgrade to 5 stars if there was a dark mode!" — https://play.google.com/store/apps/details?id=com.easybrain.nonogram&hl=en&gl=us

Mention counts include both praise and requests; they merge the ≤ 3 star reviews from yesterday ([`reviews-2026-12-10-low-stars.md`](data/reviews-2026-12-10-low-stars.md)) with today's 4–5 star reviews.

### 2.2 Three main differentiators
1. **Mosaic pictures (new gameplay, retention)**: each large picture, 30×30 → 45×45, is cut into 4–9 pieces of 15×15. Each piece is an ordinary nonogram puzzle that fits a phone screen. Solving a piece makes it appear in the picture; when all pieces are done the picture turns to full color and goes into the **Album**.
   - Resolves the contradiction "want large puzzles but play on a phone": the "mega puzzle" feeling of CrossMe/Katana without zooming a 45×45 grid.
   - A collection layer like Meow Tower but **with no virtual currency, events, or timers** (users criticize gamification in Nonogram.com): the only reward is the picture.
   - Not yet checked whether any competitor does exactly "15×15 pieces assembling a large picture"; Katana/CrossMe have very large puzzles but as a single grid.
2. **Themed pictures, including Vietnam**: the first set contains Vietnamese scenes and objects (Hoi An lantern, áo dài, nón lá, bánh chưng, phở, xích lô…) and an international themed set (cats, flowers, sea…). Vietnamese players find it familiar; foreign players find it novel. The cost is only in drawing content, no extra code. Not yet checked whether competitors have a Vietnam picture set.
3. **Comfortable finger play, day and night** (bundles the hygiene features into one clear promise):
   - Two-finger zoom/pan, sticky clue numbers, drag to fill a whole line.
   - Unlimited undo, placing an X is never penalized, no lives.
   - **3 themes: light, dark, paper (sepia)**; large high-contrast clue numbers, color-blind-safe picture colors.
   - Logic hint: highlights rows/columns that can still be deduced, without revealing the answer.

**One-line positioning:** Nonoki is a nonogram that assembles big pictures from finger-sized pieces, with a dark mode, no ads, pay once.

### 2.3 Graphics
- Style: minimal, flat, lots of white space; the grid and numbers are the center. Color appears only when a picture is completed (black and white → color), so the moment of finishing a picture feels rewarding.
- The only animation worth investing in: a just-solved piece "drops" into place in the big picture (≤ 1 second, can be turned off).
- No characters, no text story: that's where Meow Tower is already strong and costly to draw; Nonoki doesn't compete there.

### 2.4 Not chasing (competitor is stronger, or violates a filter)
- Puzzle volume: CrossMe "almost 2000 puzzles", Katana has user-made puzzles. Nonoki won't win on quantity.
- User-created and shared puzzles (27 mentions): needs content moderation → hard filter.
- Story, characters, room decorating: over the MVP hour budget.
- Color puzzles: after the MVP if the numbers are good.

### 2.5 MVP scope (5 features)

1. **Comfortable play board**: fill / X / drag to fill a line; two-finger zoom and pan; sticky clue numbers; unlimited undo / redo; placing an X never costs a life.
2. **Mosaics + Album**: ~20 large pictures, each with 4–9 pieces of 15×15 (~150 pieces), plus ~100 single puzzles 5×5 → 15×15 for warm-up. Completed pictures are colored and saved to the Album.
3. **Logic hint**: highlights rows/columns where at least one more cell can be deduced.
4. **Light / dark / paper themes**, every sound, haptic, and effect can be turned off; "daily puzzle" picked from the single-puzzle library; progress saved on device, file export/import.
5. **One-time purchase unlocks all**: free 30 single puzzles + the first 2 mosaics (one Vietnamese, one international) + the daily puzzle. No ads anywhere.

### Not in the MVP
- Ads in any form (contradicts the main keyword).
- Color puzzles (nonogram color), any single grid > 15×15 (large pictures go through mosaics), on-device random puzzle generation.
- "Error check" button (cut to buy time for mosaics; logic hint is enough).
- Accounts, cloud sync, leaderboards, Play Games / Game Center achievements.
- Events, virtual currency, minigames, daily rewards (users criticize gamification).
- Creating puzzles from user photos, sharing puzzles.
- Widgets, play-reminder notifications.
- Dedicated tablet/iPad version (only needs to run; flexible layout).

## 3. Screens & flows

| # | Screen | Contents |
|---|---|---|
| S1 | Home | "Continue" button (most recent unfinished piece/puzzle), "Daily puzzle", "Mosaics", "Single puzzles"; Album and settings icons |
| S2 | Library | Tab "Mosaics": large picture cards showing solved pieces, % complete, locked pictures with a lock icon. Tab "Single puzzles": grid of cards by size (5×5, 10×10, 15×15) |
| S2b | Mosaic | Large picture divided into piece cells; tap a piece to solve it; solved pieces show a black-and-white image |
| S3 | Play board | Grid + clue numbers; toolbar: fill / X / undo / redo / hint; two-finger zoom |
| S4 | Complete | The piece/puzzle is revealed; for a piece: animation of the piece dropping into the large picture; when all pieces are done the picture turns to color and goes into the Album. "Next piece" / "Next puzzle" button |
| S7 | Album | Completed pictures (in color); tap to view large |
| S5 | Unlock (paywall) | One-time purchase, restore purchases; opened from a locked puzzle or settings |
| S6 | Settings | Language vi/en, light/dark/paper theme, sound, haptics, effects (all can be turned off), export/import progress, restore purchases |

**Main flow:** open app → S1 → "Mosaics" → S2b pick a piece → S3 solve (zoom, fill, undo, hint) → S4 piece drops into the picture → "Next piece". Side flow: "Daily puzzle" / "Single puzzles" → S3 → S4.
**Purchase flow:** S2 tap a locked puzzle → S5 → buy → puzzle unlocks, back to S3.

## 4. Technical

- Flutter, package id **`com.xocami.nonoki`**.
- Bilingual vi/en: `flutter_localizations` + ARB (`lib/l10n/app_vi.arb`, `app_en.arb`).
- Local storage:
  - Settings: `shared_preferences`.
  - Progress: a single JSON file in the app directory (`path_provider`). The same file is used for export/import (`share_plus` to export, `file_picker` to import). No DB needed: ~300 puzzles × cell state is small.
- Puzzles: one file `assets/puzzles/catalog.json`, generated **at build time** by a Dart script in `tool/`. Mosaics: the script takes a large image (30×30, 30×45, 45×30 or 45×45), cuts it into 15×15 pieces, and checks each piece. Each picture comes with a color version shown on completion. Acceptance rule: **the line solver alone must solve the puzzle fully** (line-solvable guarantees exactly one solution; a unique puzzle that needs guessing is not accepted). If a puzzle or piece fails, or a piece is blank or fully filled, the script **reports it and stops**; it never drops one silently. Fix the image or remove it from the manifest by hand. This avoids generating/checking puzzles on the device (the main hour risk in validation). Source pixel art: hand-drawn or a CC0-licensed image set (record the source in the repo).
- Logic hint: reuse that line solver on the current grid state to find rows/columns where a new cell can be deduced.
- IAP: `in_app_purchase`, a single non-consumable product `nonogram_full_unlock`. No RevenueCat because there's only one product and no subscription.
- **No `google_mobile_ads`**: the app has no ads.
- Firebase Analytics + Crashlytics.
- No backend: everything offline. Purchases are verified client-side by `in_app_purchase` (enough at this price).

**No shared shell** (studio owner's decision, 2026-12-11): Nonoki is a standalone project created with `flutter create`. No code is copied from another Xocami app and there is no `xocami_core` package.
- All written new: bilingual ARB, settings screen, light/dark/paper themes, IAP layer, Firebase Analytics/Crashlytics, play board + zoom, line solver, puzzle-generation script, puzzle library, hints, progress export/import.
- State and navigation use Flutter built-ins (`ChangeNotifier`, `Navigator`); no extra package.

## 5. Monetization

- Ads: **none**.
- Non-consumable IAP "Unlock everything" (`nonogram_full_unlock`): unlocks the remaining ~18 mosaics and ~70 single puzzles + every picture set added later.
- The free version must let players **finish at least one picture** before they hit the paywall, so they see the core value before paying.
- Proposed price:
  - en: **$3.99**. Lower than Nonogram Galaxy's ad removal at $5.49 and the "costs 15 dollars" criticized in Nonogram.com; within Nonograms Katana's $0.99 - $5.99 range (competitor prices: [`validation.md`](validation.md), section 3).
  - vi: **49,000 ₫** (estimate by store price tier). Lesson of 2026-12-09 in [`filters.md`](../../filters.md): an app selling at a single price in VN earns only about 25,000–55,000 ₫.
- The paywall appears only when the user taps a locked puzzle or opens it in settings; never mid-game.
- Risk (from validation): revenue/install = purchase rate × price; at $3.99 it needs a purchase rate of ~0.5–1.3% (estimate) to reach $0.02–0.05/install. Track weeks 1–4 in `metrics.md`.

## 6. Measurement events

| Event | When | Parameters |
|---|---|---|
| `first_open` | Recorded automatically by Firebase | – |
| `puzzle_start` | A puzzle is opened | `puzzle_id`, `size`, `is_daily` |
| `puzzle_complete` (primary action) | Puzzle solved | `puzzle_id`, `size`, `seconds`, `hints_used`, `undo_count`, `mosaic_id` (empty for single puzzles) |
| `mosaic_complete` | A picture is fully assembled | `mosaic_id`, `pieces`, `days_to_complete` |
| `album_view` | Album opened | `mosaics_completed` |
| `theme_change` | Theme changed | `theme` (`light` / `dark` / `paper`) |
| `zoom_used` | First zoom within a puzzle | `size` |
| `hint_used` | Hint tapped | `puzzle_id` |
| `locked_puzzle_tap` | Locked puzzle tapped | `puzzle_id` |
| `paywall_view` | S5 opened | `source` (`locked_puzzle` / `settings`) |
| `purchase` | Successful purchase | `product_id`, `price`, `currency` |
| `purchase_restore` | Purchases restored | – |
| `progress_export` / `progress_import` | Progress exported/imported | – |
| `rewarded_ad_view` | Not used (app has no ads) | – |

## 7. Task plan (total UNKNOWN; ceiling 60 because there is no shared shell)

Each task has a checkable output. This table can be handed as-is to Copilot Chat to plan, then assigned to Opencode/Claude Code.

| # | Task | Hours | Output / how to check |
|---|---|---|---|
| T01 | Create project `com.xocami.nonoki` with `flutter create`; write bilingual ARB + settings screen new | UNKNOWN | App runs, has an empty settings screen, switches vi/en |
| T02 | Wire Firebase Analytics + Crashlytics (new, ad-ID collection off), light/dark theme | UNKNOWN | Test event shows up in DebugView |
| T03 | Puzzle model (JSON: size, solution; row/column clues derived from the solution, not stored) + read assets | 1 | Unit test reads 1 sample puzzle |
| T04 | Line solver: deduce one line from clues + state | 3 | Unit test with 10 sample lines, including a contradictory line |
| T05 | Script `tool/gen_puzzles.dart`: pixel image → puzzle; solve with the line solver, report and stop if a puzzle is not fully solved | 3 | Run the script to produce `assets/puzzles/catalog.json`; test that a multi-solution puzzle makes the script fail |
| T06 | Author ~100 pixel images for single puzzles (5×5 → 15×15) + ~20 large pictures (half Vietnam-themed) with color versions, run the script, review | 3 | ≥ 100 single puzzles + ≥ 20 valid mosaics; image-source file |
| T06b | Extend the script: cut large pictures into 15×15 pieces, check each piece, output picture metadata (piece positions, color version) | 1 | Test: a 30×30 picture gives 4 pieces in the right positions; blank, fully filled, and multi-solution pieces are reported |
| T07 | Play board: draw grid + clue numbers (CustomPainter), fill / X by tap | 3 | Can solve a 5×5 puzzle on a real device |
| T08 | Drag to fill a line + two-finger zoom/pan (one gesture handler: one finger fills, two fingers zoom/pan; not `InteractiveViewer`, whose one-finger pan clashes with the fill gesture; needs a device check), sticky clue numbers when zoomed | 3 | 15×15 puzzle on a 6-inch device: taps the right cell at 2× zoom |
| T09 | Unlimited undo / redo; solve detection | 2 | Test: 50 undo steps back to the initial state |
| T10 | Hint highlighting deducible rows/columns (uses T04) | 1 | Test: hint shows only rows that really are deducible |
| T11 | Autosave progress JSON; export/import file | 2 | Uninstall app, reinstall, import file → all progress restored |
| T12 | S1 Home + S2 Library (2 tabs) + daily puzzle | 3 | Flow S1 → S2 → S3 works; the daily puzzle changes by date |
| T12b | S2b Mosaic + S7 Album + piece-drops-into-picture animation (S4) | 3 | Solve the 4 pieces of a 30×30 picture → picture turns to color, appears in the Album; with effects off there's no animation |
| T12c | Paper (sepia) theme + clue-number contrast check in all 3 themes | 1 | Screenshots of 3 themes; clue numbers readable on a 15×15 puzzle |
| T13 | S4 Complete + sound/haptics/effects that can be turned off in S6 | 2 | Turn everything off → no animation/sound remains |
| T14 | Non-consumable IAP (purchase layer written new) + S5 paywall + restore purchases + puzzle locking | UNKNOWN | Test purchase with a Play test account and iOS sandbox; restore works |
| T15 | Attach all events from section 6; translate all strings vi/en | 1 | Every event shows in DebugView; no hardcoded strings left |
| T16 | Icon, screenshots, release build, submit closed test | 1 | Build is on the closed test track |
| | **Total** | **UNKNOWN** (33 hours for the estimated tasks + T01, T02, T14) | |

The earlier 39-hour plan assumed a shared shell (T01 = 2, T02 = 1, T14 = 3). Without it those three tasks need new estimates; to get them, break T01, T02 and T14 down by screen/feature and estimate each part. Ceiling per [`filters.md`](../../filters.md) when there is no shell: 60 hours.
If hours overrun, cut in this order: paper theme (T12c, keep light/dark) → daily puzzle (T12) → reduce mosaics to 10 pictures (T06). **Do not cut mosaics**: they are the main differentiator.

## 8. Launch

### Google Play closed test
If the personal Play account was created after 13/11/2023: a closed test with **≥ 12 testers for 14 consecutive days** is required before applying for production.
- Final build week: recruit 15–20 testers (extra to cover dropouts). Sources: friends/acquaintances on Android; nonogram/picross player groups (posts in [`validation.md`](validation.md), section 5); cross-testing swaps with other indie devs.
- Day 0: push the build to closed test, send the opt-in link.
- Days 1–14: keep ≥ 12 opted-in testers; remind them to open the app twice a week; collect feedback via Google Form.
- Day 15: submit for production (Play review can take a few more days). iOS goes TestFlight → App Store in parallel, not bound by the 14-day rule.

### Store listing
Brand name **Nonoki** (checked 2026-12-11: no clash with any app in top results on Play/App Store US and VN; trademark/domain not checked, must be checked yourself in Play Console and App Store Connect before submitting). The store name contains the phrase "Nonogram No Ads" (IS in autocomplete on Play US/VN, iOS US). The old name "Quiet Picross" was dropped because it clashes with "Nonogram Picross: Quiet Grids" (OmniNative, Play US). If Apple rejects the words "No Ads" in the name, rename to `Nonoki` and move "Nonogram, No Ads, Offline" to the subtitle.

The en and vi blocks below are the actual store copy for each locale, so the vi block is intentionally kept in Vietnamese.

**en**
- Name: `Nonoki: Nonogram No Ads`
- Short description: Build big pictures from finger-sized nonograms. Dark mode. No ads, ever.
- Long description:
  > A quiet nonogram (picross) app for people who just want to solve.
  > • Mosaic pictures: every big picture is split into 15×15 pieces that fit your phone. Solve a piece, watch it drop into place, complete the picture and keep it in your album.
  > • Picture sets you won't see elsewhere, including scenes from Vietnam: Hoi An lanterns, ao dai, street food.
  > • Light, dark and paper themes for playing in bed.
  > • Zoom and pan with two fingers. No more tapping the wrong square.
  > • Unlimited undo and redo. Placing an X never costs you anything; there are no lives.
  > • Smart hints highlight rows and columns you can still solve by logic, instead of revealing answers.
  > • 20 mosaic pictures plus 100 single puzzles, each piece with exactly one solution.
  > • A daily puzzle, fully offline.
  > • No ads. No events, coins or pop-ups. Turn off every sound and effect.
  > Play 30 puzzles, 2 full mosaic pictures and the daily puzzle for free. Unlock everything with a single one-time purchase.
- Screenshot captions:
  1. Big pictures, finger-sized pieces
  2. Complete a picture, keep it in your album
  3. Scenes from Vietnam and around the world
  4. Dark mode for late-night solving
  5. Unlimited undo, no lives
  6. No ads. Ever.
  7. One purchase unlocks everything

**vi**
- Name: `Nonoki: Nonogram No Ads`
- Short description: Ghép tranh lớn từ những đề nonogram vừa ngón tay. Có chế độ tối. Không quảng cáo.
- Long description:
  > Nonogram (picross) yên tĩnh cho người chỉ muốn giải đố.
  > • Tranh ghép: mỗi bức tranh lớn chia thành các mảnh 15×15 vừa màn hình điện thoại. Giải xong mảnh nào, mảnh đó rơi vào tranh; đủ mảnh thì tranh hiện màu và vào Album.
  > • Bộ tranh riêng, có cả cảnh Việt Nam: đèn lồng Hội An, áo dài, nón lá, món ăn đường phố.
  > • Giao diện sáng, tối và giấy, chơi buổi tối không chói mắt.
  > • Phóng to, kéo lưới bằng hai ngón, hết chạm nhầm ô.
  > • Hoàn tác không giới hạn. Đánh dấu X không bao giờ bị trừ mạng, vì không có mạng.
  > • Gợi ý thông minh: tô sáng hàng/cột còn suy ra được bằng logic, không lộ đáp án.
  > • 20 tranh ghép và 100 đề lẻ, mỗi mảnh đúng một lời giải.
  > • Đề mới mỗi ngày, chơi offline hoàn toàn.
  > • Không quảng cáo, không sự kiện, không tiền ảo. Tắt được mọi âm thanh và hiệu ứng.
  > Miễn phí 30 đề, 2 tranh ghép trọn vẹn và đề hôm nay. Mua một lần để mở toàn bộ.
- Screenshot captions:
  1. Tranh lớn, mảnh vừa ngón tay
  2. Ghép xong tranh, lưu vào Album
  3. Cảnh Việt Nam và khắp thế giới
  4. Chế độ tối cho buổi đêm
  5. Hoàn tác thoải mái, không mất mạng
  6. Không quảng cáo. Không bao giờ.
  7. Mua một lần, mở tất cả

## 9. Definition of done (before submitting to the stores)

- [ ] Main flow S1 → S3 → S4 works on 1 small Android device (≤ 6 inch) and 1 iPhone.
- [ ] A 15×15 puzzle can be solved with fingers while zoomed, with no mis-taps.
- [ ] No ad SDK in the build (check `pubspec.lock`).
- [ ] Every puzzle in assets passes the unique-solution check (script runs in CI or before build).
- [ ] Purchase and restore work with a Play test account and iOS sandbox; losing the network doesn't lose the purchased state.
- [ ] Export → uninstall app → reinstall → import: all progress restored.
- [ ] All strings exist in vi + en; changing language needs no restart.
- [ ] Turning off sound, haptics, effects in settings leaves no animation/sound.
- [ ] The free version can fully assemble 2 pictures without hitting the paywall; the completed picture shows color and goes into the Album.
- [ ] 3 themes light/dark/paper: clue numbers readable on a 15×15 puzzle.
- [ ] Section 6 events show in Firebase DebugView; Crashlytics receives a test crash.
- [ ] Privacy policy (Analytics, Crashlytics), Data safety (Play), App Privacy (iOS) filled in.
- [ ] Store listing vi/en, 7 screenshots, icon, age rating (not targeting children under 13).
- [ ] Play closed test: ≥ 12 testers, full 14 days (if applicable).
