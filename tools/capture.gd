extends Node

func _ready() -> void:
	var scene_path := "res://scenes/Home.tscn"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		scene_path = args[0]
	if args.size() > 2 and args[2] == "adventure":
		GameState.selected_mode = "adventure"
		GameState.selected_level = int(args[3]) if args.size() > 3 else 1
	var packed = load(scene_path)
	if packed == null:
		print("CAPTURE_FAIL load ", scene_path)
		get_tree().quit(1)
		return
	var inst = packed.instantiate()
	add_child(inst)
	await get_tree().process_frame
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
