extends Control

# GridBloom: Block Puzzle — v1.2 Bloom Candy
# Godot 4.x / GDScript
#
# v1 additions: original SFX, placement pop, confetti, floating score,
# combo banner, subtle screen shake, Bomb + Shuffle power-ups.
# v1.2: purple candy theme, combo ranks, no Christmas assets.

const BOARD_SIZE := 10
const CELL := 52.0
const PITCH := 58.0
const BOARD_ORIGIN := Vector2(70, 190)
const BOARD_SPAN := 580.0

const POINTS_PER_CELL := 10
const POINTS_PER_LINE := 100
const COMBO_BONUS := 25
const FLASH_DURATION := 0.35

const POP_DURATION := 0.24
const SHAKE_DURATION := 0.28
const FLOAT_DURATION := 0.9
const BANNER_DURATION := 1.0

const BG_TOP := Color(0.14, 0.06, 0.22)
const BG_BOTTOM := Color(0.24, 0.10, 0.34)
const PANEL_COLOR := Color(0.16, 0.08, 0.26, 0.98)
const EMPTY_COLOR := Color(0.22, 0.12, 0.32)
const DOCK_COLOR := Color(0.14, 0.06, 0.22)
const GOLD_TRIM := Color(1.0, 0.60, 0.90, 0.35)
const SNOW_COLOR := Color(0.90, 0.95, 1.0)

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
	Color(0.95, 0.45, 0.55),
	Color(0.45, 0.80, 0.95),
	Color(0.95, 0.75, 0.30),
	Color(0.55, 0.90, 0.55),
	Color(0.90, 0.55, 0.95),
	Color(0.72, 0.48, 1.00),
	Color(1.00, 0.55, 0.24),
	Color(1.00, 0.58, 0.77),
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

# Juice / feedback
var place_pops := {}          # cell key -> elapsed seconds
var particles := []           # {pos, vel, color, life, max, size}
var floaters := []            # {text, pos, color, life, max}
var combo_text := ""
var combo_time := 0.0
var shake_time := 0.0
var shake_strength := 0.0

# Power-ups
var bomb_mode := false
var bombs_left := 1
var shuffles_left := 1
var no_moves := false

var bg_tex: Texture2D = null
var sparkles := []
# Nodes
@onready var score_label := $ScoreLabel
@onready var best_label := $BestLabel
@onready var lines_label := $LinesLabel
@onready var timer_label := $TimerLabel
@onready var game_over_panel := $GameOverPanel
@onready var restart_button := $GameOverPanel/Card/RestartButton
@onready var home_button := $GameOverPanel/Card/HomeButton
@onready var home_top_button := $HomeTopButton
@onready var shuffle_button := $ShuffleButton
@onready var bomb_button := $BombButton
@onready var new_best_badge := $GameOverPanel/Card/NewBestBadge
@onready var trophy_icon := $GameOverPanel/Card/TrophyIcon

func _ready() -> void:
	rng.randomize()
	bg_tex = null
	var sparkles := []
	for i in range(40):
		sparkles.append([
			rng.randf_range(0.0, 720.0),
			rng.randf_range(0.0, 1280.0),
			rng.randf_range(0.5, 2.0),
			rng.randf_range(16.0, 54.0),
			rng.randf_range(0.0, TAU),
			rng.randf_range(0.16, 0.62),
		])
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
	_style_button(restart_button, Color(0.95, 0.45, 0.55))
	_style_button(home_button, Color(0.55, 0.90, 0.55))
	_style_button(home_top_button, Color(0.55, 0.90, 0.55))
	home_top_button.add_theme_font_size_override("font_size", 24)
	_style_button(shuffle_button, Color(0.45, 0.80, 0.95))
	style_power_button(shuffle_button)
	_style_button(bomb_button, Color(0.95, 0.55, 0.95))
	style_power_button(bomb_button)
	restart_button.pressed.connect(_on_restart)
	home_button.pressed.connect(_on_home)
	home_top_button.pressed.connect(_on_home)
	shuffle_button.pressed.connect(_on_shuffle_pressed)
	bomb_button.pressed.connect(_on_bomb_pressed)
	_update_power_buttons()
	queue_redraw()
	set_process(true)

func style_power_button(btn: Button) -> void:
	btn.add_theme_font_size_override("font_size", 26)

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
	var disabled := sb.duplicate()
	disabled.bg_color = Color(0.28, 0.30, 0.38)
	disabled.shadow_size = 0
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_color_override("font_color", Color(0.07, 0.07, 0.12))
	btn.add_theme_color_override("font_hover_color", Color(0.07, 0.07, 0.12))
	btn.add_theme_color_override("font_pressed_color", Color(0.07, 0.07, 0.12))
	btn.add_theme_color_override("font_disabled_color", Color(0.62, 0.65, 0.72))
	btn.add_theme_font_size_override("font_size", 32)

func _init_board() -> void:
	board = []
	for y in range(BOARD_SIZE):
		var row := []
		for x in range(BOARD_SIZE):
			row.append(null)
		board.append(row)

func _process(delta: float) -> void:
	var dirty := false

	for s in sparkles:
		s[1] += s[3] * delta
		s[0] += sin(Time.get_ticks_msec() / 1600.0 + s[4]) * 6.0 * delta
		if s[1] > 1290.0:
			s[1] = -12.0
			s[0] = rng.randf_range(0.0, 720.0)
		if s[0] < -12.0:
			s[0] = 732.0
		elif s[0] > 732.0:
			s[0] = -12.0
	dirty = true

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
		dirty = true

	if not place_pops.is_empty():
		for key in place_pops.keys():
			place_pops[key] += delta
			if place_pops[key] >= POP_DURATION:
				place_pops.erase(key)
		dirty = true

	if not particles.is_empty():
		for i in range(particles.size() - 1, -1, -1):
			var p = particles[i]
			p["life"] -= delta
			if p["life"] <= 0.0:
				particles.remove_at(i)
				continue
			p["vel"] = p["vel"] + Vector2(0.0, 720.0 * delta)
			p["pos"] = p["pos"] + p["vel"] * delta
		dirty = true

	if not floaters.is_empty():
		for i in range(floaters.size() - 1, -1, -1):
			var f = floaters[i]
			f["life"] -= delta
			if f["life"] <= 0.0:
				floaters.remove_at(i)
				continue
			f["pos"] = f["pos"] + Vector2(0.0, -46.0 * delta)
		dirty = true

	if combo_time > 0.0:
		combo_time -= delta
		if combo_time <= 0.0:
			combo_time = 0.0
			combo_text = ""
		dirty = true

	if shake_time > 0.0:
		shake_time -= delta
		if shake_time < 0.0:
			shake_time = 0.0
		dirty = true

	if bomb_mode:
		dirty = true

	if dirty:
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
		place_pops[y * BOARD_SIZE + x] = 0.0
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
				if board[y][x] != null:
					_spawn_cell_particles(x, y, board[y][x], 1)
		for x in cols:
			for y in range(BOARD_SIZE):
				if board[y][x] != null:
					_spawn_cell_particles(x, y, board[y][x], 1)

		AudioManager.play("clear", -2.0)
		if total >= 2 or combo >= 2:
			AudioManager.play("combo", -3.0)
		if total >= 4:
			combo_text = "LEGENDARY!"
		elif total == 3:
			combo_text = "BRILLIANT!"
		elif total == 2:
			combo_text = "BLOOMING!"
		elif combo >= 2:
			combo_text = "FRESH! x" + str(combo)
		if combo_text != "":
			combo_time = BANNER_DURATION
		var shake_amount: float = 5.0 + float(total) * 3.0
		if combo >= 3:
			shake_amount += 3.0
		shake_time = SHAKE_DURATION
		shake_strength = minf(shake_amount, 18.0)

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
					no_moves = false
					return false
	if bombs_left > 0 or shuffles_left > 0:
		if not no_moves:
			no_moves = true
			combo_text = "NO MOVES!"
			combo_time = BANNER_DURATION
			AudioManager.play("invalid", -4.0)
		return false
	no_moves = false
	_end_game()
	return true

func _end_game() -> void:
	if game_over:
		return
	game_over = true
	bomb_mode = false
	_update_power_buttons()
	game_over_panel.visible = true
	game_over_panel.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(game_over_panel, "modulate:a", 1.0, 0.28)
	var is_new_best := score > best_score
	if is_new_best:
		best_score = score
		new_best_badge.visible = true
		trophy_icon.visible = true
		_save()
	$GameOverPanel/Card/FinalScore.text = str(score)
	$GameOverPanel/Card/BestScoreLabel.text = "Best: " + str(best_score)
	AudioManager.play("gameover", -2.0)
	shake_time = SHAKE_DURATION
	shake_strength = 10.0
	if not is_new_best:
		_save()

# ---------- Power-ups ----------

func _update_power_buttons() -> void:
	shuffle_button.text = "Shuffle (%d)" % shuffles_left
	shuffle_button.disabled = shuffles_left <= 0 or game_over
	bomb_button.text = "Tap cell!" if bomb_mode else ("Bomb (%d)" % bombs_left)
	bomb_button.disabled = bombs_left <= 0 or game_over

func _on_shuffle_pressed() -> void:
	if game_over or shuffles_left <= 0:
		return
	shuffles_left -= 1
	dragging_index = -1
	bomb_mode = false
	no_moves = false
	spawn_shapes()
	AudioManager.play("shuffle", -3.0)
	AudioManager.play("power", -8.0)
	floaters.append({
		"text": "Shuffled!",
		"pos": Vector2(360.0, 470.0),
		"color": Color(0.45, 0.95, 0.85),
		"life": FLOAT_DURATION,
		"max": FLOAT_DURATION,
	})
	_update_power_buttons()
	queue_redraw()
	_check_game_over()

func _on_bomb_pressed() -> void:
	if game_over or bombs_left <= 0:
		return
	bomb_mode = not bomb_mode
	AudioManager.play("click", -4.0)
	if bomb_mode:
		AudioManager.play("power", -7.0)
	_update_power_buttons()
	queue_redraw()

func _detonate(cell: Vector2i) -> void:
	if bombs_left <= 0:
		return
	bombs_left -= 1
	bomb_mode = false
	no_moves = false
	for y in range(max(0, cell.y - 1), min(BOARD_SIZE, cell.y + 2)):
		for x in range(max(0, cell.x - 1), min(BOARD_SIZE, cell.x + 2)):
			if board[y][x] != null:
				var col: Color = board[y][x]
				board[y][x] = null
				_spawn_cell_particles(x, y, col, 2)
	var center := BOARD_ORIGIN + Vector2(float(cell.x) * PITCH + CELL * 0.5, float(cell.y) * PITCH + CELL * 0.5)
	_spawn_burst(center, Color(1.0, 0.58, 0.18), 24, 320.0)
	AudioManager.play("bomb", -1.0)
	shake_time = SHAKE_DURATION
	shake_strength = 16.0
	floaters.append({
		"text": "BOOM!",
		"pos": center,
		"color": Color(1.0, 0.72, 0.25),
		"life": 0.7,
		"max": 0.7,
	})
	_update_power_buttons()
	update_labels()
	queue_redraw()
	_check_game_over()

func _point_to_cell(pos: Vector2) -> Vector2i:
	var local := pos - BOARD_ORIGIN
	if local.x < 0.0 or local.y < 0.0:
		return Vector2i(-1, -1)
	var x := int(floor(local.x / PITCH))
	var y := int(floor(local.y / PITCH))
	if x < 0 or x >= BOARD_SIZE or y < 0 or y >= BOARD_SIZE:
		return Vector2i(-1, -1)
	return Vector2i(x, y)

# ---------- Input ----------

func _input(event: InputEvent) -> void:
	if game_over:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_handle_press(event.position)
		else:
			_try_drop(event.position)
	elif event is InputEventMouseMotion and dragging_index != -1:
		dragging_pos = event.position
		queue_redraw()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_handle_press(event.position)
		else:
			_try_drop(event.position)
	elif event is InputEventScreenDrag and dragging_index != -1:
		dragging_pos = event.position
		queue_redraw()

func _handle_press(pos: Vector2) -> void:
	if bomb_mode:
		var cell := _point_to_cell(pos)
		if cell.x >= 0:
			_detonate(cell)
		return
	_try_pick(pos)

func _try_pick(pos: Vector2) -> void:
	for i in range(current_shapes.size()):
		var r := _slot_rect(i)
		if r.has_point(pos):
			dragging_index = i
			dragging_pos = pos
			grab_offset = pos - _shape_dock_origin(i)
			AudioManager.play("pick", -5.0, 1.0 + rng.randf_range(-0.03, 0.03))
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
		var before := score
		current_shapes.remove_at(i)
		shape_colors.remove_at(i)
		_place_shape(cells, anchor, color)
		dragging_index = -1
		AudioManager.play("place", -3.0, 1.0 + rng.randf_range(-0.04, 0.04))
		var gained := score - before
		if gained > 0:
			floaters.append({
				"text": "+" + str(gained),
				"pos": _shape_center(cells, anchor) + Vector2(0.0, -14.0),
				"color": Color(1.0, 0.90, 0.42),
				"life": FLOAT_DURATION,
				"max": FLOAT_DURATION,
			})
		if current_shapes.is_empty():
			spawn_shapes()
		_check_game_over()
	else:
		dragging_index = -1
		AudioManager.play("invalid", -5.0)

	update_labels()
	queue_redraw()

func _shape_center(cells: Array, anchor: Vector2i) -> Vector2:
	var sum := Vector2.ZERO
	for c in cells:
		sum += BOARD_ORIGIN + Vector2(float(anchor.x + c.x) * PITCH + CELL * 0.5, float(anchor.y + c.y) * PITCH + CELL * 0.5)
	return sum / float(cells.size())

# ---------- Particles ----------

func _spawn_cell_particles(x: int, y: int, color: Color, count: int) -> void:
	var center := BOARD_ORIGIN + Vector2(float(x) * PITCH + CELL * 0.5, float(y) * PITCH + CELL * 0.5)
	for i in range(count):
		var ang := rng.randf_range(-PI, 0.0)
		var speed := rng.randf_range(70.0, 280.0)
		var life := rng.randf_range(0.38, 0.72)
		particles.append({
			"pos": center + Vector2(rng.randf_range(-12.0, 12.0), rng.randf_range(-12.0, 12.0)),
			"vel": Vector2(cos(ang), sin(ang)) * speed,
			"color": color.lightened(0.22),
			"life": life,
			"max": life,
			"size": rng.randf_range(4.0, 9.0),
		})

func _spawn_burst(center: Vector2, color: Color, count: int, speed_max: float) -> void:
	for i in range(count):
		var ang := rng.randf() * TAU
		var speed := rng.randf_range(speed_max * 0.35, speed_max)
		var life := rng.randf_range(0.35, 0.75)
		particles.append({
			"pos": center,
			"vel": Vector2(cos(ang), sin(ang)) * speed,
			"color": color,
			"life": life,
			"max": life,
			"size": rng.randf_range(4.0, 10.0),
		})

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

	if bg_tex != null:
		draw_texture_rect(bg_tex, Rect2(Vector2.ZERO, sz), false)
	else:
		var bands := 48
		for i in range(bands):
			var f := float(i) / float(bands)
			var col := BG_TOP.lerp(BG_BOTTOM, f)
			draw_rect(Rect2(0.0, f * sz.y, sz.x, sz.y / float(bands) + 1.0), col, true)

	for s in sparkles:
		var a: float = 0.30 + 0.70 * abs(sin(Time.get_ticks_msec() / 400.0 + s[4]))
		draw_circle(Vector2(s[0], s[1]), s[2], Color(1.0, 0.90, 1.0, s[5] * a))

	# Glow behind board
	for i in range(12):
		var rad := 220.0 - float(i) * 16.0
		draw_circle(Vector2(360, 600), rad, Color(1.0, 0.60, 0.90, 0.008))

	var offset := Vector2.ZERO
	if shake_time > 0.0:
		var k: float = shake_time / SHAKE_DURATION
		offset = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * shake_strength * k
	draw_set_transform(offset, 0.0, Vector2.ONE)

	# Board panel with soft shadow and candy trim
	var panel := Rect2(BOARD_ORIGIN - Vector2(16, 16), Vector2(BOARD_SPAN + 32.0, BOARD_SPAN + 32.0))
	_round_rect(Rect2(panel.position + Vector2(0, 7), panel.size), Color(0, 0, 0, 0.28), 28.0)
	_round_rect(Rect2(panel.position - Vector2(4, 4), panel.size + Vector2(8, 8)), GOLD_TRIM, 32.0)
	_round_rect(panel, PANEL_COLOR, 28.0)

	_draw_board()
	if flash_time > 0.0:
		_draw_flash()
	if dragging_index != -1 and dragging_index < current_shapes.size():
		_draw_ghost(dragging_pos - grab_offset)
	_draw_dock()
	if dragging_index != -1 and dragging_index < current_shapes.size():
		_draw_shape_at(current_shapes[dragging_index], dragging_pos - grab_offset, shape_colors[dragging_index], 1.0)
	_draw_particles()
	_draw_floaters()
	_draw_banner()
	_draw_bomb_hint()
	_draw_no_moves_hint()

	if game_over_panel.visible:
		_draw_trophy()

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_board() -> void:
	for y in range(BOARD_SIZE):
		for x in range(BOARD_SIZE):
			var p := BOARD_ORIGIN + Vector2(float(x) * PITCH, float(y) * PITCH)
			var rect := Rect2(p, Vector2(CELL, CELL))
			if board[y][x] != null:
				var pop_t: float = place_pops.get(y * BOARD_SIZE + x, -1.0)
				if pop_t >= 0.0:
					var prog: float = clampf(pop_t / POP_DURATION, 0.0, 1.0)
					var scale: float = 0.66 + 0.34 * _ease_out_back(prog)
					var cell_size := Vector2(CELL, CELL) * scale
					var cell_rect := Rect2(p + (Vector2(CELL, CELL) - cell_size) * 0.5, cell_size)
					_draw_cell(cell_rect, board[y][x])
				else:
					_draw_cell(rect, board[y][x])
			else:
				_round_rect(rect, EMPTY_COLOR, 10.0)

func _ease_out_back(p: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	var q := p - 1.0
	return 1.0 + c3 * q * q * q + c1 * q * q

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

func _draw_particles() -> void:
	for p in particles:
		var a: float = clampf(float(p["life"]) / float(p["max"]), 0.0, 1.0)
		var col: Color = p["color"]
		var s: float = float(p["size"]) * (0.45 + 0.55 * a)
		var pos: Vector2 = p["pos"]
		draw_rect(Rect2(pos - Vector2(s, s) * 0.5, Vector2(s, s)), Color(col.r, col.g, col.b, a), true)

func _draw_floaters() -> void:
	var font := ThemeDB.fallback_font
	for f in floaters:
		var a: float = clampf(float(f["life"]) / float(f["max"]), 0.0, 1.0)
		var col: Color = f["color"]
		var txt: String = f["text"]
		var size := 34
		var pos: Vector2 = f["pos"]
		var w: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var draw_pos := pos - Vector2(w * 0.5, 0.0)
		draw_string(font, draw_pos + Vector2(2, 2), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, a * 0.55))
		draw_string(font, draw_pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(col.r, col.g, col.b, a))

func _draw_banner() -> void:
	if combo_time <= 0.0 or combo_text == "":
		return
	var font := ThemeDB.fallback_font
	var size := 54
	var view_w: float = get_viewport_rect().size.x
	var w: float = font.get_string_size(combo_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var alpha: float = clampf(combo_time / 0.35, 0.0, 1.0)
	var pos := Vector2((view_w - w) * 0.5, BOARD_ORIGIN.y + 122.0 - (1.0 - combo_time) * 10.0)
	draw_string(font, pos + Vector2(3, 3), combo_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.55 * alpha))
	draw_string(font, pos, combo_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1.0, 0.86, 0.30, alpha))

func _draw_bomb_hint() -> void:
	if not bomb_mode:
		return
	var pulse: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() / 140.0)
	var outer := Rect2(BOARD_ORIGIN - Vector2(22, 22), Vector2(BOARD_SPAN + 44.0, BOARD_SPAN + 44.0))
	draw_rect(outer, Color(1.0, 0.42, 0.30, 0.10 + 0.12 * pulse), false, 5.0)
	var font := ThemeDB.fallback_font
	var size := 24
	var txt := "Tap a cell to blast 3x3"
	var view_w: float = get_viewport_rect().size.x
	var w: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(font, Vector2((view_w - w) * 0.5, 822.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1.0, 0.62, 0.35, 0.95))

func _draw_no_moves_hint() -> void:
	if not no_moves or bomb_mode:
		return
	var font := ThemeDB.fallback_font
	var size := 23
	var txt := "No moves left - use Shuffle or Bomb!"
	var view_w: float = get_viewport_rect().size.x
	var w: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(font, Vector2((view_w - w) * 0.5, 822.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1.0, 0.55, 0.35, 0.95))

func _draw_trophy() -> void:
	var cx := 360.0
	var cy := 130.0
	var scale := 1.0 + 0.1 * sin(Time.get_ticks_msec() / 200.0)
	draw_rect(Rect2(cx - 14 * scale, cy + 20 * scale, 28 * scale, 8 * scale), Color(1, 0.85, 0.2, 1), true, 3)
	draw_rect(Rect2(cx - 18 * scale, cy + 8 * scale, 36 * scale, 14 * scale), Color(1, 0.85, 0.2, 1), true, 4)
	draw_rect(Rect2(cx - 22 * scale, cy, 44 * scale, 8 * scale), Color(1, 0.85, 0.2, 1), true, 4)
	draw_rect(Rect2(cx - 26 * scale, cy + 4 * scale, 6 * scale, 12 * scale), Color(1, 0.85, 0.2, 0.7), true, 3)
	draw_rect(Rect2(cx + 20 * scale, cy + 4 * scale, 6 * scale, 12 * scale), Color(1, 0.85, 0.2, 0.7), true, 3)
	draw_rect(Rect2(cx - 10 * scale, cy + 2 * scale, 20 * scale, 4 * scale), Color(1, 1, 1, 0.4), true, 2)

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
	AudioManager.play("click", -4.0)
	game_over = false
	game_over_panel.visible = false
	game_over_panel.modulate = Color(1, 1, 1, 1)
	new_best_badge.visible = false
	trophy_icon.visible = false
	score = 0
	combo = 0
	lines_total = 0
	time_left = 180.0
	flash_time = 0.0
	bombs_left = 1
	shuffles_left = 1
	bomb_mode = false
	no_moves = false
	place_pops.clear()
	particles.clear()
	floaters.clear()
	combo_text = ""
	combo_time = 0.0
	shake_time = 0.0
	_init_board()
	spawn_shapes()
	_update_power_buttons()
	update_labels()
	queue_redraw()

func _on_home() -> void:
	AudioManager.play("click", -4.0)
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
