extends Node

# GridBloom — Save/Load Manager
# Persists game data locally using user://savegame.json

var best_score := 0
var lines_cleared_total := 0
var games_played := 0
var daily_streak := 0
var last_played_date := ""
var unlocked_themes := ["default"]
var sound_enabled := true
var music_enabled := true

const SAVE_PATH := "user://savegame.json"

func load():
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		# First run — create default save
		save()
		return
	var data := JSON.parse_string(file.get_as_text())
	file.close()
	if data == null:
		return
	best_score = data.get("best_score", 0)
	lines_cleared_total = data.get("lines_cleared_total", 0)
	games_played = data.get("games_played", 0)
	daily_streak = data.get("daily_streak", 0)
	last_played_date = data.get("last_played_date", "")
	unlocked_themes = data.get("unlocked_themes", ["default"])
	sound_enabled = data.get("sound_enabled", true)
	music_enabled = data.get("music_enabled", true)

func save():
	var data := {
		"best_score": best_score,
		"lines_cleared_total": lines_cleared_total,
		"games_played": games_played,
		"daily_streak": daily_streak,
		"last_played_date": last_played_date,
		"unlocked_themes": unlocked_themes,
		"sound_enabled": sound_enabled,
		"music_enabled": music_enabled,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))
		file.close()

func update_best_score(new_score):
	if new_score > best_score:
		best_score = new_score
		save()

func increment_games_played():
	games_played += 1
	save()

func update_daily_streak(today_date: String):
	if last_played_date == today_date:
		return # Already counted today
	if last_played_date != "":
		# Simple check: if yesterday, increment streak; otherwise reset
		# (Real implementation would compare dates properly)
		daily_streak += 1
	else:
		daily_streak = 1
	last_played_date = today_date
	save()

func unlock_theme(theme_name: String):
	if theme_name not in unlocked_themes:
		unlocked_themes.push_back(theme_name)
		save()