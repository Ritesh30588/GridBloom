# GridBloom — Competitor Analysis (Block Blast Style)

> status: complete (observed mechanics from public gameplay videos & descriptions)
> engine: Godot 4.x | language: GDScript | platform: Android (portrait)

## 1. Observed Mechanics (Block Blast)

| Mechanic | Observation | Certainty |
|----------|-------------|-----------|
| Board | 8x8 grid, square cells (Play Store listing, Dec 2026) | High |
| Shapes | Polyominoes made of 1-7 cells; 3 shapes shown at a time | High |
| Interaction | Drag a shape from the bottom area onto the board; release to place | High |
| Placement rules | Shape must fit entirely within empty cells; cannot overlap existing blocks | High |
| Line clear | A full row (10 cells) or full column (10 cells) clears when completed | High |
| Simultaneous clear | Multiple rows + columns can clear at once (cross clears) | High |
| Shape regeneration | After all 3 placed shapes are used, a new set of 3 appears | High |
| Game over | No available shape from the current set of 3 can fit anywhere on the board | High |
| Scoring | Points per placed cell + points per cleared line; combos for consecutive clears | Medium |
| Visuals | Colourful blocks, clean UI, smooth drag-and-drop, particle/animation feedback | High |
| Orientation | Portrait mode, mobile-first | High |

### Uncertain / Hidden (not reverse-engineered)
- Exact scoring formula (hidden algorithm)
- Shape generation probability distribution
- Combo decay timing
- Exact game-over detection edge cases

These are labelled uncertain and will be independently designed, not copied.

## 2. Independently Designed Implementation (GridBloom)

| Area | GridBloom Design |
|------|------------------|
| Board | 10x10 grid, cell size 60px, spacing 4px |
| Shapes | Original polyomino set (monomino through heptomino), unique colour per shape |
| Interaction | Touch drag from "shape dock" at bottom; ghost preview while dragging |
| Valid placement | Ghost turns green if valid, red if invalid; snap to grid on release |
| Line clear | Row = 10 cells filled, Column = 10 cells filled; simultaneous row+column supported |
| Regeneration | New set of 3 shapes when all 3 are placed |
| Game over | Check all 3 shapes against all empty positions; if none fit, game over |
| Scoring | 10 pts/cell placed, 100 pts/row, 100 pts/col, simultaneous bonus, combo bonus |
| Modes | Classic (endless), 3-Minute Time Challenge, Daily Challenge (deterministic seed) |
| Progression | Best score, lines cleared, daily streak, unlockable colour themes |
| Persistence | Local save file (user://savegame.json) |

## 3. Similarities & Differences

| Feature | Block Blast | GridBloom |
|---------|-------------|-----------|
| Board size | 8x8 | 10x10 (deliberate original choice) |
| Shapes on screen | 3 | 3 |
| Drag-and-drop | Yes | Yes (with ghost preview) |
| Row/column clear | Yes | Yes (simultaneous supported) |
| Game-over condition | No shape fits | No shape fits |
| Scoring | Proprietary | Independent (documented in SCORING.md) |
| Extra modes | Limited | Classic, Time Challenge, Daily Challenge |
| Themes | Proprietary | Original unlockable colour themes |
| Monetisation | Ads + IAP | AdMob-ready architecture (rewarded + interstitial) |
| Branding | Block Blast | GridBloom (original identity) |

## 4. Original Features Differentiating GridBloom

1. **Daily Challenge** — deterministic daily seed, same puzzle for all players on a given day.
2. **3-Minute Time Challenge** — score as much as possible in 180 seconds.
3. **Combo System** — consecutive line clears increase combo multiplier.
4. **Simultaneous Clear Bonus** — clearing rows and columns together gives extra points.
5. **Offline-First** — Classic Mode fully playable without ads or internet.
6. **Feedback-first design (v1)** — original SFX, confetti, pop animation, combo banner.
7. **Power-ups (v1)** — one free Bomb and one Shuffle per game.
8. **Planned** — daily streak, unlockable colour themes, Candy Crush-style powers (v2).

## 5. 2026 Online Research Update (v1)

Sources checked (public store listings, Dec 2026):
- Block Blast! — HungryStudio, Google Play (4.6★, 1B+ downloads)
- Blockudoku® — Easybrain, Google Play (4.4★, 100M+ downloads)
- Wood Block Puzzle / Woodoku family — Google Play search results
- 1010! — classic 10x10 genre reference

### What top block-puzzle games have in common

| Game | Board | Core hook | Feedback / juice | Retention |
|------|-------|-----------|------------------|-----------|
| Block Blast! | 8x8 | 3 pieces, combo clears | "satisfying clearing effects", smooth controls | Daily challenges, events, skins |
| Blockudoku® | 9x9 | block puzzle + sudoku lines/squares | combos, streaks, block blast animations | Daily challenges, seasonal postcards, tournaments |
| Woodoku / Wood Block | 9x9 | wood theme, relaxing | gentle animations, sounds | daily challenges, no time limit |
| 1010! | 10x10 | 3 pieces, minimalist | simple pop/clear feedback | high-score chase |

### Key insights we applied in v1

1. **Instant feedback is the genre's magic.** Every pick, placement, invalid drop,
   clear and combo now has its own original sound. Clearing also triggers confetti,
   a flash, a combo banner and a short screen shake.
2. **Do not over-animate.** A top review of Blockudoku complains that "+1" on every
   cell became "visually busy" and distracting. GridBloom shows only one floating
   score per move, plus a short banner - feedback without clutter.
3. **Power-ups reduce frustration.** Bomb (clear 3x3) and Shuffle (new pieces) each
   have one free use per game, with their own sound and particle burst.
4. **Keep it offline and instant.** No login, no timer in Classic, best score saved
   locally. Matches the "offline games" positioning of Block Blast.
5. **Daily + streak hooks matter.** Daily Challenge already exists; streak display
   and seasonal themes are planned for a later version.
6. **Let players mute.** Home screen has a persistent Sound ON/OFF toggle.

### v1 (shipped) — "Juice + Sound"

- 10 original synthesized WAV effects (pick, place, invalid, clear, combo, bomb,
  shuffle, game over, UI click, power-up)
- Placement pop animation, glossy blocks
- Confetti particles, line flash, floating score, combo banner
- Subtle screen shake on big clears, gentle shake on game over
- Bomb power-up (3x3 blast) + Shuffle power-up (new set of pieces)
- Sound toggle stored in `user://settings.cfg`
- Version name `1.0.0` (version code 1)

### v1.1 (current) — "Christmas Edition"

Seasonal updates are a proven retention hook in this genre (Blockudoku seasonal
postcards, Block Blast event skins), so v1.1 is a self-contained festive update:

- Original Christmas night background: moon glow, aurora ribbons, stars, snowy
  hills and pine silhouettes
- Animated falling snow on both Home and game screens
- Decorated Christmas tree with a glowing golden star, twinkling baubles,
  wrapped gift boxes, and swaying golden-ball ornaments
- Christmas logo with a Santa hat and snowflakes, plus matching launcher icons
- New text: "Christmas Edition", "Merry Christmas!", festive version label
- Candy-cane palette for pieces and a pine-green board with a golden trim
- 25-second looping Jingle Bells arrangement for bells only (`xmas_theme.wav`);
  the melody is public domain (1857), the bell synthesis is original.
  A short jingle plus a separate Music ON/OFF toggle are included
- Animations: snow, logo bob, drifting ornaments, pulsing star, twinkling icons
- Version name `1.1.0` (version code 2)

### v2 roadmap — paused

The user chose to ship the Christmas edition first and pause the Candy Crush-style
v2. Planned items remain:

- Colour bomb: tap a block colour to clear every block of that colour
- Striped / rocket blocks: clear a full row or column when matched
- Wrapped bomb: 3x3 explosion with a delayed second blast
- Chain reactions and cascade scoring with escalating pitch
- Rainbow trail / colour splash / jelly shine effects on clears
- Haptic feedback (short vibration on clear, stronger on combo)
- Optional "Reduce effects" setting (direct response to Blockudoku reviews)
- Candy-style level map, achievements and daily streak rewards

All effects above will be original implementations and original art/audio.

## 6. Implementation Notes

- All mechanics are independently implemented; no proprietary code or assets are used.
- Visuals, sounds, and UI are original creations.
- Monetisation architecture is prepared for AdMob but uses test IDs only during development.