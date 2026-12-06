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

	print("TESTS_DONE failures=", failures)
	get_tree().quit(0 if failures == 0 else 1)
