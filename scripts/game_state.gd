extends Node

# Global game state (autoload singleton)
var selected_mode := "classic"
var selected_level := 1

# Adventure progress
var adventure_unlocked := 1        # highest unlocked level
var adventure_stars := {}          # level -> stars (1..3)
const MAX_LEVEL := 96

func _ready() -> void:
	load_adventure()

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
