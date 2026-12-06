# GridBloom: Block Puzzle

Original 10x10 block puzzle game built with Godot 4.x / GDScript.
Android portrait, offline, original code and visuals.

## Current Status (verified)

| Item | Status |
|------|--------|
| Godot import (headless) | ✅ No errors |
| Home scene run | ✅ No errors |
| Game scene run | ✅ No errors |
| Logic tests (row, simultaneous, scoring, boundary, overlap) | ✅ 5/5 PASS |
| Classic / Time / Daily modes | ✅ Implemented |
| Best score save/load | ✅ Implemented |
| Android debug APK | ❌ Needs JDK + Android SDK (manual install) |

## How to play (in Godot)

1. Open the project in Godot 4.x.
2. Press **F5** (runs `scenes/Home.tscn`).
3. Choose Classic / 3-Minute / Daily.
4. Drag a shape from the bottom slots onto the 10x10 board.
5. Fill a full row or column to clear it. Score: 10/cell, 100/line, combo & simultaneous bonuses.
6. Game over panel offers "Play Again" and "Home".

## Run the automated tests

```
Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Users\ASUS\GridBloom res://tests/Test.tscn
```

Expected output: `TESTS_DONE failures=0`.

## Project structure

- `project.godot` — project config (720x1280 portrait, GL Compatibility)
- `scenes/Home.tscn` — main menu + mode buttons
- `scenes/Main.tscn` — game board scene
- `scripts/main.gd` — full game logic and drawing
- `scripts/home.gd` — menu logic
- `scripts/game_state.gd` — autoload: selected mode
- `tests/` — headless logic tests
- `COMPETITOR_ANALYSIS.md`, `SCORING.md`, `MONETISATION.md`, `SETUP.md`
- `PLAYSTORE/privacy_policy.md`

## Android APK (manual prerequisite)

Install JDK 17/21 and Android Studio (Android SDK), then in Godot:
Project → Export → Add Android → set package `com.gridbloom.blockpuzzle` → Export Project.

See `SETUP.md` for full steps.
