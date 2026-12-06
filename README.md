# GridBloom: Block Puzzle

Original 10x10 block puzzle game built with Godot 4.x / GDScript.
Android portrait, offline, original code, visuals and sound effects.

**Version 1.0.0** — "Juice + Sound"

## Current Status (verified)

| Item | Status |
|------|--------|
| Godot import (headless) | ✅ No errors |
| Home / game scene run | ✅ No errors |
| Logic tests (13 checks) | ✅ 13/13 PASS |
| Classic / Time / Daily modes | ✅ Implemented |
| Best score save/load | ✅ Implemented |
| Original sound effects | ✅ 10 synthesized WAVs |
| Animations (pop, confetti, combo, shake) | ✅ Implemented |
| Power-ups (Bomb, Shuffle) | ✅ Implemented |
| Android debug APK (GitHub Actions) | ✅ Built & downloaded |
| Play Store release AAB | ⏳ Not yet (needs release keystore) |

## How to play

1. Open the project in Godot 4.x and press **F5**, or install the APK.
2. Choose Classic / 3-Minute / Daily.
3. Drag a shape from the bottom slots onto the 10x10 board.
4. Fill a full row or column to clear it. Score: 10/cell, 100/line,
   combo & simultaneous bonuses.
5. Stuck? Use **Bomb** (tap a cell to blast 3x3) or **Shuffle** (new pieces).
   One free use of each per game. If no move fits but a power-up is left,
   the game waits for you instead of ending.
6. Game over panel offers "Play Again" and "Home".

Sound can be muted from the Home screen; the setting is saved.

## Run the automated tests

```
Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Users\ASUS\GridBloom res://tests/Test.tscn
```

Expected output: `TESTS_DONE failures=0`.

## Project structure

- `project.godot` — project config (720x1280 portrait, GL Compatibility)
- `scenes/Home.tscn` — main menu + mode buttons + sound toggle
- `scenes/Main.tscn` — game board scene
- `scripts/main.gd` — game logic, drawing, animations, power-ups
- `scripts/home.gd` — menu logic
- `scripts/audio_manager.gd` — autoload: original SFX pool + mute setting
- `scripts/game_state.gd` — autoload: selected mode
- `assets/audio/` — 10 original synthesized WAV effects
- `assets/images/` — original logo and launcher icons
- `tools/make_sfx.py` — regenerates all sound effects (stdlib only)
- `tools/make_icon.ps1` — regenerates logo/icons
- `tests/` — headless logic tests
- `COMPETITOR_ANALYSIS.md` — online research + v1/v2 roadmap
- `SCORING.md`, `MONETISATION.md`, `SETUP.md`, `GITHUB_APK.md`
- `PLAYSTORE/privacy_policy.md`

## Android APK (GitHub Actions)

APK is built in the cloud by `.github/workflows/build-apk.yml` using
`barichello/godot-ci:4.7.2`. No local Godot/JDK/Android SDK needed.

- Repo: `https://github.com/Ritesh30588/GridBloom`
- Actions → **Build Android APK** → **Run workflow**
- Download artifact `GridBloom-debug-apk`

See `GITHUB_APK.md` for details.
