extends Control

# GridBloom — Home / main menu

@onready var best_label := $BestLabel

func _ready() -> void:
	var best := 0
	if FileAccess.file_exists("user://savegame.json"):
		var f := FileAccess.open("user://savegame.json", FileAccess.READ)
		if f != null:
			var data = JSON.parse_string(f.get_as_text())
			f.close()
			if data != null:
				best = int(data.get("best_score", 0))
	best_label.text = "Best Score: " + str(best)

	$ClassicButton.pressed.connect(_start.bind("classic"))
	$TimeButton.pressed.connect(_start.bind("time"))
	$DailyButton.pressed.connect(_start.bind("daily"))

func _start(mode_name: String) -> void:
	if typeof(GameState) != TYPE_NIL:
		GameState.selected_mode = mode_name
	get_tree().change_scene_to_file("res://scenes/Main.tscn")
