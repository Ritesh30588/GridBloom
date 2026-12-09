# GridBloom — Implementation Status

**Version:** 1.4.1 (code 7)
**Branch:** `release/v1.4.1`
**Package:** `com.gridbloom.blockpuzzle` (unchanged)
**Tests:** 32 headless checks, `TESTS_DONE failures=0`

## Completed in v1.4.1

### Gameplay

- [x] 10x10 classic mode preserved
- [x] 8x8 classic mode added (`Classic 8x8` on Home)
- [x] Full Block Blast-style shape set (16 base shapes)
- [x] Omni-directional spawn: all rotations generated (38 variants)
- [x] Long pieces scale to fit the tray slot; drag stays board size
- [x] 3-piece tray, drag/drop, ghost preview, invalid-drop feedback
- [x] Row + column clearing with flash, particles and shake
- [x] Board-clear event: 300 bonus, input lock, burst/flash, `BOARD CLEAR!`
- [x] Board-clear reward fires once per clear (no duplicate)
- [x] Combo window: 3 non-clearing placements
- [x] Combo multiplier x2–x8, applied to line points
- [x] Combo tiers: Good / Combo / Perfect / Brilliant / Legendary
- [x] High-score moment with its own sound and toast
- [x] Bomb + Shuffle power-ups and no-moves shield retained

### Themes

- [x] Six original palettes in `scripts/bloom_themes.gd`:
      Candy Sky, Mint Meadow, Sunset Sherbet, Lavender Haze,
      Ocean Gem, Golden Cocoa
- [x] Cross-fade transition (`theme_prev` + `theme_mix`)
- [x] Auto theme switch after a board clear
- [x] Manual theme picker in pause menu and Home settings
- [x] Theme choice persisted in `user://profile.json`
- [x] Per-theme background textures (stripes, dots, rays, stars, waves, swirls)
- [x] Icon-only code-drawn crown and gear HUD icons
- [x] Crisp square blocks (10% radius, dark rim, subtle bevel)
- [x] Music fade-in at -14.5 dB under SFX

### Audio

- [x] 20 original synthesized WAVs (no external samples)
- [x] Distinct small / big / mega clear sounds
- [x] Combo pitch rises with combo tier
- [x] Board-clear, theme-transition, high-score, achievement, daily sounds
- [x] Sound + music toggles still persisted in `user://settings.cfg`

### Stats / meta

- [x] Stats: games, average score, best score, lines, blocks,
      largest combo, board clears, longest daily streak
- [x] Seven achievements with unlock toasts
- [x] Daily Bloom: once per calendar day, streak, longest-streak stat
- [x] Home Stats panel (scroll-free summary card)
- [x] Game-over card shows run lines + combo + best

### Persistence

- [x] `user://savegame.json` — `best_score` (unchanged)
- [x] `user://settings.cfg` — `audio/enabled`, `audio/music` (unchanged)
- [x] `user://adventure.json` — unlocked level + stars (unchanged)
- [x] `user://profile.json` — new stats/theme/achievements/daily data
- [x] Corrupt/missing JSON falls back safely

### Build

- [x] Version bumped to 1.4.1 / code 7
- [x] `export_presets.cfg` updated
- [x] Tests updated for new scoring and new features
- [ ] CI debug APK build + artifact verification (next step)
- [ ] Release AAB / Play Store (blocked: user keystore + Play Console)

## Pending / blocked

| Item | Why |
|------|-----|
| Release AAB | No release keystore; Play Console account/payment/identity needed |
| Closed testing | Needs Play Console and 12 testers / 14 days |
| Haptics | Not implemented; requires Android device QA |
| Online leaderboard | Offline-first design, no backend |

## How to verify

```powershell
$g="C:\Users\ASUS\Downloads\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe"
& $g --headless --path C:\Users\ASUS\GridBloom res://tests/Test.tscn
# expected: TESTS_DONE failures=0
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\bump_version.ps1 -Version 1.3.0 -Code 5 -DryRun
```
