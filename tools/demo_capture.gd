extends Node

func _ready() -> void:
	var packed = load("res://scenes/Main.tscn")
	var main = packed.instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().create_timer(0.25).timeout

	for x in range(10):
		main.board[4][x] = Color(1.0, 0.5, 0.4) if x % 2 == 0 else Color(0.4, 0.8, 1.0)
	for y in range(10):
		main.board[y][4] = Color(0.5, 0.9, 0.5)
	main._clear_lines()
	main.floaters.append({
		"text": "+275",
		"pos": Vector2(360, 460),
		"color": Color(1.0, 0.90, 0.42),
		"life": 0.9,
		"max": 0.9,
	})
	main.bomb_mode = true
	main._update_power_buttons()

	await get_tree().create_timer(0.16).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://build/demo_v1.png")
	print("CAPTURE_OK res://build/demo_v1.png ", img.get_width(), "x", img.get_height())
	get_tree().quit()
