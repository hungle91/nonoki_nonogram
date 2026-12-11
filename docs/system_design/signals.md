# Signals — nonogram no ads (2026-12-10)

Source: `/idea-signals nonogram no ads`. Store data: [`signals/store-2026-12-10-nonogram.json`](../../signals/store-2026-12-10-nonogram.json), `-nonogram-color.json`, `-picross-no-ads.json`, `-griddlers.json`.
Reviews ≤ 3 stars for 5 competitors: [`reviews-2026-12-10-low-stars.md`](data/reviews-2026-12-10-low-stars.md).
The competitor list was shown to the studio owner; the owner moved on to `/idea-score` without changing the list.
last30days: skipped (no plan to sell a subscription). Vietnamese community: none yet.

Store verdict labels (from `tools/store_research.py`, originally Vietnamese): "Moderate competition" = Cạnh tranh vừa; "Gap exists" = Có khe hở; "Red ocean" = Đại dương đỏ; "Low demand" = Cầu thấp.
Quotes are kept in their original language; Vietnamese quotes carry an English gloss in brackets.

### Can't zoom large grids, mis-taps
- Problem: hard/expert grids are too small, causing mis-taps and lost lives.
- Who has it: players of large puzzles, people with big fingers or poor eyesight.
- Evidence: "there is no option to zoom in, and that's objective bad design because the grid is so tiny you need a stylus" — https://play.google.com/store/apps/details?id=com.easybrain.nonogram&hl=en&gl=us ; "cần thêm chức năng zoom" [need to add a zoom feature] — https://play.google.com/store/apps/details?id=com.easybrain.nonogram&hl=vi&gl=vn
- Source: store reviews
- Market: global + VN
- Type: requested feature
- Current solution & weakness: Nonogram.com has no zoom/pan; Nonogram Galaxy can't adjust cell size.

### Progress lost when changing device
- Problem: no account/backup, a new device means starting from level 1.
- Who has it: long-time players.
- Evidence: "No sync STILL?! It's almost 2027. I've been playing this game since 2020. I got a new phone and all my progress is lost" — https://play.google.com/store/apps/details?id=com.easybrain.nonogram&hl=en&gl=us
- Source: store reviews
- Market: global
- Type: requested feature
- Current solution & weakness: Nonogram.com has no sync yet.

### No undo
- Problem: a mis-filled cell can't be fixed.
- Who has it: all players.
- Evidence: "NO UNDO OPTION!! ... there's NO WAY TO CHANGE IT even by retapping the square" — https://apps.apple.com/us/app/nonogram-logic-number-games/id1530781272
- Source: store reviews
- Market: global
- Type: requested feature
- Current solution & weakness: Nonogram - Logic Number Games (rank 1 on iOS US "nonogram no ads") has no undo (2 reviews).

### Useless hints, want smarter hints
- Problem: the hint only marks one X in a corner, or requires watching an ad.
- Who has it: players of hard puzzles.
- Evidence: "if there was an option to highlight all rows where some blocks can be solved it would help a lot for larger puzzles" — https://play.google.com/store/apps/details?id=com.gmail.joystudio808.nonogram&hl=en&gl=us ; "Please add this feature [error checking]" — same link
- Source: store reviews
- Market: global
- Type: requested feature
- Current solution & weakness: Nonograms Katana hints "a cross somewhere in the corner"; Nonogram Galaxy sells an ad-removal pack but still forces ads to get hints.

### Want a quiet version: no effects, sound, events
- Problem: over-gamification (events, dice minigame, music that can't be turned off).
- Who has it: people who play nonograms to relax / fall asleep.
- Evidence: "I wish you could turn it all off in setting and just have a plain, relaxing game." — https://play.google.com/store/apps/details?id=com.easybrain.nonogram&hl=en&gl=us
- Source: store reviews
- Market: global
- Type: UX
- Current solution & weakness: Nonogram.com added a "rise and dice" event; Katana has no sound when filling.

### Placing a correct X still loses a life
- Problem: the lives rule penalizes correct actions.
- Who has it: players of the small "Nonogram" app (1kpapps).
- Evidence: "placing a cross on a square which should be white (which crosses are for) loses a heart" — https://play.google.com/store/apps/details?id=com.Papps.Nonogram&hl=en&gl=us
- Source: store reviews
- Market: global
- Type: bug
- Current solution & weakness: the only ad-free app in the Play top 10 is WEAK at 2.61.

### Ads after every level, removing ads is expensive
- Problem: ads every level; removing ads costs $15.
- Who has it: free-version players, VN and international.
- Evidence: "it has so many ads and to remove them it costs 15 dollars" — https://play.google.com/store/apps/details?id=com.easybrain.nonogram&hl=en&gl=us ; "Quảng cáo siêu nhiều, cứ chơi xong 1,2 màn là lại có quảng cáo" [Tons of ads, after every 1–2 levels there's another ad] — https://play.google.com/store/apps/details?id=com.easybrain.nonogram&hl=vi&gl=vn
- Source: store reviews
- Market: global + VN
- Type: ads / price
- Current solution & weakness: per the lesson in [`filters.md`](../../filters.md), ad complaints have not been shown to make users switch apps; use as a secondary message.

## Keyword table

| Keyword | Store × market | Suggested | Script verdict | Rank bar |
|---|---|---|---|---|
| **nonogram no ads** (main) | Play US | YES | Moderate competition | 7,019 |
| nonogram no ads | iOS US | YES | Gap exists — **skewed keyword** (top 10 mixes in ad blockers, Meta Ads Manager) | 978 |
| nonogram no ads | Play VN | YES | Red ocean | 40,006 |
| nonogram no ads | iOS VN | NO | Low demand | 0 |
| picross: nonogram, no ads | iOS US | YES | Moderate competition | 1,204 |
| picross: nonogram, no ads | Play US | – | Moderate competition | 3,719 |
| nonogram color | iOS US / Play US | YES | Moderate competition | 2,077 / 3,521 |
| griddlers | iOS US | YES | Moderate competition | 2,585 |
| tranh ô số / giải đố tô ô | iOS VN, US | NO (Play errored) | – | – |

## Competitor table

| App | Store | Rating | Rating count | Downloads | Last updated | Ads | IAP | Reviews ≤ 3 stars |
|---|---|---|---|---|---|---|---|---|
| [Nonograms Katana](https://play.google.com/store/apps/details?id=com.ucdevs.jcross&hl=en&gl=us) | Play | 4.77 | 197,896 | 5,000,000+ | 2026-12-05 | yes | $0.99 - $5.99 | 93 US + 4 VN |
| [Nonogram.com](https://play.google.com/store/apps/details?id=com.easybrain.nonogram&hl=en&gl=us) | Play | 4.57 | 907,467 | 50,000,000+ | 2026-12-02 | yes | $3.99 - $14.99 | 202 US + 107 VN |
| [Nonogram Galaxy - Classic](https://play.google.com/store/apps/details?id=com.gmail.joystudio808.nonogram&hl=en&gl=us) | Play | 4.36 | 43,903 | 1,000,000+ | 2026-11-09 | yes | $5.49 | 98 US + 4 VN |
| [Nonogram - Logic Number Games](https://apps.apple.com/us/app/nonogram-logic-number-games/id1530781272) | iOS | 4.74 | 658 | unknown | 2026-07-16 | – | – | 17 US |
| [Nonogram (1kpapps)](https://play.google.com/store/apps/details?id=com.Papps.Nonogram&hl=en&gl=us) | Play | 2.61 | 145 | 10,000+ | 2026-12-01 | no | no | 30 US |

## Complaint themes

Raw counts by `fetch_reviews.py` keywords, summed over 5 competitors, US + VN:

| Theme | Reviews |
|---|---|
| ads | 325 |
| UX / hard to use | 57 |
| missing features | 42 |
| price / subscription | 25 |
| sync / data loss | 18 |
| bugs / crashes | 16 |

Requested features (counted by hand from the quotes in [`reviews-2026-12-10-low-stars.md`](data/reviews-2026-12-10-low-stars.md)): zoom / adjustable cell size 7; better hints / highlight solvable rows / error check 5; save / sync progress 3; turn off effects, sound, events 3; undo 2.

## Proposed differentiator

A quiet nonogram for large puzzles: two-finger zoom and pan, unlimited undo, a "highlight rows still solvable by logic" hint, placing an X never costs a life, no events/gamification; one purchase unlocks everything, hints included.
