# GridBloom — AI Audit (v1.3.0)

Audit date: 2026-12-09
Scope: whole project (`scripts/`, `scenes/`, `tests/`, Android export)
Method: source review + 28 headless checks + scene smoke run.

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

- Headless tests: **28/28 PASS**, `TESTS_DONE failures=0`.
- Scenes smoke-run in headless mode without script errors.
- APK/package verification is recorded in `IMPLEMENTATION_STATUS.md`.
