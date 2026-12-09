extends Node

func _ready() -> void:
	var scene_path := "res://scenes/Home.tscn"
	var args := OS.get_cmdline_user_args()
	var mode := ""
	if args.size() > 0:
		scene_path = args[0]
	if args.size() > 2:
		mode = args[2]
	if mode == "adventure":
		GameState.selected_mode = "adventure"
		GameState.selected_level = int(args[3]) if args.size() > 3 else 1
	elif mode == "classic8":
		GameState.selected_mode = "classic8"
	elif mode == "theme":
		GameState.theme_index = int(args[3]) if args.size() > 3 else 2
		GameState.auto_theme = false
	var packed = load(scene_path)
	if packed == null:
		print("CAPTURE_FAIL load ", scene_path)
		get_tree().quit(1)
		return
	var inst = packed.instantiate()
	add_child(inst)
	await get_tree().process_frame
	if mode == "settings" and inst.has_method("_open_settings"):
		inst._open_settings()
	elif mode == "gameover" and inst.has_method("_end_game"):
		inst.score = 1234
		inst.game_over = false
		inst._end_game()
	elif mode == "corner":
		inst.place_msg_text = "CORNER BLOOM!"
		inst.place_msg_time = 1.4
		inst.queue_redraw()
	elif mode == "combo":
		inst.combo_text = "COMBO 11"
		inst.combo_time = 2.0
		inst.combo_color = Color(1.0, 0.82, 0.25)
		inst.queue_redraw()
	elif mode == "boardclear":
		inst.game_over = false
		inst.score = 1280
		inst.board_clear_time = 2.0
		inst.board_clear_bonus = 300
		inst.board_clear_count = 1
		inst.queue_redraw()
	elif mode == "toast":
		inst.toast_text = "ACHIEVEMENT  Clean Sweep"
		inst.toast_color = Color(1.0, 0.86, 0.35)
		inst.toast_time = 2.0
		inst.queue_redraw()
	elif mode == "stats" and inst.has_method("_open_stats"):
		inst._open_stats()
	elif mode == "long":
		inst.current_shapes = [
			[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0)],
			[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3), Vector2i(0, 4)],
			[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)],
		]
		inst.shape_colors = [Color(1.0, 0.80, 0.30), Color(0.60, 0.95, 0.60), Color(0.95, 0.55, 1.0)]
		inst.queue_redraw()
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	var out := "res://build/preview.png"
	if args.size() > 1:
		out = args[1]
	img.save_png(out)
	print("CAPTURE_OK ", out, " ", img.get_width(), "x", img.get_height())
	get_tree().quit()
