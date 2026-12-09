# GridBloom: Block Puzzle

Original 10x10 + 8x8 block puzzle game built with Godot 4.x / GDScript.
Android portrait, offline, original code, visuals, sound effects and music.

**Version 1.4.1 — Seasonal Bloom** 🌸

## Current Status (verified)

| Item | Status |
|------|--------|
| Godot import (headless) | ✅ No errors |
| Home / game scene run | ✅ No errors |
| Logic tests (32 checks) | ✅ 32/32 PASS |
| Classic 10x10 / 8x8 / Time / Daily modes | ✅ Implemented |
| Adventure mode (96 levels) | ✅ Implemented |
| Loading splash screen | ✅ Implemented |
| Best score + adventure progress save/load | ✅ Implemented |
| Stats + achievements + daily streak | ✅ Implemented |
| Original sound effects | ✅ 20 synthesized WAVs |
| Bloom Candy music | ✅ 32s original loop |
| Six original themes + textures + auto rotation | ✅ Implemented |
| 38 piece shapes, all rotations (omni-directional) | ✅ Implemented |
| Board-clear event + 300 bonus | ✅ Implemented |
| Combo x2–x8 multiplier | ✅ Implemented |
| Animations (pop, confetti, combo, shake, sparkles) | ✅ Implemented |
| Power-ups (Bomb, Shuffle) | ✅ Implemented |
| Icon-only crown + gear HUD icons | ✅ Implemented |
| Corner Bloom mascot popup | ✅ Implemented |
| Game-over trophy + percentile | ✅ Implemented |
| Android debug APK (GitHub Actions) | ✅ Built & downloaded |
| Play Store release AAB | ⏳ Not yet (needs release keystore) |

## How to play

1. Open the project in Godot 4.x and press **F5**, or install the APK.
2. Choose **Adventure**, **Classic**, **Classic 8x8**, **3-Minute** or **Daily**.
3. Drag a shape from the bottom slots onto the board.
4. Fill a full row or column to clear it. Score: 10/cell, 100/line × combo
   multiplier (x2–x8), plus simultaneous-clear bonuses.
5. Clear the whole board for a **BOARD CLEAR!** 300-point bonus and a theme
   switch (when Auto themes are on).
6. Stuck? Use **Bomb** (tap a cell to blast 3x3) or **Shuffle** (new pieces).
   One free use of each per game. If no move fits but a power-up is left,
   the game waits for you instead of ending.
7. Game over panel offers "Play Again" and "Home".

**Adventure:** 96 levels on an 8x12 map. Each level has a target score and
awards 1–3 stars. Clear a level to unlock the next one; progress and stars
are saved to `user://adventure.json`.

Sound and music can be muted separately on the Home screen; both settings are
saved to `user://settings.cfg`.

## Seasonal Bloom Edition (v1.4)

- **Crisp square blocks** with a dark rim and soft bevel (reference-style)
- Background **music fades in** at a quiet level under the sound effects
- **Full Block Blast-style shape set**: single, domino, lines of 3/4/5,
  2x2, 2x3, 3x3, small corner, L, J, T, S, Z, plus and big corner
- **Omni-directional pieces**: every shape is generated in all four rotations,
  so lines come flat or upright and rectangles can stand up
- Crisp **gold crown + gear icons** drawn in code, icon-only HUD (no buttons)
- **Per-theme background textures**: candy stripes, mint dots, sunset rays,
  lavender stars, ocean waves and cocoa swirls
- Long pieces scale down to fit the tray while dragging stays board-sized
- **Board clear** celebration: 300 bonus, input lock, flash, burst, sound
- **8x8 Classic** mode beside the original 10x10 board
- **Six original themes** with smooth cross-fade and auto-rotate
- **Combo x2–x8** multiplier with a three-placement window
- Distinct clear-size, board-clear, theme, high-score and daily SFX
- **Stats + 7 achievements** and a Home Stats panel
- **Daily Bloom** streak (once per calendar day)
- Theme picker in the pause menu and Home settings
- New `user://profile.json` while old save files keep their keys

## Bloom Candy Edition (v1.2)

- Blue Block Blast-style home with a colourful per-letter logo and crown
- Rotating candy-block loading splash with progress bar
- Adventure map: 96 levels with locks, stars and a trophy
- Mode cards: Adventure, Classic, Daily Challenge
- Candy-coloured pieces on a blue panel board with glossy trim
- Combo ranks: Good! → Combo → Perfect! → Brilliant! → Legendary Combo!
- Original 32s "Bloom Candy" music loop (generated locally) + 12 SFX
- Separate **Sound** and **Music** toggles (music starts off)
- Top bar: golden crown + score, gear button with notification dot
- In-game **Paused** menu: Sound/Music, Resume, Replay, Home
- Original **Corner Bloom** mascot popup when a piece lands on a corner
- Game-over trophy with a **"Better than N%"** local score estimate
- Chunky white/gold **Combo** stamp with dark outline
- "No Space Left" banner and game-over heading when the board is stuck
- Level-complete panel with stars, Next Level and Map buttons

## Run the automated tests

```
Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Users\ASUS\GridBloom res://tests/Test.tscn
```

Expected output: `TESTS_DONE failures=0`.

## Project structure

- `project.godot` — project config (720x1280 portrait, GL Compatibility)
- `scenes/Loading.tscn` — blue splash with rotating candy blocks
- `scenes/Home.tscn` — menu + Adventure/Classic/Classic 8x8/Daily + Stats/Settings
- `scenes/Adventure.tscn` — 96-level adventure map
- `scenes/Main.tscn` — game board, HUD, pause, game-over and level panels
- `scripts/home.gd` — menu logic, stats panel, theme picker and decorations
- `scripts/adventure.gd` — level map, locks, stars and level start
- `scripts/loading.gd` — splash animation and auto-advance
- `scripts/main.gd` — board logic, scoring, combo, themes, board clear, panels
- `scripts/bloom_themes.gd` — six original colour palettes
- `scripts/audio_manager.gd` — autoload: SFX pool, looping music, mute settings
- `scripts/game_state.gd` — autoload: modes, adventure, stats, themes, daily
- `assets/audio/` — 20 original WAV effects + 32s Bloom Candy loop
- `assets/images/` — original logo, background and launcher icons
- `tools/make_sfx.py` — regenerates all sound effects
- `tools/make_music_v12.py` — regenerates the Bloom Candy music loop
- `tools/make_xmas.ps1` — regenerates the Christmas background/logo/icons
- `tools/make_icon.ps1` — regenerates the original logo/icons
- `tests/` — headless logic + audio tests (32 checks)
- `AI_AUDIT.md` — feature-gap audit with severity and evidence
- `IMPLEMENTATION_STATUS.md` — what shipped, what is blocked
- `CHANGELOG.md` — version history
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
