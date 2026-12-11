# Validation — Quiet nonogram for large puzzles (2026-12-10)

Idea: a non-gamified nonogram with zoom/pan, undo, a hint that highlights rows still solvable, placing an X costs no life; one purchase unlocks everything.
Main keyword: **nonogram no ads**. Secondary: "nonogram", "picross: nonogram, no ads". Signals: [`signals.md`](signals.md). No `ideas/` one-pager yet.
Numbers re-run today: [`validation-suggest-2026-12-10.md`](data/validation-suggest-2026-12-10.md), [`validation-store-2026-12-10.md`](data/validation-store-2026-12-10.md), [`validation/nonogram-no-ads-store.json`](../../validation/nonogram-no-ads-store.json).
Revenue per install: **estimate $0.02–0.05**, accepted by the studio owner on 2026-12-10.

Store verdict labels (from `tools/store_research.py`, originally Vietnamese): "Moderate competition" = Cạnh tranh vừa; "Gap exists" = Có khe hở; "Red ocean" = Đại dương đỏ; "Low demand" = Cầu thấp. App strength labels: STRONG = MẠNH, LOW-USE = ÍT DÙNG.

## Verdict: **GO** (money gate rests on an estimate; ranking is harder than tangram)

Passes gates 1–4. Strongest objection: the real bar on Play US is 7,019 ratings, and the iOS US keyword is skewed. A new app lives off the long-tail cluster, not off a top-10 position, for the first few months.

## 1. Demand gate — PASS
- "nonogram no ads" IS in autocomplete on Play VN, Play US, iOS US; NOT on iOS VN — [`validation-suggest-2026-12-10.md`](data/validation-suggest-2026-12-10.md).
- "nonogram" IS present in all 4 store × market combinations.
- Vietnamese keywords ("tranh ô số", "giải đố tô ô") are NOT in iOS autocomplete; Vietnamese users type "nonogram".
- Google Trends: none yet.

## 2. Ranking gate — PASS, with warnings
- Script verdicts ([`validation-store-2026-12-10.md`](data/validation-store-2026-12-10.md)):
  - "nonogram no ads": Play US **Moderate competition** 7,019; iOS US **Gap exists** 978; Play VN Red ocean 40,006; iOS VN Low demand 0.
  - "nonogram": Play US **Moderate competition** 3,596; iOS US **Moderate competition** 6,833; Play VN Red ocean 18,657; iOS VN Low demand 35.
- Objections:
  - **Ranks 1–3 on Play US "nonogram no ads"**: Nonograms Katana (STRONG, 197,896), Nonogram Picross: Quiet Grids (LOW-USE, 94), Nonogram.com (STRONG, 907,470). Two huge STRONG apps, so a new app should aim at **positions 4–10**, where the median is 7,019 ratings. That bar is close to "Red ocean" (10,000).
  - **Unrelated apps — iOS US "nonogram no ads"**: the top 10 includes Meta Ads Manager (53,748), 1Blocker, Adlocked, Freefy (ad blockers), CapySudoku, Block Enigma. Only ~4 apps are nonograms. The "Gap exists" verdict at 978 is **not usable**; too few real nonogram apps to compute a bar. On iOS US only "nonogram" can be relied on (Moderate competition, 6,833).
  - **Is the differentiator requested ≥ 5 times?** **YES.** Zoom / cell size was requested **7 times**, for example: "there is no option to zoom in, and that's objective bad design because the grid is so tiny you need a stylus" — https://play.google.com/store/apps/details?id=com.easybrain.nonogram&hl=en&gl=us ; "cần thêm chức năng zoom" [need to add a zoom feature] — https://play.google.com/store/apps/details?id=com.easybrain.nonogram&hl=vi&gl=vn ; "Wish I could zoom in on the more challenging puzzles" — same US link. Smarter hints / error check: 5 times.
  - Secondary objection: "zoom" won't hold as a gap for long; Easybrain can add it any time. The more durable edge is the "quiet + one-time purchase" package, which a corporate app that lives on ads can't easily copy.

## 3. Money gate — PASS (based on an estimate), model warning
- Gate 0: $50/month ÷ 30 ÷ $0.02–0.05 (estimate) = **33–83 installs/day**.
- Ranks 3–10 on Play US "nonogram no ads": median **~151 installs/day** (lower bound, [`validation/nonogram-no-ads-store.json`](../../validation/nonogram-no-ads-store.json)). Wide range: Nonogram Galaxy ~294, "Nonogram - picture cross" ~213, Nonogram: Picross Logic ~89, but small apps only 0.7–6.1. Median ≥ 83, so PASS.
- Objections:
  - For the keyword "nonogram" on Play US, the median of ranks 3–10 is only **~5.8 installs/day**: mid-pack ranks mix in many small apps. The installs/day range is very skewed; a new app can easily land in the 0.7–6 installs/day group.
  - The $0.02–0.05/install estimate is an ad-style number. This idea sells a **one-time, no-ads purchase**, so revenue/install = purchase rate × price. At a $4.99 price it needs a 0.4–1% purchase rate (estimate) to match. There is no real Xocami figure for purchase rate yet.
- Competitor prices (Play US): Nonogram Galaxy ad removal $5.49; Nonograms Katana IAP $0.99 - $5.99; Nonogram.com $3.99 - $14.99 (review: removing ads "costs 15 dollars"); CrossMe Color Premium (ad-free) $0.99 - $49.99.

## 4. Feasibility gate — PASS, near the ceiling
| Part | Hours (estimate) |
|---|---|
| Puzzle generation + unique-solution check (line solver) | 10 |
| Play board fill/drag + two-finger zoom/pan | 10 |
| Undo + hint highlighting solvable rows | 5 |
| Pixel-art content | 4 |
| Level select | 3 |
| Shared shell: unlock IAP, settings, bilingual | 3 |
| **Total** | **35** (ceiling 40) |
- No part violates the rule "core lives in the Flutter UI": canvas + gestures, offline, no backend.
- Hour risk: unique-solution checking for grids ≥ 20×20 could exceed 10 hours. Fallback: MVP with grids ≤ 15×15 only, or hand-authored puzzles checked at build time.

## 5. Real-people gate (optional, does not block GO)

**5 interview questions:**
1. Which app do you play nonograms/picross on, and for how long?
2. What was the reason the last time you abandoned a nonogram puzzle?
3. What puzzle size do you usually play, and how does your phone screen handle it?
4. Have you ever paid in a nonogram app? For what, and how much?
5. If you could remove one thing from the app you play now, what would it be?

**Vietnamese group post:**
> Có ai mê nonogram (picross, tô ô theo số) giống mình không ạ? Mình muốn hỏi mọi người đang chơi app nào, chơi đề cỡ bao nhiêu, và có gặp khó khăn gì khi chơi đề lớn trên điện thoại không. Ai có app hay thì giới thiệu mình với nhé!
>
> [EN: Anyone else into nonograms (picross, number-guided fill-in) like me? I'd like to ask which app you play, what puzzle size, and whether you have trouble with large puzzles on a phone. If you know a good app, please recommend it!]

**English group post:**
> Nonogram / picross folks: which app are you playing these days, and what made you leave the ones you quit? Especially curious about big grids on a phone: how do you deal with them? And have you ever paid for a nonogram app, and for what?

## Next steps
- `/idea-mvp nonogram-no-ads` to write the MVP spec, if the studio owner wants to build both. Suggested order: tangram first (iOS US bar 364 vs 6,833–7,019).
- After real revenue / purchase rate exists from a Xocami app: re-score the money gate.
