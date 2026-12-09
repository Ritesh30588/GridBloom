# Changelog

All notable changes to GridBloom. One app / one package forever.

## [1.3.0] — 2026-12-09

Seasonal Bloom gameplay upgrade. No rebuild; existing saves stay valid.

### Added

- **Board clear event**: clearing every block pays a 300-point bonus, locks
  input for the celebration, flashes the screen, bursts particles and shows
  `BOARD CLEAR!`. Reward is paid once per clear.
- **8x8 Classic mode** on Home (`8x8`) while the 10x10 mode stays unchanged.
- **Six original themes**: Candy Sky, Mint Meadow, Sunset Sherbet,
  Lavender Haze, Ocean Gem, Golden Cocoa. Smooth cross-fade, auto-rotate on
  board clear, manual picker in pause/Home settings.
- **Combo rework**: combo now survives three non-clearing placements and
  applies a real x2–x8 multiplier to line points.
- **New original SFX**: small/big/mega clear, board clear, theme transition,
  high score, achievement and daily bloom.
- **Stats + achievements**: games, average, lines, blocks, largest combo,
  board clears, longest daily streak, 7 achievements with unlock toasts.
- **Daily Bloom**: once-per-day streak with its own celebration and sound.
- Home **Stats** panel; game-over card now shows run lines and combo.
- `user://profile.json` for stats, theme, achievements and daily data.

### Changed

- Scoring: line points are multiplied by the combo multiplier
  (first clear x2, capped at x8). Old combo flat bonus removed.
- Clear sound choice now depends on clear size; combo SFX pitch rises with
  the multiplier.
- Version 1.3.0 / code 5.

### Fixed

- Board-clear state could not be observed or rewarded before.
- Combo reset too aggressively after one non-clearing move.
- Settings/theme choices had no persistent storage.
- Focused audit of board, tray, drag/drop, clearing, game-over, pause and
  save paths (see `AI_AUDIT.md`).

## [1.2.1] — 2026-12-08

- Crown score + gear pause menu, red notification dot.
- In-game PAUSED panel: Sound / Music / Resume / Replay / Home.
- Game-over trophy + local "Better than N%" estimate.
- Original **Corner Bloom** mascot popup on corner placements.
- White/gold combo stamp, sparkle fix, 19 headless checks.

## [1.2.0] — 2026-12-07

- Blue Bloom Candy home, loading splash, 96-level Adventure map.
- Main HUD, game-over/level panels, combo ranks, no-space banner.
- Original 32s `bloom_candy.wav` loop (music off by default).
- Adventure progress saved to `user://adventure.json`.

## [1.1.0] — 2026-12-05

- Christmas seasonal build (bells, snow, Christmas theme).
- Frozen on `season/christmas-v1.1`; assets kept for seasonal reuse.

## [1.0.0] — 2026-12-03

- First release: 10x10 classic block puzzle, scoring, power-ups, SFX.
