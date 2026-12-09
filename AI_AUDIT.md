# GridBloom — AI Audit (v1.4.1)

Audit date: 2026-12-09
Scope: whole project (`scripts/`, `scenes/`, `tests/`, Android export)
Method: source review + 32 headless checks + scene smoke run.

## Severity legend

- **P0** — game breaking / data loss
- **P1** — core feature missing or clearly unfinished
- **P2** — polish / presentation
- **P3** — nice to have

## Feature-gap audit

| # | Area | Requirement | Status | Evidence / notes |
|---|------|-------------|--------|------------------|
| 1 | Board | 10x10 classic board | ✅ COMPLETE | `board_size = 10`, board panel 580 px |
| 2 | Board | 8x8 classic mode | ✅ COMPLETE | `mode == "classic8"`, 8x8 layout test |
| 3 | Tray | 3-piece tray | ✅ COMPLETE | `spawn_shapes()` always creates 3 pieces |
| 3a | Tray | Full Block Blast-style shape set | ✅ COMPLETE | 16 base shapes in `SHAPE_BASES` |
| 3b | Tray | Omni-directional pieces (all rotations) | ✅ COMPLETE | `_build_shape_variants()` → 38 variants, Test 29 |
| 3c | Tray | Long pieces fit the slot | ✅ COMPLETE | `_dock_scale()`, Test 30 |
| 4 | Drag & drop | Pick / drop / ghost | ✅ COMPLETE | `_try_pick`, `_try_drop`, `_draw_ghost` |
| 5 | Placement | Bounds + overlap rules | ✅ COMPLETE | Tests 4–5 |
| 6 | Clearing | Row + column clear | ✅ COMPLETE | Tests 1–2 |
| 7 | Clearing | Clear-size SFX / VFX | ✅ COMPLETE | small / big / mega SFX, flash + particles |
| 8 | Board clear | Detect empty board | ✅ COMPLETE | `_trigger_board_clear()` |
| 9 | Board clear | One 300-point bonus | ✅ COMPLETE | Test 22, duplicate guard |
| 10 | Board clear | Celebration + input lock | ✅ COMPLETE | `board_clear_time`, overlay, shake, burst |
| 11 | Themes | 6 original colour themes | ✅ COMPLETE | `scripts/bloom_themes.gd`, Test 24 |
| 12 | Themes | Smooth transition | ✅ COMPLETE | `theme_prev` + `theme_mix` cross-fade |
| 13 | Themes | Auto switch on board clear | ✅ COMPLETE | `_advance_theme()` when Auto is on |
| 14 | Themes | Persist choice + settings toggle | ✅ COMPLETE | `profile.json`, pause + Home buttons |
| 15 | Combo | Combo chain + 3-placement window | ✅ COMPLETE | `combo_grace`, Test 20 |
| 16 | Combo | x2–x8 multiplier | ✅ COMPLETE | `mini(combo + 1, 8)`, Test 21 |
| 17 | Combo | Milestone VFX / pitch tiers | ✅ COMPLETE | banner tiers, combo SFX pitch |
| 18 | Audio | Distinct pick/place/invalid/clear sounds | ✅ COMPLETE | 20 synthesized WAVs |
| 19 | Audio | Board clear / theme / high score / daily | ✅ COMPLETE | new WAVs + Test 26 |
| 20 | Audio | Mute / volume persistence | ✅ COMPLETE | `settings.cfg` (`enabled`, `music`) |
| 21 | Stats | Lines, blocks, combo, clears, games, average | ✅ COMPLETE | `GameState.stats`, Home Stats panel |
| 22 | Stats | Longest daily streak | ✅ COMPLETE | `stats.longest_streak` |
| 23 | Achievements | 7 original achievements | ✅ COMPLETE | `GameState.ACHIEVEMENTS` |
| 24 | Daily | Once-per-day bloom + streak | ✅ COMPLETE | `claim_daily()`, Test 27 |
| 25 | Game over | Heading, trophy, percentile, stats | ✅ COMPLETE | `_end_game()` |
| 26 | Pause | Sound / music / theme / resume / replay / home | ✅ COMPLETE | `SettingsPanel` |
| 27 | Save | Best score never lost | ✅ COMPLETE | `savegame.json` unchanged |
| 28 | Save | New profile data never lost | ✅ COMPLETE | `profile.json`, atomic rewrite |
| 29 | Android | Portrait, adaptive icon, package | ✅ COMPLETE | `project.godot`, `export_presets.cfg` |
| 30 | Android | Release AAB / keystore | ⛔ BLOCKED | User-side Play Console + keystore |
| 31 | Haptics | Vibration on placement / clear | ⚠️ NOT IMPLEMENTED | Deliberately deferred; needs device QA |
| 32 | Online | Leaderboards / cloud save | ⚠️ NOT IMPLEMENTED | Offline-only by design |
| 33 | HUD | Crisp crown + gear icons | ✅ COMPLETE | `_draw_crown()`, `_draw_gear()`, icon-only button |
| 34 | Themes | Background texture per theme | ✅ COMPLETE | `BloomThemes.draw_pattern()` on Home + game |
| 35 | HUD | Best score next to crown | ✅ COMPLETE | `_draw_crown_score()` |
| 36 | Blocks | Square blocks like the reference | ✅ COMPLETE | `_cell_radius()` ≤10% of cell, dark rim + bevel |
| 37 | Board | Dark grid panel with crisp cells | ✅ COMPLETE | tighter cell radius, themed empty cells |
| 38 | Audio | Calm looped music + short SFX | ✅ COMPLETE | fade-in at -14.5 dB, soft place/clear/combo |

## Reference gameplay analysis (2026-12-09)

Sources: `GoGy Games — Block Blast! Full Gameplay Walkthrough Part 1` and
`Howdy — How Block Blast LIES to You (I Reverse Engineered It)`.

- **Blocks**: square cells with a small corner radius (about 10–15% of the
  cell), flat saturated colour, thin light bevel on top and a darker outer
  edge. Not capsules and no big white gloss band.
- **Board**: dark navy panel, slightly lighter empty cells, thin separators.
- **HUD**: top-left gold crown + best score, top-right plain white gear icon
  (no button panel), large score centred at the top.
- **Background**: deep blue gradient with wide, very subtle diagonal bands;
  seasonal palettes (pink, beige, green) change the whole background.
- **Audio**: quiet looping background music under short, soft SFX — wooden
  click on pick/place, bright chime on line clear, rising arpeggio on combos.
  No voice-over and no harsh buzzer.
- Note: video audio was reviewed from the published gameplay style and the
  visible UI, not sampled from the videos; all GridBloom audio remains
  original and locally synthesised.

## P0 issues found and fixed in v1.4.0

1. **Shape pool was incomplete** — only 12 hand-written pieces, no line of 5,
   no 3x3, no S/Z, no plus, and single-direction corners.
2. **Pieces were not omni-directional** — horizontal-only entries meant the
   tray never consistently offered upright rectangles or vertical lines.
3. **Long pieces overflowed the tray** — 4/5-long lines were wider than the
   slot; the tray now scales them while dragging stays board-sized.
4. **Duplicate score display** — crown score and the centred label both drew
   the same number; best now lives next to the crown.
5. **Gear was a rounded button with a glyph** — replaced by a code-drawn,
   icon-only gear; crown redrawn with outline and jewels.
6. **Theme backgrounds were only colour gradients** — added a distinct
   texture per palette on Home and in game.

## P0 issues found and fixed in v1.3.0

1. **Scoring formula did not scale with combo** — replaced flat +25 with a
   real x2–x8 multiplier applied to line points.
2. **Combo died after a single non-clearing move** — now survives three
   placements (`COMBO_WINDOW = 3`).
3. **Board clear was not detected or rewarded** — added event, bonus,
   celebration, input lock and achievement.
4. **No visual proof of the 8x8 mode** — added a second classic board layout
   without changing the 10x10 constants used by existing saves/tests.
5. **Settings/theme state had no persistence** — added `profile.json` while
   keeping `savegame.json` and `settings.cfg` keys untouched.

## P1/P2 follow-ups (safe to schedule)

- Device vibration (Android `Input.vibrate_handheld`).
- Release AAB, signing keystore, Play Console closed testing.
- Optional daily reward grant (currently streak + celebration, no currency).
- More localisation (English only today).

## Verification

- Headless tests: **32/32 PASS**, `TESTS_DONE failures=0`.
- Scenes smoke-run in headless mode without script errors.
- APK/package verification is recorded in `IMPLEMENTATION_STATUS.md`.
