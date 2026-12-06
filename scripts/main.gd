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
const FLASH_DURATION := 0.35

const BG_TOP := Color(0.09, 0.08, 0.17)
const BG_BOTTOM := Color(0.21, 0.11, 0.30)
const PANEL_COLOR := Color(0.12, 0.13, 0.21)
const EMPTY_COLOR := Color(0.17, 0.18, 0.27)
const DOCK_COLOR := Color(0.13, 0.14, 0.22)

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
	Color(1.00, 0.42, 0.42),
	Color(0.36, 0.80, 1.00),
	Color(0.45, 0.90, 0.55),
	Color(1.00, 0.80, 0.30),
	Color(0.75, 0.50, 1.00),
	Color(1.00, 0.60, 0.30),
	Color(0.30, 0.90, 0.85),
	Color(1.00, 0.55, 0.80),
]

# State
var board := []
var score := 0
var best_score := 0
var lines_total := 0
var combo := 0
var game_over := false

var current_shapes := []
var shape_colors := []

var dragging_index := -1
var dragging_pos := Vector2.ZERO
var grab_offset := Vector2.ZERO

var mode := "classic"
var time_left := 180.0
var rng := RandomNumberGenerator.new()

var flash_rows := []
var flash_cols := []
var flash_time := 0.0

var gloss_box: StyleBoxFlat

# Nodes
@onready var score_label := $ScoreLabel
@onready var best_label := $BestLabel
@onready var lines_label := $LinesLabel
@onready var timer_label := $TimerLabel
@onready var game_over_panel := $GameOverPanel
@onready var restart_button := $GameOverPanel/Card/RestartButton
@onready var home_button := $GameOverPanel/Card/HomeButton
@onready var home_top_button := $HomeTopButton

func _ready() -> void:
	rng.randomize()
	gloss_box = StyleBoxFlat.new()
	gloss_box.bg_color = Color(1, 1, 1, 0.20)
	gloss_box.set_corner_radius_all(7)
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
	_style_button(restart_button, Color(0.45, 0.90, 0.55))
	_style_button(home_button, Color(0.36, 0.80, 1.00))
	restart_button.pressed.connect(_on_restart)
	home_button.pressed.connect(_on_home)
	_style_button(home_top_button, Color(0.36, 0.80, 1.00))
	home_top_button.add_theme_font_size_override("font_size", 24)
	home_top_button.pressed.connect(_on_home)
	queue_redraw()
	set_process(true)

func _style_button(btn: Button, color: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(20)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	sb.shadow_color = Color(0, 0, 0, 0.30)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	btn.add_theme_stylebox_override("normal", sb)
	var hover := sb.duplicate()
	hover.bg_color = color.lightened(0.10)
	btn.add_theme_stylebox_override("hover", hover)
	var pressed := sb.duplicate()
	pressed.bg_color = color.darkened(0.15)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_color_override("font_color", Color(0.07, 0.07, 0.12))
	btn.add_theme_color_override("font_hover_color", Color(0.07, 0.07, 0.12))
	btn.add_theme_color_override("font_pressed_color", Color(0.07, 0.07, 0.12))
	btn.add_theme_font_size_override("font_size", 32)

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
	if flash_time > 0.0:
		flash_time -= delta
		if flash_time < 0.0:
			flash_time = 0.0
		queue_redraw()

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
	return Rect2(Vector2(30.0 + float(i) * 220.0, 840.0), Vector2(200.0, 240.0))

func _shape_dock_origin(i: int) -> Vector2:
	var cells: Array = current_shapes[i]
	var sz := _shape_pixel_size(cells)
	var r := _slot_rect(i)
	return r.position + (r.size - sz) * 0.5

func spawn_shapes() -> void:
	current_shapes = []
	shape_colors = []
	var used := []
	for i in range(3):
		var shape: Array = SHAPES[rng.randi() % SHAPES.size()]
		current_shapes.append(shape)
		var ci: int = rng.randi() % PALETTE.size()
		var tries := 0
		while used.has(ci) and tries < 24:
			ci = rng.randi() % PALETTE.size()
			tries += 1
		used.append(ci)
		shape_colors.append(PALETTE[ci])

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
		flash_rows = rows.duplicate()
		flash_cols = cols.duplicate()
		flash_time = FLASH_DURATION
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
	game_over_panel.visible = true
	$GameOverPanel/Card/FinalScore.text = "Score: " + str(score)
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

func _round_rect(r: Rect2, color: Color, radius: float) -> void:
	var rad: float = min(radius, min(r.size.x, r.size.y) * 0.5)
	if rad <= 0.0:
		draw_rect(r, color, true)
		return
	draw_rect(Rect2(r.position + Vector2(rad, 0.0), Vector2(r.size.x - 2.0 * rad, r.size.y)), color, true)
	draw_rect(Rect2(r.position + Vector2(0.0, rad), Vector2(r.size.x, r.size.y - 2.0 * rad)), color, true)
	draw_circle(r.position + Vector2(rad, rad), rad, color)
	draw_circle(r.position + Vector2(r.size.x - rad, rad), rad, color)
	draw_circle(r.position + Vector2(rad, r.size.y - rad), rad, color)
	draw_circle(r.position + Vector2(r.size.x - rad, r.size.y - rad), rad, color)

func _draw_cell(rect: Rect2, color: Color) -> void:
	_round_rect(rect, color, 10.0)
	var hi := Rect2(rect.position + Vector2(7, 6), Vector2(rect.size.x - 14.0, rect.size.y * 0.30))
	draw_style_box(gloss_box, hi)

func _draw() -> void:
	var sz := get_viewport_rect().size
	var bands := 48
	for i in range(bands):
		var t := float(i) / float(bands)
		var col := BG_TOP.lerp(BG_BOTTOM, t)
		draw_rect(Rect2(0.0, t * sz.y, sz.x, sz.y / float(bands) + 1.0), col, true)

	# Board panel with soft shadow
	var panel := Rect2(BOARD_ORIGIN - Vector2(16, 16), Vector2(BOARD_SPAN + 32.0, BOARD_SPAN + 32.0))
	_round_rect(Rect2(panel.position + Vector2(0, 7), panel.size), Color(0, 0, 0, 0.28), 28.0)
	_round_rect(panel, PANEL_COLOR, 28.0)

	_draw_board()
	if flash_time > 0.0:
		_draw_flash()
	if dragging_index != -1 and dragging_index < current_shapes.size():
		_draw_ghost(dragging_pos - grab_offset)
	_draw_dock()
	if dragging_index != -1 and dragging_index < current_shapes.size():
		_draw_shape_at(current_shapes[dragging_index], dragging_pos - grab_offset, shape_colors[dragging_index], 1.0)

func _draw_board() -> void:
	for y in range(BOARD_SIZE):
		for x in range(BOARD_SIZE):
			var p := BOARD_ORIGIN + Vector2(float(x) * PITCH, float(y) * PITCH)
			var rect := Rect2(p, Vector2(CELL, CELL))
			if board[y][x] != null:
				_draw_cell(rect, board[y][x])
			else:
				_round_rect(rect, EMPTY_COLOR, 10.0)

func _draw_flash() -> void:
	var a: float = (flash_time / FLASH_DURATION) * 0.65
	var col := Color(1, 1, 1, a)
	for y in flash_rows:
		var p := BOARD_ORIGIN + Vector2(0.0, float(y) * PITCH)
		_round_rect(Rect2(p, Vector2(BOARD_SPAN - (PITCH - CELL), CELL)), col, 10.0)
	for x in flash_cols:
		var p := BOARD_ORIGIN + Vector2(float(x) * PITCH, 0.0)
		_round_rect(Rect2(p, Vector2(CELL, BOARD_SPAN - (PITCH - CELL))), col, 10.0)

func _draw_ghost(org: Vector2) -> void:
	var cells: Array = current_shapes[dragging_index]
	var anchor := Vector2i(roundi((org.x - BOARD_ORIGIN.x) / PITCH), roundi((org.y - BOARD_ORIGIN.y) / PITCH))
	var ok := _can_place(cells, anchor)
	var col := Color(0.35, 0.95, 0.5, 0.45) if ok else Color(0.95, 0.35, 0.4, 0.45)
	for c in cells:
		var x: int = anchor.x + c.x
		var y: int = anchor.y + c.y
		if x >= 0 and x < BOARD_SIZE and y >= 0 and y < BOARD_SIZE:
			var p := BOARD_ORIGIN + Vector2(float(x) * PITCH, float(y) * PITCH)
			_round_rect(Rect2(p, Vector2(CELL, CELL)), col, 10.0)

func _draw_dock() -> void:
	for i in range(current_shapes.size()):
		if i == dragging_index:
			continue
		var r := _slot_rect(i)
		_round_rect(Rect2(r.position + Vector2(0, 5), r.size), Color(0, 0, 0, 0.22), 20.0)
		_round_rect(r, DOCK_COLOR, 20.0)
		_draw_shape_at(current_shapes[i], _shape_dock_origin(i), shape_colors[i], 1.0)

func _draw_shape_at(cells: Array, org: Vector2, color: Color, alpha: float) -> void:
	var c2 := Color(color.r, color.g, color.b, alpha)
	for c in cells:
		var p := org + Vector2(float(c.x) * PITCH, float(c.y) * PITCH)
		_draw_cell(Rect2(p, Vector2(CELL, CELL)), c2)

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
	flash_time = 0.0
	_init_board()
	spawn_shapes()
	update_labels()
	queue_redraw()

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

func _save() -> void:
	var f := FileAccess.open("user://savegame.json", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"best_score": best_score}))
	f.close()
