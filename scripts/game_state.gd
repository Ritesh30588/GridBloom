extends Node

# Global game state (autoload singleton)
var selected_mode := "classic"
var selected_level := 1

# Adventure progress
var adventure_unlocked := 1        # highest unlocked level
var adventure_stars := {}          # level -> stars (1..3)
const MAX_LEVEL := 96

# ---------- v1.3 profile: stats, themes, achievements, daily bloom ----------

const ACHIEVEMENTS := {
	"first_clear": "First Bloom",
	"combo_4": "Combo x5",
	"board_clear": "Clean Sweep",
	"score_1000": "Thousand Bloom",
	"score_5000": "Bloom Master",
	"daily_3": "Three-Day Bloom",
	"level_5": "Adventurer",
}

const ACHIEVEMENT_ORDER := [
	"first_clear", "combo_4", "board_clear",
	"score_1000", "score_5000", "daily_3", "level_5",
]

var stats := {
	"games": 0,
	"total_score": 0,
	"best_score": 0,
	"lines": 0,
	"blocks": 0,
	"largest_combo": 0,
	"board_clears": 0,
	"longest_streak": 0,
}

var theme_index := 0
var auto_theme := true
var achievements := {}
var daily_last := ""
var daily_day := -1
var daily_streak := 0

func _ready() -> void:
	load_adventure()
	load_profile()

func level_target(level: int) -> int:
	return 300 + (level - 1) * 120

func level_stars(level: int, score: int) -> int:
	var target := level_target(level)
	if score >= int(target * 1.7):
		return 3
	if score >= int(target * 1.3):
		return 2
	if score >= target:
		return 1
	return 0

func complete_level(level: int, score: int) -> int:
	var stars := level_stars(level, score)
	if stars > 0:
		var prev := int(adventure_stars.get(str(level), 0))
		adventure_stars[str(level)] = max(prev, stars)
		if level + 1 > adventure_unlocked and level + 1 <= MAX_LEVEL:
			adventure_unlocked = level + 1
		save_adventure()
		if level >= 5:
			unlock("level_5")
	return stars

func save_adventure() -> void:
	var f := FileAccess.open("user://adventure.json", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"unlocked": adventure_unlocked,
		"stars": adventure_stars,
	}))
	f.close()

func load_adventure() -> void:
	if not FileAccess.file_exists("user://adventure.json"):
		return
	var f := FileAccess.open("user://adventure.json", FileAccess.READ)
	if f == null:
		return
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if data == null:
		return
	adventure_unlocked = int(data.get("unlocked", 1))
	var raw = data.get("stars", {})
	if raw is Dictionary:
		for k in raw.keys():
			adventure_stars[str(k)] = int(raw[k])

# ---------- Stats ----------

func add_blocks(count: int) -> void:
	stats["blocks"] = int(stats["blocks"]) + count

func add_lines(count: int, combo: int) -> void:
	stats["lines"] = int(stats["lines"]) + count
	stats["largest_combo"] = maxi(int(stats["largest_combo"]), combo)

func add_board_clear() -> void:
	stats["board_clears"] = int(stats["board_clears"]) + 1

func record_game(score: int) -> void:
	stats["games"] = int(stats["games"]) + 1
	stats["total_score"] = int(stats["total_score"]) + score
	stats["best_score"] = maxi(int(stats["best_score"]), score)
	save_profile()

func average_score() -> int:
	var games := int(stats["games"])
	if games <= 0:
		return 0
	return int(stats["total_score"]) / games

func unlock(id: String) -> bool:
	if achievements.has(id) or not ACHIEVEMENTS.has(id):
		return false
	achievements[id] = true
	save_profile()
	return true

func is_unlocked(id: String) -> bool:
	return achievements.has(id)

func achievement_count() -> int:
	return achievements.size()

# ---------- Theme ----------

func set_theme(index: int) -> void:
	theme_index = posmod(index, BloomThemes.count())
	auto_theme = false
	save_profile()

func set_auto_theme(enabled: bool) -> void:
	auto_theme = enabled
	save_profile()

# ---------- Daily bloom ----------

func claim_daily(custom_key: String = "") -> Dictionary:
	var key := custom_key
	var today := int(floor(Time.get_unix_time_from_system() / 86400.0))
	if key == "":
		key = Time.get_date_string_from_system()
	if key == daily_last:
		return {"new": false, "streak": daily_streak}
	if custom_key == "":
		if today == daily_day:
			return {"new": false, "streak": daily_streak}
		if today == daily_day + 1:
			daily_streak += 1
		else:
			daily_streak = 1
		daily_day = today
	else:
		daily_streak += 1
	daily_last = key
	stats["longest_streak"] = maxi(int(stats["longest_streak"]), daily_streak)
	if daily_streak >= 3:
		unlock("daily_3")
	save_profile()
	return {"new": true, "streak": daily_streak}

# ---------- Persistence ----------

func save_profile() -> void:
	var f := FileAccess.open("user://profile.json", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"version": 1,
		"stats": stats,
		"theme_index": theme_index,
		"auto_theme": auto_theme,
		"achievements": achievements,
		"daily_last": daily_last,
		"daily_day": daily_day,
		"daily_streak": daily_streak,
	}))
	f.close()

func load_profile() -> void:
	if not FileAccess.file_exists("user://profile.json"):
		return
	var f := FileAccess.open("user://profile.json", FileAccess.READ)
	if f == null:
		return
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if not (data is Dictionary):
		return
	var raw_stats = data.get("stats", {})
	if raw_stats is Dictionary:
		for k in stats.keys():
			if raw_stats.has(k):
				stats[k] = int(raw_stats[k])
	theme_index = posmod(int(data.get("theme_index", 0)), BloomThemes.count())
	auto_theme = bool(data.get("auto_theme", true))
	var raw_ach = data.get("achievements", {})
	if raw_ach is Dictionary:
		for k in raw_ach.keys():
			if ACHIEVEMENTS.has(str(k)) and bool(raw_ach[k]):
				achievements[str(k)] = true
	daily_last = str(data.get("daily_last", ""))
	daily_day = int(data.get("daily_day", -1))
	daily_streak = int(data.get("daily_streak", 0))
