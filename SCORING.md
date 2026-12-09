# GridBloom — Scoring System (v1.3)

## Point values

| Action | Points |
|--------|--------|
| Place 1 block cell | 10 |
| Clear 1 row or column | 100 × combo multiplier |
| Simultaneous clear bonus | +50 per extra line beyond the first |
| Combo multiplier | x2 … x8 (1st clear = x2, 7th+ = x8) |
| Board clear (every cell empty) | +300 once per clear |

## Formula

```
total_score += cells_placed * 10

if lines_cleared_this_move > 0:
    combo += 1
    combo_grace = 3                       # survives 3 non-clearing moves
    multiplier = min(combo + 1, 8)        # x2 ... x8
    total_score += lines * 100 * multiplier
    if lines > 1:
        total_score += (lines - 1) * 50
    if board_is_empty:
        total_score += 300
else:
    combo_grace -= 1
    if combo_grace <= 0:
        combo = 0
```

The combo multiplier applies to the line points only. Cell placement points are
never multiplied. The board-clear bonus is flat and is never multiplied.

## Examples

### Example 1: place 4 cells, no clear
- 4 × 10 = **40**
- combo grace drops by one; combo only resets after three such moves.

### Example 2: first clear, one row
- 1 row × 100 × x2 = **200**

### Example 3: first clear, one row + one column
- 2 lines × 100 × x2 = 400
- simultaneous bonus = +50
- **450**

### Example 4: third clear in a row, two lines
- combo = 3 → multiplier x4
- 2 × 100 × 4 = 800
- simultaneous bonus +50
- **850**

### Example 5: board clear
- last line clear at combo x3 = 300
- board-clear bonus = **+300**
- total for the move = **600**

## Persistence

- `best_score` — `user://savegame.json`
- `lines`, `blocks`, `largest_combo`, `board_clears`,
  `games`, `total_score` — `user://profile.json`
- `daily_streak`, `longest_streak` — `user://profile.json`

## Test coverage

- [x] 10 pts per placed cell
- [x] Row and column clear
- [x] Simultaneous bonus
- [x] Combo multiplier x2 / x3
- [x] Combo survives three non-clearing placements
- [x] Board clear +300, no duplicate reward
- [x] Best score saved and loaded
- [x] Lines / stats counters
