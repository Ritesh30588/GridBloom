# GridBloom — Competitor Analysis (Block Blast Style)

> status: complete (observed mechanics from public gameplay videos & descriptions)
> engine: Godot 4.x | language: GDScript | platform: Android (portrait)

## 1. Observed Mechanics (Block Blast)

| Mechanic | Observation | Certainty |
|----------|-------------|-----------|
| Board | 10x10 grid, square cells | High |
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
| Board size | 10x10 | 10x10 |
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
3. **Daily Streak** — track consecutive days played; streak rewards.
4. **Unlockable Colour Themes** — original themes (Ocean, Sunset, Forest, Neon, etc.) unlocked by milestones.
5. **Combo System** — consecutive line clears increase combo multiplier.
6. **Simultaneous Clear Bonus** — clearing rows and columns together gives extra points.
7. **Offline-First** — Classic Mode fully playable without ads or internet.

## 5. Implementation Notes

- All mechanics are independently implemented; no proprietary code or assets are used.
- Visuals, sounds, and UI are original creations.
- Monetisation architecture is prepared for AdMob but uses test IDs only during development.