# GridBloom: Block Puzzle

Original 10x10 block puzzle game built with Godot 4.x / GDScript.
Android portrait, offline, original code, visuals, sound effects and music.

**Version 1.2.0 — Bloom Candy** 🍬

## Current Status (verified)

| Item | Status |
|------|--------|
| Godot import (headless) | ✅ No errors |
| Home / game scene run | ✅ No errors |
| Logic tests (14 checks) | ✅ 14/14 PASS |
| Classic / Time / Daily modes | ✅ Implemented |
| Best score save/load | ✅ Implemented |
| Original sound effects | ✅ 12 synthesized WAVs |
| Candy music (bells-only loop) | ✅ 25s loop |
| Bloom Candy theme | ✅ Purple panel, candy blocks, sparkles |
| Animations (pop, confetti, combo, shake, sparkles) | ✅ Implemented |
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

Sound and music can be muted separately on the Home screen; both settings are
saved to `user://settings.cfg`.

## Bloom Candy Edition (v1.2)

- Original purple candy background with soft glow and floating candies
- Animated sparkles on menu and game board
- Bloom mascot logo with bobbing animation
- Mode cards: Classic, Daily, Zen, Journey (coming soon)
- Candy-coloured pieces and a purple panel board with glow trim
- Combo ranks: Fresh! → Blooming! → Brilliant! → Legendary!
- Jingle Bells bell-only loop plus a short jingle (public-domain melody, generated locally)
- Separate **Sound** and **Music** toggles

## Run the automated tests

```
Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Users\ASUS\GridBloom res://tests/Test.tscn
```

Expected output: `TESTS_DONE failures=0`.

## Project structure

- `project.godot` — project config (720x1280 portrait, GL Compatibility)
- `scenes/Home.tscn` — Bloom Candy menu + mode cards + sound/music toggles
- `scripts/home.gd` — menu logic, sparkles and decorations
- `scripts/audio_manager.gd` — autoload: SFX pool, looping music, mute settings
- `scripts/game_state.gd` — autoload: selected mode
- `assets/audio/` — 12 original WAV effects + 25s Jingle Bells theme
- `assets/images/` — original Bloom logo, background and launcher icons
- `tools/make_sfx.py` — regenerates all sound effects and music (stdlib only)
- `tools/make_xmas.ps1` — regenerates the Christmas background/logo/icons
- `tools/make_icon.ps1` — regenerates the original logo/icons
- `tests/` — headless logic + audio tests
- `RELEASING.md` — version, Git tag/branch and Play Store release process
- `tools/bump_version.ps1` — updates version name/code in all required files
- `COMPETITOR_ANALYSIS.md` — online research + v1/v1.1/v2 roadmap
- `SCORING.md`, `MONETISATION.md`, `SETUP.md`, `GITHUB_APK.md`
- `PLAYSTORE/privacy_policy.md`

## Android APK (GitHub Actions)

APK is built in the cloud by `.github/workflows/build-apk.yml` using
`barichello/godot-ci:4.7.2`. No local Godot/JDK/Android SDK needed.

- Repo: `https://github.com/Ritesh30588/GridBloom`
- Actions → **Build Android APK** → **Run workflow**
- Download artifact `GridBloom-debug-apk`

See `GITHUB_APK.md` for details.
