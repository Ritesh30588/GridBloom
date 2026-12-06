extends Control

# GridBloom: Block Puzzle — Complete game (single-file logic)
# Godot 4.x / GDScript

const BOARD_SIZE := 10
const CELL := 52.0
const PITCH := 58.0
const BOARD_ORIGIN := Vector2(70, 190)
const BOARD_SPAN := 580.0

const POINTS_PER_CELL := 10
const POINTS_PER_LINE := 100
const COMBO_BONUS := 25

const SHAPES := [
	[Vector2i(0,0)],
	[Vector2i(0,0), Vector2i(1,0)],
	[Vector2i(0,0), Vector2i(1,0), Vector2i(2,0)],
	[Vector2i(0,0), Vector2i(0,1), Vector2i(0,2)],
	[Vector2i(0,0), Vector2i(1,0), Vector2i(0,1)],
	[Vector2i(0,0), Vector2i(1,0), Vector2i(1,1)],
	[Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(1,1)],
	[Vector2i(0,0), Vector2i(1,0), Vector2i(0,1), Vector2i(1,1)],
	[Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(3,0)],
	[Vector2i(0,0), Vector2i(0,1), Vector2i(0,2), Vector2i(0,3)],
	[Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(0,1), Vector2i(2,1)],
	[Vector2i(0,0), Vector2i(1,0), Vector2i(0,1), Vector2i(0,2)],
]

const PALETTE := [
	Color(0.95, 0.30, 0.40),
	Color(0.30, 0.70, 0.95),
	Color(0.40, 0.85, 0.50),
	Color(0.95, 0.75, 0.30),
	Color(0.70, 0.40, 0.95),
	Color(0.95, 0.50, 0.30),
	Color(0.30, 0.85, 0.80),
]

# State
var board := []          # board[y][x] = Color or null
var score := 0
var best_score := 0
var lines_total := 0
var combo := 0
var game_over := false

var current_shapes := [] # Array of Array[Vector2i]
var shape_colors := []   # Array of Color

var dragging_index := -1
var dragging_pos := Vector2.ZERO
var grab_offset := Vector2.ZERO

var mode := "classic"
var time_left := 180.0
var rng := RandomNumberGenerator.new()

# Nodes
@onready var score_label := $ScoreLabel
@onready var best_label := $BestLabel
@onready var lines_label := $LinesLabel
@onready var timer_label := $TimerLabel
@onready var game_over_panel := $GameOverPanel
@onready var restart_button := $GameOverPanel/RestartButton
@onready var home_button := $GameOverPanel/HomeButton

func _ready() -> void:
	rng.randomize()
	_init_board()
	_load_save()

	if typeof(GameState) != TYPE_NIL:
		mode = GameState.selected_mode

	if mode == "daily":
		var d := Time.get_date_dict_from_system()
		rng.seed = d["year"] * 10000 + d["month"] * 100 + d["day"]
	elif mode == "time":
		time_left = 180.0

	spawn_shapes()
	update_labels()
	queue_redraw()

	restart_button.pressed.connect(_on_restart)
	home_button.pressed.connect(_on_home)
	set_process(mode == "time" and not game_over)

func _init_board() -> void:
	board = []
	for y in range(BOARD_SIZE):
		var row := []
		for x in range(BOARD_SIZE):
			row.append(null)
		board.append(row)

func _process(delta: float) -> void:
	if mode == "time" and not game_over:
		time_left -= delta
		if time_left <= 0.0:
			time_left = 0.0
			_end_game()
		update_labels()

# ---------- Shape helpers ----------

func _shape_bounds(cells: Array) -> Vector2i:
	var w := 0
	var h := 0
	for c in cells:
		if c.x + 1 > w:
			w = c.x + 1
		if c.y + 1 > h:
			h = c.y + 1
	return Vector2i(w, h)

func _shape_pixel_size(cells: Array) -> Vector2:
	var b := _shape_bounds(cells)
	return Vector2(float(b.x - 1) * PITCH + CELL, float(b.y - 1) * PITCH + CELL)

func _slot_rect(i: int) -> Rect2:
	return Rect2(Vector2(30.0 + float(i) * 220.0, 860.0), Vector2(200.0, 200.0))

func _shape_dock_origin(i: int) -> Vector2:
	var cells: Array = current_shapes[i]
	var sz := _shape_pixel_size(cells)
	var r := _slot_rect(i)
	return r.position + (r.size - sz) * 0.5

func spawn_shapes() -> void:
	current_shapes = []
	shape_colors = []
	for i in range(3):
		var shape: Array = SHAPES[rng.randi() % SHAPES.size()]
		current_shapes.append(shape)
		shape_colors.append(PALETTE[rng.randi() % PALETTE.size()])

# ---------- Placement logic ----------

func _can_place(cells: Array, anchor: Vector2i) -> bool:
	for c in cells:
		var x: int = anchor.x + c.x
		var y: int = anchor.y + c.y
		if x < 0 or x >= BOARD_SIZE or y < 0 or y >= BOARD_SIZE:
			return false
		if board[y][x] != null:
			return false
	return true

func _place_shape(cells: Array, anchor: Vector2i, color: Color) -> void:
	for c in cells:
		var x: int = anchor.x + c.x
		var y: int = anchor.y + c.y
		board[y][x] = color
	score += cells.size() * POINTS_PER_CELL
	_clear_lines()

func _clear_lines() -> void:
	var rows := []
	var cols := []
	for y in range(BOARD_SIZE):
		var full := true
		for x in range(BOARD_SIZE):
			if board[y][x] == null:
				full = false
				break
		if full:
			rows.append(y)
	for x in range(BOARD_SIZE):
		var full := true
		for y in range(BOARD_SIZE):
			if board[y][x] == null:
				full = false
				break
		if full:
			cols.append(x)

	var total: int = rows.size() + cols.size()
	if total > 0:
		combo += 1
		score += rows.size() * POINTS_PER_LINE
		score += cols.size() * POINTS_PER_LINE
		if total > 1:
			score += (total - 1) * 50
		score += combo * COMBO_BONUS
		lines_total += total
		for y in rows:
			for x in range(BOARD_SIZE):
				board[y][x] = null
		for x in cols:
			for y in range(BOARD_SIZE):
				board[y][x] = null
		if score > best_score:
			best_score = score
			_save()
	else:
		combo = 0

func _check_game_over() -> bool:
	if current_shapes.is_empty():
		return false
	for cells in current_shapes:
		for y in range(BOARD_SIZE):
			for x in range(BOARD_SIZE):
				if _can_place(cells, Vector2i(x, y)):
					return false
	_end_game()
	return true

func _end_game() -> void:
	if game_over:
		return
	game_over = true
	set_process(false)
	game_over_panel.visible = true
	_save()

# ---------- Input ----------

func _input(event: InputEvent) -> void:
	if game_over:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_try_pick(event.position)
		else:
			_try_drop(event.position)
	elif event is InputEventMouseMotion and dragging_index != -1:
		dragging_pos = event.position
		queue_redraw()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_try_pick(event.position)
		else:
			_try_drop(event.position)
	elif event is InputEventScreenDrag and dragging_index != -1:
		dragging_pos = event.position
		queue_redraw()

func _try_pick(pos: Vector2) -> void:
	for i in range(current_shapes.size()):
		var r := _slot_rect(i)
		if r.has_point(pos):
			dragging_index = i
			dragging_pos = pos
			grab_offset = pos - _shape_dock_origin(i)
			queue_redraw()
			return

func _try_drop(pos: Vector2) -> void:
	if dragging_index == -1:
		return
	var i := dragging_index
	var cells: Array = current_shapes[i]
	var org: Vector2 = (pos - grab_offset)
	var anchor := Vector2i(roundi((org.x - BOARD_ORIGIN.x) / PITCH), roundi((org.y - BOARD_ORIGIN.y) / PITCH))

	if _can_place(cells, anchor):
		var color: Color = shape_colors[i]
		current_shapes.remove_at(i)
		shape_colors.remove_at(i)
		_place_shape(cells, anchor, color)
		dragging_index = -1
		if current_shapes.is_empty():
			spawn_shapes()
		_check_game_over()
	else:
		dragging_index = -1

	update_labels()
	queue_redraw()

# ---------- Drawing ----------

func _draw() -> void:
	# Full-screen background (drawn first so board sits on top)
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0.07, 0.08, 0.11), true)
	_draw_board()
	if dragging_index != -1 and dragging_index < current_shapes.size():
		_draw_ghost(dragging_pos - grab_offset)
	_draw_dock()
	if dragging_index != -1 and dragging_index < current_shapes.size():
		_draw_shape_at(current_shapes[dragging_index], dragging_pos - grab_offset, shape_colors[dragging_index], 1.0)

func _draw_board() -> void:
	# Board background
	draw_rect(Rect2(BOARD_ORIGIN - Vector2(8, 8), Vector2(BOARD_SPAN + 16, BOARD_SPAN + 16)), Color(0.10, 0.11, 0.15), true)
	for y in range(BOARD_SIZE):
		for x in range(BOARD_SIZE):
			var p := BOARD_ORIGIN + Vector2(float(x) * PITCH, float(y) * PITCH)
			var rect := Rect2(p, Vector2(CELL, CELL))
			if board[y][x] != null:
				draw_rect(rect, board[y][x], true)
				draw_rect(rect, Color(1, 1, 1, 0.15), false, 2.0)
			else:
				draw_rect(rect, Color(0.18, 0.19, 0.24), true)

func _draw_ghost(org: Vector2) -> void:
	var cells: Array = current_shapes[dragging_index]
	var anchor := Vector2i(roundi((org.x - BOARD_ORIGIN.x) / PITCH), roundi((org.y - BOARD_ORIGIN.y) / PITCH))
	var ok := _can_place(cells, anchor)
	var col := Color(0.3, 0.9, 0.4, 0.45) if ok else Color(0.9, 0.3, 0.3, 0.45)
	for c in cells:
		var x: int = anchor.x + c.x
		var y: int = anchor.y + c.y
		if x >= 0 and x < BOARD_SIZE and y >= 0 and y < BOARD_SIZE:
			var p := BOARD_ORIGIN + Vector2(float(x) * PITCH, float(y) * PITCH)
			draw_rect(Rect2(p, Vector2(CELL, CELL)), col, true)

func _draw_dock() -> void:
	for i in range(current_shapes.size()):
		if i == dragging_index:
			continue
		var r := _slot_rect(i)
		draw_rect(r, Color(0.12, 0.13, 0.17), true)
		_draw_shape_at(current_shapes[i], _shape_dock_origin(i), shape_colors[i], 1.0)

func _draw_shape_at(cells: Array, org: Vector2, color: Color, alpha: float) -> void:
	var c2 := Color(color.r, color.g, color.b, alpha)
	for c in cells:
		var p := org + Vector2(float(c.x) * PITCH, float(c.y) * PITCH)
		draw_rect(Rect2(p, Vector2(CELL, CELL)), c2, true)
		draw_rect(Rect2(p, Vector2(CELL, CELL)), Color(1, 1, 1, 0.18), false, 2.0)

# ---------- UI / persistence ----------

func update_labels() -> void:
	score_label.text = "Score: " + str(score)
	best_label.text = "Best: " + str(best_score)
	lines_label.text = "Lines: " + str(lines_total)
	if mode == "time":
		timer_label.visible = true
		timer_label.text = "Time: " + str(int(ceil(time_left)))
	else:
		timer_label.visible = false

func _on_restart() -> void:
	game_over = false
	game_over_panel.visible = false
	score = 0
	combo = 0
	lines_total = 0
	time_left = 180.0
	_init_board()
	spawn_shapes()
	update_labels()
	queue_redraw()
	set_process(mode == "time")

func _on_home() -> void:
	get_tree().change_scene_to_file("res://scenes/Home.tscn")

func _load_save() -> void:
	if not FileAccess.file_exists("user://savegame.json"):
		return
	var f := FileAccess.open("user://savegame.json", FileAccess.READ)
	if f == null:
		return
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if data != null:
		best_score = int(data.get("best_score", 0))
		lines_total = 0

func _save() -> void:
	var f := FileAccess.open("user://savegame.json", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"best_score": best_score}))
	f.close()
