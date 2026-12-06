# GridBloom — Scoring System

## Point Values

| Action | Points |
|--------|--------|
| Place 1 block cell | 10 |
| Clear 1 row | 100 |
| Clear 1 column | 100 |
| Simultaneous clear bonus | +50 per extra line beyond the first |
| Combo (consecutive clears) | +25 × combo_level |

## Scoring Formula

```
total_score += (cells_placed × 10)
total_score += (rows_cleared × 100)
total_score += (cols_cleared × 100)

if total_lines_cleared_this_move > 1:
    total_score += (total_lines_cleared_this_move - 1) × 50

if this_move_cleared_any_line:
    combo_level += 1
    total_score += combo_level × 25
else:
    combo_level = 0
```

## Examples

### Example 1: Place 4 cells, no clear
- 4 × 10 = 40
- combo resets to 0
- **Score gained: 40**

### Example 2: Place shape, clear 1 row
- Cells placed: 4 → 40
- 1 row cleared → 100
- Combo = 1 → +25
- **Score gained: 165**

### Example 3: Place shape, clear 1 row + 1 column (simultaneous)
- Cells placed: 5 → 50
- 1 row → 100, 1 column → 100
- Simultaneous: 2 lines → +50
- Combo = 1 → +25
- **Score gained: 325**

### Example 4: Combo streak — 3 consecutive moves each clearing lines
- Move 1: clear 1 row → 100 + combo(1)×25 = 125
- Move 2: clear 1 row → 100 + combo(2)×25 = 150
- Move 3: clear 2 rows → 200 + simultaneous(1)×50 + combo(3)×25 = 325
- **Combo total: 600**

## Persistence

- `best_score` — saved locally in user://savegame.json
- `total_lines_cleared` — cumulative across all games
- `games_played` — count
- `daily_streak` — consecutive days with at least one game played

## Testing Checklist (to be verified after Godot install)

- [ ] 10 pts per placed cell
- [ ] 100 pts per cleared row
- [ ] 100 pts per cleared column
- [ ] Simultaneous row + column bonus
- [ ] Combo bonus increments on consecutive clears
- [ ] Combo resets on non-clearing move
- [ ] Best score saved and loaded
- [ ] Lines cleared counter accurate