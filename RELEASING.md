# GridBloom — Release & Version Management

Ek hi app: `com.gridbloom.blockpuzzle`. Theme badalne ke liye naya app nahi,
**naya version update** banega.

## 1. Version map

| Version | Code | Theme | Kab |
|---------|------|-------|-----|
| v1.0.0 | 1 | Classic | Archive (tag `v1.0.0`) |
| v1.1.0 | 2 | Christmas | Tag `v1.1.0`, branch `season/christmas-v1.1` |
| v1.2.0 | 3 | Bloom Candy (first build) | Tag `v1.2.0` (superseded) |
| v1.2.1 | 4 | Bloom Candy polish (HUD, pause, trophy, corner) | Tag `v1.2.1` |
| v1.3.0 | 5 | Seasonal Bloom: board clear, 6 themes, combo x2–x8, stats, 8x8 | Tag `v1.3.0` |
| v1.4.0 | 6 | Shapes + icons: full piece set, rotations, themed textures | Tag `v1.4.0` |
| v1.4.1 | 7 | Visual/audio match: square blocks, music fade-in | Current (branch `release/v1.4.1`) |
| v1.5.0 | 8 | Next feature | Aage |

**Rules:**

1. Har Play Store upload par version code **+1** hoga. Kabhi reuse/downgrade nahi.
2. Package name kabhi nahi badlega: `com.gridbloom.blockpuzzle`.
3. Har release ke liye Git **tag** banega (`v1.2.0`).
4. Play Store par ek hi app rahega. Do alag apps (Classic + Christmas) mat banao.
5. Save files ke keys kabhi mat badlo:
   - `user://savegame.json` → `best_score`
   - `user://settings.cfg` → `audio/enabled`, `audio/music`
   - `user://adventure.json` → `unlocked`, `stars`
   - `user://profile.json` → stats, theme, achievements, daily (v1.3+)

## 2. Git model

- `main` — latest released code (abhi Christmas v1.1 hai).
- `season/christmas-v1.1` — Christmas ka frozen snapshot. Emergency fix yahan.
- `release/v1.2.0` — Bloom Candy + Adventure ka kaam.
- `release/v1.3.0` — Seasonal Bloom gameplay upgrade.
- `release/v1.4.0` — Shapes, icons aur themed backgrounds.
- `release/v1.4.1` — Square blocks + audio mix (current).
- Tags — har released build ka permanent point.

### Current tags (already pushed)

```powershell
git tag --list
# v1.0.0
# v1.1.0
# v1.2.0
# v1.2.1
# v1.3.0
# v1.4.0
# v1.4.1
```

### Christmas me fix karna ho

```powershell
git checkout season/christmas-v1.1
# fix karo
git add -A
git commit -m "fix: christmas build issue"
git push origin season/christmas-v1.1
```

### Normal v1.2.0 banana ho

```powershell
git checkout main
git checkout -b release/v1.2.0
# theme normal karo + version bump (neeche checklist)
git add -A
git commit -m "v1.2.0: back to classic theme"
git tag -a v1.2.0 -m "GridBloom v1.2.0 - Classic"
git checkout main
git merge release/v1.2.0
git push origin main release/v1.2.0 v1.2.0
```

## 3. Godot: version kahan-kahan badalta hai

Version **5 jagah** hai. Sabko ek saath badlo (ya `tools/bump_version.ps1` use karo):

| File | Kya badalna hai |
|------|-----------------|
| `project.godot` | `config/version="1.2.0"` |
| `export_presets.cfg` | `version/name="1.2.0"` aur `version/code=3` |
| `scenes/Home.tscn` | `VersionLabel` ka `text = "v1.2.0 ..."` |
| `README.md` | `**Version 1.2.0 ...**` |

Helper script:

```powershell
powershell -ExecutionPolicy Bypass -File tools/bump_version.ps1 -Version 1.2.0 -Code 3
```

Dry run (sirf dikhata hai, likhta nahi):

```powershell
powershell -ExecutionPolicy Bypass -File tools/bump_version.ps1 -Version 1.2.0 -Code 3 -DryRun
```

## 4. Christmas → Bloom Candy switch (v1.2.x)

v1.2.0 pehla Bloom Candy build tha; v1.2.1 me gameplay HUD polish aaya
(crown score, gear pause menu, trophy percentile, Corner Bloom popup).
Ye files change hui hain:

| File | Christmas (v1.1) | Bloom Candy (v1.2) |
|------|------------------|--------------------|
| `scripts/home.gd` | `xmas_bg.png`, `logo_xmas.png`, snow, tree, gifts | blue gradient, colourful logo, floating candy blocks |
| `scripts/main.gd` | snow, pine board, gold trim | blue board, candy pieces, combo banner, progress bar |
| `scenes/Home.tscn` | "CHRISTMAS EDITION" | Adventure / Classic / Daily + settings |
| `scenes/Loading.tscn` | — | rotating candy-block splash |
| `scenes/Adventure.tscn` | — | 96-level map with stars/locks |
| `project.godot` | `icon_xmas_512.png` | `icon_512.png`, main scene = Loading |
| `export_presets.cfg` | `icon_xmas_192.png` | `icon_192.png` |
| `scripts/audio_manager.gd` | `xmas_theme.wav` | `bloom_candy.wav` (32s original loop) |

**Music note:** v1.2 uses a brand-new original 32s "Bloom Candy" loop.
Christmas music (`xmas_theme.wav`) repo me seasonal reuse ke liye rakhi hai,
lekin normal version me load nahi hoti. Music default off hai; user Home ke
settings se on kar sakta hai.

Christmas assets delete karne ki zaroorat nahi. Repo me rakhne se agli baar
season me reuse ho jayenge.

## 5. Release checklist (har version ke liye)

Copy-paste checklist:

```
[ ] 1. Theme final hai (Christmas / Classic)
[ ] 2. Version + code bump (4 jagah)
[ ] 3. Headless tests: TESTS_DONE failures=0
[ ] 4. Home + Main preview screenshots check
[ ] 5. git status clean
[ ] 6. Commit + tag + push
[ ] 7. GitHub Actions build success
[ ] 8. APK download + verify (version, package, assets)
[ ] 9. Release AAB upload to Play Console (production track)
[ ] 10. Rollout / managed publishing date
[ ] 11. APK/AAB + tag archive (GitHub Release)
```

### Tests

```powershell
& "C:\Users\ASUS\Downloads\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe" `
  --headless --path "C:\Users\ASUS\GridBloom" res://tests/Test.tscn
```

Expected: `TESTS_DONE failures=0` (abhi 19/19).

### Preview

```powershell
& "C:\Users\ASUS\Downloads\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe" `
  --path "C:\Users\ASUS\GridBloom" --rendering-driver opengl3 `
  res://tools/Capture.tscn -- res://scenes/Home.tscn res://build/home_check.png
```

Adventure HUD preview (optional third arg `adventure` + level):

```powershell
... res://tools/Capture.tscn -- res://scenes/Main.tscn res://build/main_adv.png adventure 5
```

## 6. APK vs AAB

| Build | Kiske liye | Signing |
|-------|-----------|---------|
| Debug APK | Apne phone / friends / testing | Debug key (CI) |
| Release AAB | Play Store | **Release keystore** (tumhara) |

- Debug APK Play-installed app ko update **nahi** kar sakta (signature alag).
- Play release ke baad updates sirf Play Store se.
- `build/` Git me nahi jata; APK/AAB ko GitHub Release me attach karo.
- Release keystore + password **2 jagah backup** karo. Kho gaya to app update
  karna impossible ho jayega (naya app publish karna padega).

## 7. Play Console flow

1. **Internal testing** — apne phone par test.
2. **Closed testing** — 12 testers × 14 days (naye personal account ke liye).
3. **Production** — sab users.

Best practice:

- Ek hi AAB banao, phir Internal → Closed → Production **promote** karo.
  Har track ke liye alag build karne ki zaroorat nahi.
- **Managed publishing** se release date schedule kar sakte ho
  (jaise 26 Dec ko Classic update).
- Bade update par **staged rollout** (20% → 50% → 100%) optional.

## 8. Rollback

Play Store purana version code accept nahi karta. Agar kuch bigde:

1. Play Console me rollout **halt** karo.
2. Fix karo.
3. **Naya version code** (current + 1) ke saath AAB upload karo.
4. Rollout restart karo.

Purana AAB/tag hamesha sambhal ke rakho.

## 9. Archive

GitHub par har release ke liye:

- Tag: `v1.2.0`
- Release notes: 2–3 lines (kya naya hai)
- Attach: `GridBloom-v1.2.0.apk` (testing) aur AAB (Play)

Isse pata rahega kis date par kaunsa build gaya.
