extends Node

# Headless logic tests for GridBloom

func _ready() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame

	var failures := 0

	# TEST 1: single row clear -> 100 + combo(1)*25 = 125
	main._init_board()
	main.score = 0
	main.combo = 0
	for x in range(10):
		main.board[0][x] = Color(1, 1, 1)
	main._clear_lines()
	if main.score != 125:
		print("FAIL row clear: expected 125 got ", main.score)
		failures += 1
	else:
		print("PASS row clear (125)")

	# TEST 2: simultaneous row + column -> 200 + 50 + 25 = 275
	main._init_board()
	main.score = 0
	main.combo = 0
	for x in range(10):
		main.board[1][x] = Color(1, 1, 1)
	for y in range(10):
		main.board[y][0] = Color(1, 1, 1)
	main._clear_lines()
	if main.score != 275:
		print("FAIL simultaneous clear: expected 275 got ", main.score)
		failures += 1
	else:
		print("PASS simultaneous clear (275)")

	# TEST 3: place a 2-cell shape -> 2*10 = 20
	main._init_board()
	main.score = 0
	main.combo = 0
	main._place_shape([Vector2i(0, 0), Vector2i(1, 0)], Vector2i(3, 3), Color(1, 1, 1))
	if main.score != 20:
		print("FAIL cell scoring: expected 20 got ", main.score)
		failures += 1
	else:
		print("PASS cell scoring (20)")

	# TEST 4: invalid placement beyond board
	var ok = main._can_place([Vector2i(0, 0), Vector2i(1, 0)], Vector2i(9, 9))
	if ok:
		print("FAIL boundary check: placement beyond board allowed")
		failures += 1
	else:
		print("PASS boundary check")

	# TEST 5: overlap rejected
	main._init_board()
	main.board[5][5] = Color(1, 1, 1)
	var ok2 = main._can_place([Vector2i(0, 0)], Vector2i(5, 5))
	if ok2:
		print("FAIL overlap check: overlapping placement allowed")
		failures += 1
	else:
		print("PASS overlap check")

	# TEST 6: bomb power clears a 3x3 area
	main._init_board()
	main.score = 0
	for y in range(3, 6):
		for x in range(3, 6):
			main.board[y][x] = Color(1, 1, 1)
	main.bombs_left = 1
	main._detonate(Vector2i(4, 4))
	var left := 0
	for y in range(3, 6):
		for x in range(3, 6):
			if main.board[y][x] != null:
				left += 1
	if left != 0:
		print("FAIL bomb 3x3: ", left, " cells left")
		failures += 1
	else:
		print("PASS bomb clears 3x3")

	# TEST 7: bomb at board corner is clamped (2x2 area)
	main._init_board()
	for y in range(2):
		for x in range(2):
			main.board[y][x] = Color(1, 1, 1)
	main.bombs_left = 1
	main._detonate(Vector2i(0, 0))
	var left2 := 0
	for y in range(2):
		for x in range(2):
			if main.board[y][x] != null:
				left2 += 1
	if left2 != 0:
		print("FAIL bomb corner: ", left2, " cells left")
		failures += 1
	else:
		print("PASS bomb corner clamp")

	# TEST 8: shuffle power rerolls 3 shapes and uses one charge
	main.shuffles_left = 1
	main._on_shuffle_pressed()
	if main.shuffles_left != 0 or main.current_shapes.size() != 3:
		print("FAIL shuffle power")
		failures += 1
	else:
		print("PASS shuffle power")

	# TEST 9: bomb button toggles aiming mode on and off
	main.bombs_left = 1
	main.bomb_mode = false
	main._on_bomb_pressed()
	var turned_on: bool = main.bomb_mode
	main._on_bomb_pressed()
	var turned_off: bool = not main.bomb_mode
	if not (turned_on and turned_off):
		print("FAIL bomb toggle")
		failures += 1
	else:
		print("PASS bomb toggle")

	# TEST 10: no moves does not end the game while a power-up remains
	main._init_board()
	for y in range(10):
		for x in range(10):
			main.board[y][x] = Color(1, 1, 1)
	main.board[9][9] = null
	main.current_shapes = [[Vector2i(0, 0), Vector2i(1, 0)]]
	main.bombs_left = 1
	main.shuffles_left = 0
	main.game_over = false
	var over_with_power: bool = main._check_game_over()
	if over_with_power or not main.no_moves:
		print("FAIL no-moves shield: game ended despite available power")
		failures += 1
	else:
		print("PASS no-moves shield")

	main.bombs_left = 0
	main.shuffles_left = 0
	main.no_moves = false
	var over_no_power: bool = main._check_game_over()
	if not over_no_power or not main.game_over:
		print("FAIL no-moves game over: game did not end without powers")
		failures += 1
	else:
		print("PASS no-moves game over")

	# TEST 11: pick from dock + drop on board actually places a shape
	main._init_board()
	main.game_over = false
	main.score = 0
	main.combo = 0
	main.dragging_index = -1
	main.current_shapes = [[Vector2i(0, 0), Vector2i(1, 0)]]
	main.shape_colors = [Color(1, 1, 1)]
	var slot: Rect2 = main._slot_rect(0)
	main._try_pick(slot.get_center())
	var picked: bool = main.dragging_index == 0
	main._try_drop(Vector2(70.0, 190.0) + main.grab_offset)
	var placed: bool = main.board[0][0] != null and main.board[0][1] != null and main.score == 20
	if not (picked and placed):
		print("FAIL drag-drop: picked=", picked, " placed=", placed, " score=", main.score)
		failures += 1
	else:
		print("PASS drag-drop placement")

	# TEST 12: audio stream loads from imported WAV
	AudioManager.enabled = true
	AudioManager.play("place", -6.0)
	if not AudioManager._cache.has("place"):
		print("FAIL audio load")
		failures += 1
	else:
		print("PASS audio load")

	# TEST 13: Christmas music loads and loops
	AudioManager.music_enabled = true
	AudioManager.start_music()
	var music_stream = AudioManager._music_player.stream
	if music_stream == null or music_stream.loop_mode != AudioStreamWAV.LOOP_FORWARD or music_stream.loop_end < 400000:
		print("FAIL music load (stream=", music_stream, ", loop_end=", music_stream.loop_end if music_stream else -1, ")")
		failures += 1
	else:
		print("PASS music load (loop_end=", music_stream.loop_end, ")")

	# TEST 14: adventure target and star thresholds
	var t1: bool = GameState.level_target(1) == 300 and GameState.level_target(5) == 780
	var s0: bool = GameState.level_stars(1, 299) == 0
	var s1: bool = GameState.level_stars(1, 300) == 1
	var s2: bool = GameState.level_stars(1, 390) == 2
	var s3: bool = GameState.level_stars(1, 510) == 3
	if not (t1 and s0 and s1 and s2 and s3):
		print("FAIL adventure stars: target=", GameState.level_target(1), " s0=", s0, " s1=", s1, " s2=", s2, " s3=", s3)
		failures += 1
	else:
		print("PASS adventure target/stars")

	# TEST 15: percentile label mapping
	var p0: bool = main._percent_text(0) == "Start your bloom!"
	var p1: bool = main._percent_text(1234) == "Better than 50%!"
	var p2: bool = main._percent_text(9000) == "Better than 97%!"
	if not (p0 and p1 and p2):
		print("FAIL percentile text: ", main._percent_text(0), " | ", main._percent_text(1234), " | ", main._percent_text(9000))
		failures += 1
	else:
		print("PASS percentile text")

	# TEST 16: corner placement triggers the Bloom mascot message
	main.place_msg_text = ""
	main.place_msg_time = 0.0
	main._maybe_place_msg([Vector2i(0, 0)], Vector2i(0, 0))
	var corner_on: bool = main.place_msg_time > 0.0 and main.place_msg_text == "CORNER BLOOM!"
	main.place_msg_text = ""
	main.place_msg_time = 0.0
	main._maybe_place_msg([Vector2i(0, 0)], Vector2i(4, 4))
	var corner_off: bool = main.place_msg_time == 0.0
	if not (corner_on and corner_off):
		print("FAIL corner mascot trigger")
		failures += 1
	else:
		print("PASS corner mascot trigger")

	# TEST 17: in-game pause menu opens and closes
	main.game_over = false
	main.level_complete = false
	main._open_settings()
	var settings_on: bool = main.settings_panel.visible
	main._close_settings()
	var settings_off: bool = not main.settings_panel.visible
	if not (settings_on and settings_off):
		print("FAIL pause menu")
		failures += 1
	else:
		print("PASS pause menu")

	# TEST 18: game-over card fills percentile and trophy
	main.score = 1234
	main.game_over = false
	main.level_complete = false
	main._end_game()
	var over_ok: bool = main.percent_label.text == "Better than 50%!" and main.trophy_display.visible
	if not over_ok:
		print("FAIL game-over trophy/percentile: ", main.percent_label.text)
		failures += 1
	else:
		print("PASS game-over trophy/percentile")

	print("TESTS_DONE failures=", failures)
	get_tree().quit(0 if failures == 0 else 1)
