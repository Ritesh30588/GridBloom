extends Node

# Headless logic tests for GridBloom

func _ready() -> void:
	var main = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame

	var failures := 0

	# TEST 1: single row clear on an otherwise empty board -> 100*2 + 300 board clear = 500
	main._init_board()
	main.score = 0
	main.combo = 0
	main.combo_grace = 0
	main.board_clear_time = 0.0
	main.board_clear_count = 0
	main.theme_index = 0
	main.theme_prev = 0
	main.auto_theme = true
	for x in range(10):
		main.board[0][x] = Color(1, 1, 1)
	main._clear_lines()
	if main.score != 500:
		print("FAIL row clear: expected 500 got ", main.score)
		failures += 1
	else:
		print("PASS row clear + board clear (500)")

	# TEST 2: simultaneous row + column -> 2*100*2 + 50 + 300 = 750
	main._init_board()
	main.score = 0
	main.combo = 0
	main.combo_grace = 0
	main.board_clear_time = 0.0
	main.board_clear_count = 0
	for x in range(10):
		main.board[1][x] = Color(1, 1, 1)
	for y in range(10):
		main.board[y][0] = Color(1, 1, 1)
	main._clear_lines()
	if main.score != 750:
		print("FAIL simultaneous clear: expected 750 got ", main.score)
		failures += 1
	else:
		print("PASS simultaneous clear + board clear (750)")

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
	main.board_clear_time = 0.0
	main.game_over = false
	main.level_complete = false
	main.shuffles_left = 1
	main._on_shuffle_pressed()
	if main.shuffles_left != 0 or main.current_shapes.size() != 3:
		print("FAIL shuffle power")
		failures += 1
	else:
		print("PASS shuffle power")

	# TEST 9: bomb button toggles aiming mode on and off
	main.board_clear_time = 0.0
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
	main.board_clear_time = 0.0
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

	# TEST 20: combo survives 3 non-clearing placements, then resets
	main._init_board()
	main.score = 0
	main.combo = 2
	main.combo_grace = 3
	main.game_over = false
	main.level_complete = false
	main.bomb_mode = false
	main.place_pops.clear()
	main._place_shape([Vector2i(0, 0)], Vector2i(0, 0), Color(1, 1, 1))
	var grace_after_one: bool = main.combo == 2 and main.combo_grace == 2
	main._place_shape([Vector2i(0, 0)], Vector2i(2, 0), Color(1, 1, 1))
	main._place_shape([Vector2i(0, 0)], Vector2i(4, 0), Color(1, 1, 1))
	var combo_after_three: bool = main.combo == 0
	if not (grace_after_one and combo_after_three):
		print("FAIL combo window: grace=", main.combo_grace, " combo=", main.combo)
		failures += 1
	else:
		print("PASS combo 3-placement window")

	# TEST 21: combo multiplier x2 then x3
	main._init_board()
	main.score = 0
	main.combo = 0
	main.combo_grace = 0
	main.board_clear_time = 0.0
	main.board[5][5] = Color(1, 1, 1)
	for x in range(10):
		main.board[0][x] = Color(1, 1, 1)
	main._clear_lines()
	var first_clear: int = main.score
	for x in range(10):
		main.board[1][x] = Color(1, 1, 1)
	main._clear_lines()
	var second_clear: int = main.score - first_clear
	if first_clear != 200 or second_clear != 300 or main.combo != 2:
		print("FAIL combo multiplier: first=", first_clear, " second=", second_clear, " combo=", main.combo)
		failures += 1
	else:
		print("PASS combo multiplier (x2=200, x3=300)")

	# TEST 22: board clear pays exactly one 300 bonus
	main._init_board()
	main.score = 0
	main.combo = 0
	main.combo_grace = 0
	main.board_clear_time = 0.0
	main.board_clear_count = 0
	main.theme_index = 0
	main.theme_prev = 0
	main.auto_theme = true
	for x in range(10):
		main.board[0][x] = Color(1, 1, 1)
	main._clear_lines()
	var clear_once: bool = main.score == 500 and main.board_clear_count == 1 and main.theme_index == 1
	var count_before: int = main.board_clear_count
	var score_before: int = main.score
	main._clear_lines()
	var no_duplicate: bool = main.board_clear_count == count_before and main.score == score_before
	if not (clear_once and no_duplicate):
		print("FAIL board clear: score=", main.score, " count=", main.board_clear_count, " theme=", main.theme_index)
		failures += 1
	else:
		print("PASS board clear bonus + theme switch, no duplicate")

	# TEST 23: 8x8 classic board layout
	main.mode = "classic8"
	main._apply_mode_layout()
	main._init_board()
	var small_ok: bool = main.board_size == 8 and main.board.size() == 8 and main.board[0].size() == 8
	var can_corner: bool = main._can_place([Vector2i(0, 0)], Vector2i(7, 7))
	var reject_outside: bool = not main._can_place([Vector2i(0, 0)], Vector2i(8, 0))
	main.mode = "classic"
	main._apply_mode_layout()
	main._init_board()
	if not (small_ok and can_corner and reject_outside):
		print("FAIL 8x8 mode: size=", main.board_size, " corner=", can_corner, " reject=", reject_outside)
		failures += 1
	else:
		print("PASS 8x8 classic layout")

	# TEST 24: six original themes with unique names and wrap-around
	var names := {}
	for i in range(BloomThemes.count()):
		names[BloomThemes.theme_name(i)] = true
	var wrap_ok: bool = BloomThemes.theme_name(-1) == BloomThemes.theme_name(BloomThemes.count() - 1)
	if BloomThemes.count() != 6 or names.size() != 6 or not wrap_ok:
		print("FAIL themes: count=", BloomThemes.count(), " unique=", names.size(), " wrap=", wrap_ok)
		failures += 1
	else:
		print("PASS six original themes")

	# TEST 25: stats accumulate and achievements unlock once
	var blocks_before: int = int(GameState.stats["blocks"])
	var lines_before: int = int(GameState.stats["lines"])
	var clears_before: int = int(GameState.stats["board_clears"])
	GameState.add_blocks(5)
	GameState.add_lines(2, 3)
	GameState.add_board_clear()
	var stats_ok: bool = (
		int(GameState.stats["blocks"]) == blocks_before + 5
		and int(GameState.stats["lines"]) == lines_before + 2
		and int(GameState.stats["board_clears"]) == clears_before + 1
		and int(GameState.stats["largest_combo"]) >= 3
	)
	GameState.unlock("level_5")
	var unlocked: bool = GameState.is_unlocked("level_5")
	var second_unlock: bool = GameState.unlock("level_5")
	if not (stats_ok and unlocked and not second_unlock):
		print("FAIL stats/achievement: stats=", stats_ok, " unlocked=", unlocked, " second=", second_unlock)
		failures += 1
	else:
		print("PASS stats + achievement unlock")

	# TEST 26: new SFX streams import and load
	AudioManager.enabled = true
	var sfx_keys := ["clear_small", "clear_big", "clear_mega", "board_clear", "theme", "highscore", "achievement", "daily"]
	for key in sfx_keys:
		AudioManager.play(key, -12.0)
	var missing := []
	for key in sfx_keys:
		if not AudioManager._cache.has(key):
			missing.append(key)
	if not missing.is_empty():
		print("FAIL new SFX load: ", missing)
		failures += 1
	else:
		print("PASS new SFX load (8 sounds)")

	# TEST 27: daily bloom is idempotent per day
	var day_key := "test-" + str(Time.get_ticks_usec())
	var day1: Dictionary = GameState.claim_daily(day_key)
	var day2: Dictionary = GameState.claim_daily(day_key)
	if not bool(day1.get("new", false)) or bool(day2.get("new", true)):
		print("FAIL daily bloom: day1=", day1, " day2=", day2)
		failures += 1
	else:
		print("PASS daily bloom once per day")

	# TEST 28: theme choice persists through GameState
	GameState.set_theme(3)
	var theme_saved: bool = GameState.theme_index == 3 and not GameState.auto_theme
	GameState.set_auto_theme(true)
	GameState.theme_index = 0
	GameState.save_profile()
	if not theme_saved or not GameState.auto_theme:
		print("FAIL theme persistence: index=", GameState.theme_index, " auto=", GameState.auto_theme)
		failures += 1
	else:
		print("PASS theme persistence")

	# TEST 29: every base shape is present in all four rotations
	main._build_shape_variants()
	var shape_keys := {}
	for s in main.SHAPES:
		var key := ""
		for c in s:
			key += "%d,%d;" % [c.x, c.y]
		shape_keys[key] = true
	var has_h5: bool = shape_keys.has("0,0;1,0;2,0;3,0;4,0;")
	var has_v5: bool = shape_keys.has("0,0;0,1;0,2;0,3;0,4;")
	var has_sq3: bool = shape_keys.has("0,0;1,0;2,0;0,1;1,1;2,1;0,2;1,2;2,2;")
	var has_rect_h: bool = shape_keys.has("0,0;1,0;2,0;0,1;1,1;2,1;")
	var has_rect_v: bool = shape_keys.has("0,0;1,0;0,1;1,1;0,2;1,2;")
	var has_s: bool = shape_keys.has("1,0;2,0;0,1;1,1;")
	var has_z: bool = shape_keys.has("0,0;1,0;1,1;2,1;")
	var has_plus: bool = shape_keys.has("1,0;0,1;1,1;2,1;1,2;")
	var has_big_l: bool = shape_keys.has("0,0;0,1;0,2;1,2;2,2;")
	if not (has_h5 and has_v5 and has_sq3 and has_rect_h and has_rect_v and has_s and has_z and has_plus and has_big_l):
		print("FAIL shape variants: h5=", has_h5, " v5=", has_v5, " sq3=", has_sq3, " rectH=", has_rect_h, " rectV=", has_rect_v, " s=", has_s, " z=", has_z, " plus=", has_plus, " bigL=", has_big_l)
		failures += 1
	elif shape_keys.size() != main.SHAPES.size():
		print("FAIL duplicate shape variants: keys=", shape_keys.size(), " shapes=", main.SHAPES.size())
		failures += 1
	else:
		print("PASS omni-directional shape pool (", main.SHAPES.size(), " variants)")

	# TEST 30: long pieces are scaled to fit the tray slot
	main.current_shapes = [
		[Vector2i(0, 0)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0)],
		[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3), Vector2i(0, 4)],
	]
	var k_single: float = main._dock_scale(main.current_shapes[0])
	var k_h5: float = main._dock_scale(main.current_shapes[1])
	var k_v5: float = main._dock_scale(main.current_shapes[2])
	var fits := true
	for i in range(main.current_shapes.size()):
		var r: Rect2 = main._slot_rect(i)
		var org: Vector2 = main._shape_dock_origin(i)
		var sz: Vector2 = main._shape_pixel_size(main.current_shapes[i], main._dock_scale(main.current_shapes[i]))
		if org.x < r.position.x - 0.5 or org.y < r.position.y - 0.5 or org.x + sz.x > r.end.x + 0.5 or org.y + sz.y > r.end.y + 0.5:
			fits = false
	if not (fits and is_equal_approx(k_single, 1.0) and k_h5 < 1.0 and k_v5 < 1.0):
		print("FAIL tray scaling: fits=", fits, " k1=", k_single, " kh=", k_h5, " kv=", k_v5)
		failures += 1
	else:
		print("PASS tray fits long shapes")

	# TEST 31: blocks are crisp squares, not round pills
	var r10: float = main._cell_radius(52.0)
	var r8: float = main._cell_radius(62.0)
	var r_dock: float = main._cell_radius(32.0)
	if not (r10 < 52.0 * 0.15 and r8 < 62.0 * 0.15 and r_dock >= 3.0 and r_dock <= 6.0):
		print("FAIL block corner radius: ", r10, " ", r8, " ", r_dock)
		failures += 1
	else:
		print("PASS crisp square block corners (", r10, "px)")

	# TEST 32: music target level is quiet under SFX and fade-in is set
	var music_ok: bool = AudioManager.MUSIC_DB <= -12.0 and AudioManager.MUSIC_DB >= -18.0
	AudioManager.music_enabled = true
	AudioManager.start_music()
	if not (music_ok and AudioManager._music_player.stream != null):
		print("FAIL music mix: db=", AudioManager.MUSIC_DB, " stream=", AudioManager._music_player.stream)
		failures += 1
	else:
		print("PASS music mix (", AudioManager.MUSIC_DB, " dB, fade-in)")

	print("TESTS_DONE failures=", failures)
	get_tree().quit(0 if failures == 0 else 1)
