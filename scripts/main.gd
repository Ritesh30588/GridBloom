extends Control

# GridBloom: Block Puzzle — v1.2 Bloom Candy
# Godot 4.x / GDScript
#
# v1 additions: original SFX, placement pop, confetti, floating score,
# combo banner, subtle screen shake, Bomb + Shuffle power-ups.
# v1.2: purple candy theme, combo ranks, no Christmas assets.

const DEFAULT_BOARD_SIZE := 10
const COMBO_WINDOW := 3
const BOARD_CLEAR_BONUS := 300
const THEME_FADE := 0.85

const POINTS_PER_CELL := 10
const POINTS_PER_LINE := 100
const COMBO_BONUS := 25
const FLASH_DURATION := 0.35

const POP_DURATION := 0.24
const SHAKE_DURATION := 0.28
const FLOAT_DURATION := 0.9
const BANNER_DURATION := 1.0

const BG_TOP := Color(0.16, 0.34, 0.78)
const BG_BOTTOM := Color(0.07, 0.14, 0.38)
const PANEL_COLOR := Color(0.13, 0.24, 0.50, 0.98)
const EMPTY_COLOR := Color(0.17, 0.30, 0.58)
const DOCK_COLOR := Color(0.12, 0.22, 0.46)
const GOLD_TRIM := Color(0.55, 0.78, 1.0, 0.40)
const SNOW_COLOR := Color(0.90, 0.95, 1.0)

# Base shapes only. Every rotation is generated at startup so each piece is
# omni-directional (a line can come horizontal or vertical, a rectangle can be
# flat or upright, corners point any way, etc.).
const SHAPE_BASES := [
	[Vector2i(0,0)],                                                              # single
	[Vector2i(0,0), Vector2i(1,0)],                                               # domino
	[Vector2i(0,0), Vector2i(1,0), Vector2i(2,0)],                                # line of 3
	[Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(3,0)],                 # line of 4
	[Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(3,0), Vector2i(4,0)],  # line of 5
	[Vector2i(0,0), Vector2i(1,0), Vector2i(0,1), Vector2i(1,1)],                 # 2x2 square
	[Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(0,1), Vector2i(1,1), Vector2i(2,1)],  # 2x3 rectangle
	[Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(0,1), Vector2i(1,1), Vector2i(2,1), Vector2i(0,2), Vector2i(1,2), Vector2i(2,2)],  # 3x3 square
	[Vector2i(0,0), Vector2i(1,0), Vector2i(0,1)],                                # small corner (3)
	[Vector2i(0,0), Vector2i(0,1), Vector2i(0,2), Vector2i(1,2)],                 # L (4)
	[Vector2i(1,0), Vector2i(1,1), Vector2i(1,2), Vector2i(0,2)],                 # J (4)
	[Vector2i(0,0), Vector2i(1,0), Vector2i(2,0), Vector2i(1,1)],                 # T (4)
	[Vector2i(1,0), Vector2i(2,0), Vector2i(0,1), Vector2i(1,1)],                 # S (4)
	[Vector2i(0,0), Vector2i(1,0), Vector2i(1,1), Vector2i(2,1)],                 # Z (4)
	[Vector2i(1,0), Vector2i(0,1), Vector2i(1,1), Vector2i(2,1), Vector2i(1,2)],  # plus (5)
	[Vector2i(0,0), Vector2i(0,1), Vector2i(0,2), Vector2i(1,2), Vector2i(2,2)],  # big corner (5)
]

var SHAPES: Array = []

const PALETTE := [
	Color(1.0, 0.55, 0.65),
	Color(0.50, 0.85, 1.0),
	Color(1.0, 0.80, 0.30),
	Color(0.60, 0.95, 0.60),
	Color(0.95, 0.55, 1.0),
	Color(0.72, 0.48, 1.00),
	Color(1.00, 0.55, 0.24),
	Color(1.00, 0.58, 0.77),
]

# State
var board := []
var board_size := DEFAULT_BOARD_SIZE
var block_px := 52.0
var pitch := 58.0
var board_origin := Vector2(70, 190)
var board_span := 580.0
var score := 0
var best_score := 0
var lines_total := 0
var combo := 0
var combo_grace := 0
var game_over := false

var current_shapes := []
var shape_colors := []

var dragging_index := -1
var dragging_pos := Vector2.ZERO
var grab_offset := Vector2.ZERO

var mode := "classic"
var time_left := 180.0
var rng := RandomNumberGenerator.new()

# Adventure
var level := 1
var target_score := 0
var level_complete := false

# Game-over / level-complete state
var new_best_this_run := false
var end_reason := "GAME OVER"

# Combo banner colour
var combo_color := Color(1.0, 0.86, 0.30)

var flash_rows := []
var flash_cols := []
var flash_time := 0.0

var gloss_box: StyleBoxFlat

# Themes (smooth cross-fade between two palettes)
var theme_index := 0
var theme_prev := 0
var theme_mix := 1.0
var auto_theme := true

# Board-clear celebration
var board_clear_time := 0.0
var board_clear_count := 0
var board_clear_bonus := 0

# Small toast for achievements / daily bloom
var toast_text := ""
var toast_time := 0.0
var toast_color := Color(1.0, 0.86, 0.35)

# Run stats
var run_lines := 0
var run_blocks := 0
var run_best_combo := 0

# Juice / feedback
var place_pops := {}          # cell key -> elapsed seconds
var particles := []           # {pos, vel, color, life, max, size}
var floaters := []            # {text, pos, color, life, max}
var combo_text := ""
var combo_time := 0.0
var place_msg_text := ""
var place_msg_time := 0.0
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
@onready var gear_button := $GearButton
@onready var shuffle_button := $ShuffleButton
@onready var bomb_button := $BombButton
@onready var new_best_badge := $GameOverPanel/Card/NewBestBadge
@onready var heading_label := $GameOverPanel/Card/Heading
@onready var percent_label := $GameOverPanel/Card/PercentLabel
@onready var trophy_display := $GameOverPanel/Card/TrophyDisplay
@onready var final_score_label := $GameOverPanel/Card/FinalScore
@onready var best_score_label := $GameOverPanel/Card/BestScoreLabel
@onready var settings_panel := $SettingsPanel
@onready var settings_sound_button := $SettingsPanel/Card/SoundButton
@onready var settings_music_button := $SettingsPanel/Card/MusicButton
@onready var settings_theme_button := $SettingsPanel/Card/ThemeButton
@onready var settings_resume_button := $SettingsPanel/Card/ResumeButton
@onready var settings_replay_button := $SettingsPanel/Card/ReplayButton
@onready var settings_home_button := $SettingsPanel/Card/HomeButton
@onready var level_panel := $LevelPanel
@onready var level_title := $LevelPanel/Card/Title
@onready var stars_label := $LevelPanel/Card/StarsLabel
@onready var level_score_label := $LevelPanel/Card/LevelScore
@onready var next_button := $LevelPanel/Card/NextButton
@onready var level_home_button := $LevelPanel/Card/HomeButton

func _ready() -> void:
	rng.randomize()
	bg_tex = null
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
	gloss_box.bg_color = Color(1, 1, 1, 0.13)
	gloss_box.set_corner_radius_all(4)
	_load_save()

	if typeof(GameState) != TYPE_NIL:
		mode = GameState.selected_mode
		theme_index = GameState.theme_index
		theme_prev = theme_index
		auto_theme = GameState.auto_theme
		if mode == "adventure":
			level = GameState.selected_level
			target_score = GameState.level_target(level)
		var daily: Dictionary = GameState.claim_daily()
		if bool(daily.get("new", false)):
			toast_text = "DAILY BLOOM!  Day " + str(daily.get("streak", 1))
			toast_color = Color(1.0, 0.86, 0.32)
			toast_time = 2.2
			AudioManager.play("daily", -3.0)
	_apply_mode_layout()
	_init_board()

	if mode == "daily":
		var d := Time.get_date_dict_from_system()
		rng.seed = d["year"] * 10000 + d["month"] * 100 + d["day"]
	elif mode == "time":
		time_left = 180.0

	spawn_shapes()
	update_labels()
	_style_button(restart_button, Color(1.0, 0.55, 0.65))
	_style_button(home_button, Color(0.60, 0.95, 0.60))
	_style_icon_button(gear_button)
	_style_button(shuffle_button, Color(0.50, 0.85, 1.0))
	style_power_button(shuffle_button)
	_style_button(bomb_button, Color(0.95, 0.55, 1.0))
	style_power_button(bomb_button)
	_style_button(next_button, Color(0.50, 0.85, 1.0))
	_style_button(level_home_button, Color(0.60, 0.95, 0.60))
	_style_button(settings_sound_button, Color(0.55, 0.90, 1.0))
	_style_button(settings_music_button, Color(0.95, 0.72, 1.0))
	_style_button(settings_theme_button, Color(0.72, 0.62, 1.0))
	_style_button(settings_resume_button, Color(0.60, 0.95, 0.60))
	_style_button(settings_replay_button, Color(1.0, 0.78, 0.45))
	_style_button(settings_home_button, Color(0.70, 0.82, 1.0))
	restart_button.pressed.connect(_on_restart)
	home_button.pressed.connect(_on_home)
	gear_button.pressed.connect(_open_settings)
	shuffle_button.pressed.connect(_on_shuffle_pressed)
	bomb_button.pressed.connect(_on_bomb_pressed)
	next_button.pressed.connect(_on_next_level)
	level_home_button.pressed.connect(_on_home)
	settings_resume_button.pressed.connect(_close_settings)
	settings_replay_button.pressed.connect(_on_settings_replay)
	settings_home_button.pressed.connect(_on_settings_home)
	settings_sound_button.pressed.connect(_toggle_sound)
	settings_music_button.pressed.connect(_toggle_music)
	settings_theme_button.pressed.connect(_cycle_theme)
	_refresh_settings_buttons()
	_update_power_buttons()
	queue_redraw()
	set_process(true)

func style_power_button(btn: Button) -> void:
	btn.add_theme_font_size_override("font_size", 26)

# Icon-only button: no rounded panel, the icon itself is drawn in _draw().
func _style_icon_button(btn: Button) -> void:
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		btn.add_theme_stylebox_override(state, empty)
	btn.text = ""
	btn.focus_mode = Control.FOCUS_NONE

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

func _apply_mode_layout() -> void:
	board_size = 8 if mode == "classic8" else DEFAULT_BOARD_SIZE
	if board_size == 8:
		pitch = 70.0
		block_px = 62.0
		board_origin = Vector2(84, 190)
	else:
		pitch = 58.0
		block_px = 52.0
		board_origin = Vector2(70, 190)
	board_span = float(board_size - 1) * pitch + block_px

func _theme_col(key: String) -> Color:
	var a: Color = BloomThemes.theme(theme_prev)[key]
	var b: Color = BloomThemes.theme(theme_index)[key]
	return a.lerp(b, clampf(theme_mix, 0.0, 1.0))

func _theme_label() -> String:
	if auto_theme:
		return "Theme: Auto"
	return "Theme: " + BloomThemes.theme_name(theme_index)

func _cycle_theme() -> void:
	theme_prev = theme_index
	if auto_theme:
		auto_theme = false
		theme_index = posmod(theme_index + 1, BloomThemes.count())
	else:
		theme_index = posmod(theme_index + 1, BloomThemes.count())
		if theme_index == 0:
			auto_theme = true
	theme_mix = 0.0
	if typeof(GameState) != TYPE_NIL:
		GameState.theme_index = theme_index
		GameState.auto_theme = auto_theme
		GameState.save_profile()
	AudioManager.play("theme", -5.0)
	_refresh_settings_buttons()
	queue_redraw()

func _advance_theme() -> void:
	if not auto_theme:
		return
	theme_prev = theme_index
	theme_index = posmod(theme_index + 1, BloomThemes.count())
	theme_mix = 0.0
	if typeof(GameState) != TYPE_NIL:
		GameState.theme_index = theme_index
		GameState.save_profile()
	AudioManager.play("theme", -4.0)

func _show_toast(text: String, color: Color, seconds: float = 2.0) -> void:
	toast_text = text
	toast_color = color
	toast_time = seconds

func _unlock_toast(id: String) -> void:
	if typeof(GameState) == TYPE_NIL:
		return
	if GameState.unlock(id):
		_show_toast("ACHIEVEMENT  " + String(GameState.ACHIEVEMENTS[id]), Color(1.0, 0.86, 0.35), 2.0)
		AudioManager.play("achievement", -4.0)

func _init_board() -> void:
	board = []
	for y in range(board_size):
		var row := []
		for x in range(board_size):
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

	if mode == "time" and not game_over and not settings_panel.visible:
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

	if toast_time > 0.0:
		toast_time -= delta
		if toast_time <= 0.0:
			toast_time = 0.0
			toast_text = ""
		dirty = true

	if board_clear_time > 0.0:
		board_clear_time -= delta
		if board_clear_time < 0.0:
			board_clear_time = 0.0
		dirty = true

	if theme_mix < 1.0:
		theme_mix = minf(1.0, theme_mix + delta / THEME_FADE)
		dirty = true

	if place_msg_time > 0.0:
		place_msg_time -= delta
		if place_msg_time <= 0.0:
			place_msg_time = 0.0
			place_msg_text = ""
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

func _shape_pixel_size(cells: Array, scale: float = 1.0) -> Vector2:
	var b := _shape_bounds(cells)
	return Vector2(float(b.x - 1) * pitch * scale + block_px * scale, float(b.y - 1) * pitch * scale + block_px * scale)

# Largest long shapes (5-line, 3x3) do not fit a tray slot at board scale, so
# the tray draws them slightly smaller while dragging still uses full size.
func _dock_scale(cells: Array) -> float:
	var sz := _shape_pixel_size(cells)
	var k := 1.0
	if sz.x > 184.0:
		k = minf(k, 184.0 / sz.x)
	if sz.y > 214.0:
		k = minf(k, 214.0 / sz.y)
	return k

func _slot_rect(i: int) -> Rect2:
	return Rect2(Vector2(30.0 + float(i) * 220.0, 840.0), Vector2(200.0, 240.0))

func _shape_dock_origin(i: int) -> Vector2:
	var cells: Array = current_shapes[i]
	var sz := _shape_pixel_size(cells, _dock_scale(cells))
	var r := _slot_rect(i)
	return r.position + (r.size - sz) * 0.5

func _normalize_shape(cells: Array) -> Array:
	var min_x := 99
	var min_y := 99
	for c in cells:
		min_x = mini(min_x, c.x)
		min_y = mini(min_y, c.y)
	var out := []
	for c in cells:
		out.append(Vector2i(c.x - min_x, c.y - min_y))
	out.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	return out

func _rotate_shape(cells: Array) -> Array:
	var out := []
	for c in cells:
		out.append(Vector2i(-c.y, c.x))
	return _normalize_shape(out)

# Builds every unique rotation of every base shape. This is what makes the
# tray omni-directional: horizontal and vertical lines, flat and upright
# rectangles, and corners facing all four ways are all in the pool.
func _build_shape_variants() -> void:
	SHAPES = []
	var seen := {}
	for base in SHAPE_BASES:
		var cur: Array = _normalize_shape(base)
		for r in range(4):
			var key := ""
			for c in cur:
				key += "%d,%d;" % [c.x, c.y]
			if not seen.has(key):
				seen[key] = true
				SHAPES.append(cur)
			cur = _rotate_shape(cur)

func spawn_shapes() -> void:
	if SHAPES.is_empty():
		_build_shape_variants()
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
		if x < 0 or x >= board_size or y < 0 or y >= board_size:
			return false
		if board[y][x] != null:
			return false
	return true

func _place_shape(cells: Array, anchor: Vector2i, color: Color) -> void:
	for c in cells:
		var x: int = anchor.x + c.x
		var y: int = anchor.y + c.y
		board[y][x] = color
		place_pops[y * board_size + x] = 0.0
	score += cells.size() * POINTS_PER_CELL
	run_blocks += cells.size()
	if typeof(GameState) != TYPE_NIL:
		GameState.add_blocks(cells.size())
	_clear_lines()

func _clear_lines() -> void:
	var rows := []
	var cols := []
	for y in range(board_size):
		var full := true
		for x in range(board_size):
			if board[y][x] == null:
				full = false
				break
		if full:
			rows.append(y)
	for x in range(board_size):
		var full := true
		for y in range(board_size):
			if board[y][x] == null:
				full = false
				break
		if full:
			cols.append(x)

	var total: int = rows.size() + cols.size()
	if total > 0:
		combo += 1
		combo_grace = COMBO_WINDOW
		var mult: int = mini(combo + 1, 8)
		score += total * POINTS_PER_LINE * mult
		if total > 1:
			score += (total - 1) * 50
		lines_total += total
		run_lines += total
		run_best_combo = maxi(run_best_combo, combo)
		if typeof(GameState) != TYPE_NIL:
			GameState.add_lines(total, combo)
		flash_rows = rows.duplicate()
		flash_cols = cols.duplicate()
		flash_time = FLASH_DURATION

		for y in rows:
			for x in range(board_size):
				if board[y][x] != null:
					_spawn_cell_particles(x, y, board[y][x], 1)
		for x in cols:
			for y in range(board_size):
				if board[y][x] != null:
					_spawn_cell_particles(x, y, board[y][x], 1)

		if total == 1:
			AudioManager.play("clear_small", -2.0)
		elif total <= 3:
			AudioManager.play("clear_big", -2.0)
		else:
			AudioManager.play("clear_mega", -2.0)
		AudioManager.play("combo", -3.5, 1.0 + 0.045 * float(mini(combo, 7)))
		if total >= 4:
			combo_text = "LEGENDARY! x%d" % mult
			combo_color = Color(1.0, 0.82, 0.25)
		elif total == 3:
			combo_text = "BRILLIANT! x%d" % mult
			combo_color = Color(1.0, 0.42, 0.48)
		elif total == 2:
			combo_text = "PERFECT! x%d" % mult
			combo_color = Color(1.0, 0.58, 0.86)
		elif combo >= 2:
			combo_text = "COMBO x%d" % mult
			combo_color = Color(0.55, 0.86, 1.0)
		else:
			combo_text = "GOOD! x2"
			combo_color = Color(0.58, 1.0, 0.64)
		combo_time = BANNER_DURATION
		var shake_amount: float = 5.0 + float(total) * 3.0
		if combo >= 3:
			shake_amount += 3.0
		shake_time = SHAKE_DURATION
		shake_strength = minf(shake_amount, 18.0)

		for y in rows:
			for x in range(board_size):
				board[y][x] = null
		for x in cols:
			for y in range(board_size):
				board[y][x] = null

		var empty_board := true
		for y in range(board_size):
			for x in range(board_size):
				if board[y][x] != null:
					empty_board = false
					break
			if not empty_board:
				break
		if empty_board:
			_trigger_board_clear()

		if score > best_score:
			best_score = score
			if not new_best_this_run:
				new_best_this_run = true
				AudioManager.play("highscore", -5.0)
				_show_toast("NEW BEST!", Color(1.0, 0.86, 0.35), 1.8)
			_save()
		_unlock_toast("first_clear")
		if combo >= 4:
			_unlock_toast("combo_4")
		if score >= 1000:
			_unlock_toast("score_1000")
		if score >= 5000:
			_unlock_toast("score_5000")
		if mode == "adventure" and not level_complete and score >= target_score:
			_complete_level()
	elif combo > 0:
		combo_grace -= 1
		if combo_grace <= 0:
			combo = 0
			combo_grace = 0

func _trigger_board_clear() -> void:
	if board_clear_time > 0.0:
		return
	board_clear_time = 2.2
	board_clear_bonus = BOARD_CLEAR_BONUS
	score += BOARD_CLEAR_BONUS
	board_clear_count += 1
	if typeof(GameState) != TYPE_NIL:
		GameState.add_board_clear()
	var center := board_origin + Vector2(board_span, board_span) * 0.5
	_spawn_burst(center, Color(1.0, 0.86, 0.35), 46, 520.0)
	_spawn_burst(center, Color(0.55, 0.95, 1.0), 34, 380.0)
	for i in range(4):
		_spawn_burst(board_origin + Vector2((i % 2) * board_span, (i / 2) * board_span), Color(1.0, 0.80, 0.40), 18, 300.0)
	AudioManager.play("board_clear", -1.0)
	combo_text = ""
	combo_time = 0.0
	flash_time = FLASH_DURATION
	flash_rows = []
	flash_cols = []
	shake_time = 0.5
	shake_strength = 22.0
	_unlock_toast("board_clear")
	_advance_theme()
	if typeof(GameState) != TYPE_NIL:
		GameState.save_profile()

func _check_game_over() -> bool:
	if game_over or level_complete:
		return true
	if current_shapes.is_empty():
		return false
	for cells in current_shapes:
		for y in range(board_size):
			for x in range(board_size):
				if _can_place(cells, Vector2i(x, y)):
					no_moves = false
					return false
	if bombs_left > 0 or shuffles_left > 0:
		if not no_moves:
			no_moves = true
			combo_text = "NO SPACE LEFT!"
			combo_color = Color(1.0, 0.48, 0.38)
			combo_time = BANNER_DURATION
			AudioManager.play("invalid", -4.0)
		return false
	no_moves = false
	end_reason = "NO SPACE LEFT"
	_end_game()
	return true

func _end_game() -> void:
	if game_over or level_complete:
		return
	game_over = true
	bomb_mode = false
	_update_power_buttons()
	if score > best_score:
		best_score = score
		new_best_this_run = true
	game_over_panel.visible = true
	game_over_panel.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(game_over_panel, "modulate:a", 1.0, 0.28)
	if mode == "time" and time_left <= 0.0:
		heading_label.text = "TIME'S UP"
	else:
		heading_label.text = end_reason
	new_best_badge.visible = new_best_this_run
	percent_label.text = _percent_text(score)
	trophy_display.visible = true
	final_score_label.text = str(score)
	best_score_label.text = "Best %d   •   Lines %d   •   Combo x%d" % [best_score, run_lines, mini(run_best_combo + 1, 8)]
	AudioManager.play("gameover", -2.0)
	shake_time = SHAKE_DURATION
	shake_strength = 10.0
	if typeof(GameState) != TYPE_NIL:
		GameState.record_game(score)
	_save()

func _complete_level() -> void:
	if level_complete or game_over:
		return
	level_complete = true
	bomb_mode = false
	_update_power_buttons()
	var stars := 1
	if typeof(GameState) != TYPE_NIL:
		stars = GameState.complete_level(level, score)
	level_title.text = "LEVEL " + str(level) + " COMPLETE!"
	stars_label.text = _stars_text(stars)
	level_score_label.text = str(score)
	next_button.visible = typeof(GameState) == TYPE_NIL or level < GameState.MAX_LEVEL
	level_panel.visible = true
	level_panel.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(level_panel, "modulate:a", 1.0, 0.28)
	AudioManager.play("combo", -2.0)
	AudioManager.play("clear", -3.0)
	shake_time = SHAKE_DURATION
	shake_strength = 8.0
	if typeof(GameState) != TYPE_NIL:
		GameState.record_game(score)
	_save()

func _stars_text(stars: int) -> String:
	var out := ""
	for i in range(3):
		out += ("★" if i < stars else "☆")
		if i < 2:
			out += " "
	return out

func _check_level_progress() -> void:
	if mode == "adventure" and not level_complete and target_score > 0 and score >= target_score:
		_complete_level()

# ---------- Power-ups ----------

func _update_power_buttons() -> void:
	shuffle_button.text = "Shuffle (%d)" % shuffles_left
	shuffle_button.disabled = shuffles_left <= 0 or game_over or level_complete
	bomb_button.text = "Tap cell!" if bomb_mode else ("Bomb (%d)" % bombs_left)
	bomb_button.disabled = bombs_left <= 0 or game_over or level_complete
	gear_button.visible = not (game_over or level_complete)

func _on_shuffle_pressed() -> void:
	if game_over or shuffles_left <= 0 or board_clear_time > 0.0:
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
	if game_over or bombs_left <= 0 or board_clear_time > 0.0:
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
	for y in range(max(0, cell.y - 1), min(board_size, cell.y + 2)):
		for x in range(max(0, cell.x - 1), min(board_size, cell.x + 2)):
			if board[y][x] != null:
				var col: Color = board[y][x]
				board[y][x] = null
				_spawn_cell_particles(x, y, col, 2)
	var center := board_origin + Vector2(float(cell.x) * pitch + block_px * 0.5, float(cell.y) * pitch + block_px * 0.5)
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
	var local := pos - board_origin
	if local.x < 0.0 or local.y < 0.0:
		return Vector2i(-1, -1)
	var x := int(floor(local.x / pitch))
	var y := int(floor(local.y / pitch))
	if x < 0 or x >= board_size or y < 0 or y >= board_size:
		return Vector2i(-1, -1)
	return Vector2i(x, y)

# ---------- Input ----------

func _input(event: InputEvent) -> void:
	if settings_panel.visible:
		return
	if game_over or level_complete or board_clear_time > 0.0:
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
			var k := _dock_scale(current_shapes[i])
			grab_offset = (pos - _shape_dock_origin(i)) / k
			AudioManager.play("pick", -5.0, 1.0 + rng.randf_range(-0.03, 0.03))
			queue_redraw()
			return

func _try_drop(pos: Vector2) -> void:
	if dragging_index == -1:
		return
	var i := dragging_index
	var cells: Array = current_shapes[i]
	var org: Vector2 = (pos - grab_offset)
	var anchor := Vector2i(roundi((org.x - board_origin.x) / pitch), roundi((org.y - board_origin.y) / pitch))

	if _can_place(cells, anchor):
		var color: Color = shape_colors[i]
		var before := score
		current_shapes.remove_at(i)
		shape_colors.remove_at(i)
		_place_shape(cells, anchor, color)
		_maybe_place_msg(cells, anchor)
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
		_check_level_progress()
		_check_game_over()
	else:
		dragging_index = -1
		AudioManager.play("invalid", -5.0)

	update_labels()
	queue_redraw()

func _shape_center(cells: Array, anchor: Vector2i) -> Vector2:
	var sum := Vector2.ZERO
	for c in cells:
		sum += board_origin + Vector2(float(anchor.x + c.x) * pitch + block_px * 0.5, float(anchor.y + c.y) * pitch + block_px * 0.5)
	return sum / float(cells.size())

# ---------- Particles ----------

func _spawn_cell_particles(x: int, y: int, color: Color, count: int) -> void:
	var center := board_origin + Vector2(float(x) * pitch + block_px * 0.5, float(y) * pitch + block_px * 0.5)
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

func _cell_radius(px: float) -> float:
	return clampf(px * 0.10, 3.0, 6.0)

func _draw_cell(rect: Rect2, color: Color) -> void:
	# Crisp Block Blast-style square: small corner radius, dark rim and a
	# soft inner bevel instead of a pill-shaped gloss band.
	var rad := _cell_radius(rect.size.x)
	_round_rect(rect, color.darkened(0.18), rad)
	var inner := Rect2(rect.position + Vector2(1.2, 1.0), Vector2(rect.size.x - 2.4, rect.size.y - 2.6))
	_round_rect(inner, color, maxf(rad - 1.0, 2.0))
	var hi := Rect2(
		rect.position + Vector2(rect.size.x * 0.13, rect.size.y * 0.09),
		Vector2(rect.size.x * 0.74, rect.size.y * 0.26)
	)
	draw_style_box(gloss_box, hi)

func _draw() -> void:
	var sz := get_viewport_rect().size

	if bg_tex != null:
		draw_texture_rect(bg_tex, Rect2(Vector2.ZERO, sz), false)
	else:
		var bands := 48
		var top := _theme_col("bg_top")
		var bottom := _theme_col("bg_bottom")
		for i in range(bands):
			var f := float(i) / float(bands)
			var col := top.lerp(bottom, f)
			draw_rect(Rect2(0.0, f * sz.y, sz.x, sz.y / float(bands) + 1.0), col, true)

	# Themed texture layer (cross-fades with the colour palette)
	BloomThemes.draw_pattern(self, sz, theme_prev, 1.0 - theme_mix)
	BloomThemes.draw_pattern(self, sz, theme_index, theme_mix)

	var sparkle_col := _theme_col("sparkle")
	for s in sparkles:
		var a: float = 0.30 + 0.70 * abs(sin(Time.get_ticks_msec() / 400.0 + s[4]))
		draw_circle(Vector2(s[0], s[1]), s[2], Color(sparkle_col.r, sparkle_col.g, sparkle_col.b, s[5] * a))

	# Glow behind board
	var glow := _theme_col("glow")
	for i in range(12):
		var rad := 220.0 - float(i) * 16.0
		draw_circle(Vector2(360, 600), rad, Color(glow.r, glow.g, glow.b, 0.014))

	var offset := Vector2.ZERO
	if shake_time > 0.0:
		var k: float = shake_time / SHAKE_DURATION
		offset = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * shake_strength * k
	draw_set_transform(offset, 0.0, Vector2.ONE)

	# Board panel with soft shadow and candy trim
	var panel := Rect2(board_origin - Vector2(16, 16), Vector2(board_span + 32.0, board_span + 32.0))
	_round_rect(Rect2(panel.position + Vector2(0, 7), panel.size), Color(0, 0, 0, 0.28), 28.0)
	_round_rect(Rect2(panel.position - Vector2(4, 4), panel.size + Vector2(8, 8)), _theme_col("trim"), 32.0)
	_round_rect(panel, _theme_col("panel"), 28.0)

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
	_draw_progress()
	_draw_banner()
	_draw_board_clear()
	_draw_bomb_hint()
	_draw_no_moves_hint()

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_crown_score()
	if gear_button.visible:
		var bg_here := _theme_col("bg_top").lerp(_theme_col("bg_bottom"), 0.05)
		_draw_gear(Vector2(656, 60), 23.0, Color(0.96, 0.98, 1.0, 0.97), bg_here)
	_draw_place_msg()
	_draw_toast()

func _draw_board() -> void:
	for y in range(board_size):
		for x in range(board_size):
			var p := board_origin + Vector2(float(x) * pitch, float(y) * pitch)
			var rect := Rect2(p, Vector2(block_px, block_px))
			if board[y][x] != null:
				var pop_t: float = place_pops.get(y * board_size + x, -1.0)
				if pop_t >= 0.0:
					var prog: float = clampf(pop_t / POP_DURATION, 0.0, 1.0)
					var scale: float = 0.66 + 0.34 * _ease_out_back(prog)
					var cell_size := Vector2(block_px, block_px) * scale
					var cell_rect := Rect2(p + (Vector2(block_px, block_px) - cell_size) * 0.5, cell_size)
					_draw_cell(cell_rect, board[y][x])
				else:
					_draw_cell(rect, board[y][x])
			else:
				_round_rect(rect, _theme_col("empty"), _cell_radius(block_px))

func _ease_out_back(p: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	var q := p - 1.0
	return 1.0 + c3 * q * q * q + c1 * q * q

func _draw_flash() -> void:
	var a: float = (flash_time / FLASH_DURATION) * 0.65
	var col := Color(1, 1, 1, a)
	for y in flash_rows:
		var p := board_origin + Vector2(0.0, float(y) * pitch)
		_round_rect(Rect2(p, Vector2(board_span - (pitch - block_px), block_px)), col, 10.0)
	for x in flash_cols:
		var p := board_origin + Vector2(float(x) * pitch, 0.0)
		_round_rect(Rect2(p, Vector2(block_px, board_span - (pitch - block_px))), col, 10.0)

func _draw_ghost(org: Vector2) -> void:
	var cells: Array = current_shapes[dragging_index]
	var anchor := Vector2i(roundi((org.x - board_origin.x) / pitch), roundi((org.y - board_origin.y) / pitch))
	var ok := _can_place(cells, anchor)
	var col := Color(0.35, 0.95, 0.5, 0.45) if ok else Color(0.95, 0.35, 0.4, 0.45)
	for c in cells:
		var x: int = anchor.x + c.x
		var y: int = anchor.y + c.y
		if x >= 0 and x < board_size and y >= 0 and y < board_size:
			var p := board_origin + Vector2(float(x) * pitch, float(y) * pitch)
			_round_rect(Rect2(p, Vector2(block_px, block_px)), col, _cell_radius(block_px))

func _draw_dock() -> void:
	for i in range(current_shapes.size()):
		if i == dragging_index:
			continue
		var r := _slot_rect(i)
		_round_rect(Rect2(r.position + Vector2(0, 5), r.size), Color(0, 0, 0, 0.22), 20.0)
		_round_rect(r, _theme_col("dock"), 20.0)
		var k := _dock_scale(current_shapes[i])
		_draw_shape_at(current_shapes[i], _shape_dock_origin(i), shape_colors[i], 1.0, k)

func _draw_shape_at(cells: Array, org: Vector2, color: Color, alpha: float, scale: float = 1.0) -> void:
	var c2 := Color(color.r, color.g, color.b, alpha)
	var step := pitch * scale
	var cell := block_px * scale
	for c in cells:
		var p := org + Vector2(float(c.x) * step, float(c.y) * step)
		_draw_cell(Rect2(p, Vector2(cell, cell)), c2)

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

func _draw_progress() -> void:
	if mode != "adventure" or target_score <= 0:
		return
	var view_w: float = get_viewport_rect().size.x
	var bar_w := 440.0
	var x := (view_w - bar_w) * 0.5
	var y := 132.0
	var h := 16.0
	var frac: float = clampf(float(score) / float(target_score), 0.0, 1.0)
	_round_rect(Rect2(x - 2.0, y - 2.0, bar_w + 4.0, h + 4.0), Color(0.05, 0.10, 0.24, 0.85), 10.0)
	if frac > 0.0:
		_round_rect(Rect2(x, y, bar_w * frac, h), Color(0.38, 0.86, 1.0), 8.0)
	_round_rect(Rect2(x, y, bar_w, h), Color(0.55, 0.78, 1.0, 0.35), 8.0)
	var font := ThemeDB.fallback_font
	var txt := "Level %d  •  Target %d" % [level, target_score]
	var fs := 17
	var tw: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, Vector2((view_w - tw) * 0.5, y - 8.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.88, 0.94, 1.0, 0.92))

func _draw_banner() -> void:
	if combo_time <= 0.0 or combo_text == "":
		return
	var font := ThemeDB.fallback_font
	var size := 52
	var view_w: float = get_viewport_rect().size.x
	var w: float = font.get_string_size(combo_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var alpha: float = clampf(combo_time / 0.35, 0.0, 1.0)
	var rise: float = (1.0 - clampf(combo_time / BANNER_DURATION, 0.0, 1.0)) * 14.0
	var pos := Vector2((view_w - w) * 0.5, board_origin.y + 258.0 - rise)
	# chunky dark outline keeps the combo readable on any board colour
	for ox in [-4, -2, 0, 2, 4]:
		for oy in [-4, -2, 0, 2, 4]:
			if ox == 0 and oy == 0:
				continue
			draw_string(font, pos + Vector2(ox, oy), combo_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.04, 0.06, 0.18, 0.85 * alpha))
	if combo_text.begins_with("COMBO"):
		# White fill with a warm golden 3D edge, like an arcade combo stamp.
		draw_string(font, pos + Vector2(4, 5), combo_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1.0, 0.70, 0.16, 0.92 * alpha))
		draw_string(font, pos, combo_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1, 1, 1, alpha))
	else:
		draw_string(font, pos + Vector2(4, 5), combo_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.55 * alpha))
		draw_string(font, pos, combo_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(combo_color.r, combo_color.g, combo_color.b, alpha))

func _draw_board_clear() -> void:
	if board_clear_time <= 0.0:
		return
	var view := get_viewport_rect().size
	var alpha: float = clampf(board_clear_time / 0.55, 0.0, 1.0)
	var t: float = 1.0 - clampf(board_clear_time / 2.2, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, view), Color(1.0, 0.86, 0.35, 0.10 * alpha), true)
	var center := board_origin + Vector2(board_span, board_span) * 0.5
	for i in range(4):
		var radius: float = board_span * (0.25 + t * 0.85 + float(i) * 0.11)
		var a: float = alpha * (1.0 - clampf(t, 0.0, 1.0)) * (0.36 - float(i) * 0.07)
		draw_circle(center, radius, Color(1.0, 0.88, 0.40, maxf(a, 0.0)))
	var font := ThemeDB.fallback_font
	var size := 62
	var text := "BOARD CLEAR!"
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var pos := Vector2((view.x - w) * 0.5, board_origin.y + board_span * 0.52)
	for ox in [-5, -3, 0, 3, 5]:
		for oy in [-5, -3, 0, 3, 5]:
			if ox == 0 and oy == 0:
				continue
			draw_string(font, pos + Vector2(ox, oy), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.06, 0.05, 0.02, 0.9 * alpha))
	draw_string(font, pos + Vector2(5, 6), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1.0, 0.60, 0.12, 0.95 * alpha))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1.0, 0.96, 0.62, alpha))
	var sub := "+%d BONUS" % board_clear_bonus
	var sw: float = font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	draw_string(font, Vector2((view.x - sw) * 0.5, pos.y + 46.0), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1, 1, 1, 0.92 * alpha))

func _draw_toast() -> void:
	if toast_time <= 0.0 or toast_text == "":
		return
	var alpha: float = clampf(toast_time / 0.35, 0.0, 1.0)
	var view := get_viewport_rect().size
	var font := ThemeDB.fallback_font
	var size := 26
	var w: float = font.get_string_size(toast_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var pos := Vector2((view.x - w) * 0.5, 820.0)
	_round_rect(Rect2(pos.x - 22.0, pos.y - 27.0, w + 44.0, 40.0), Color(0.05, 0.07, 0.16, 0.70 * alpha), 18.0)
	draw_string(font, pos + Vector2(2, 2), toast_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.03, 0.04, 0.10, 0.75 * alpha))
	draw_string(font, pos, toast_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(toast_color.r, toast_color.g, toast_color.b, alpha))

func _shift_points(pts: PackedVector2Array, off: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p + off)
	return out

func _draw_crown(center: Vector2, s: float, color: Color) -> void:
	var dark := Color(0.36, 0.20, 0.02, color.a * 0.50)
	var outline := Color(0.55, 0.36, 0.05, color.a * 0.90)
	# Crisp five-point crown silhouette with rounded valleys.
	var pts := PackedVector2Array([
		center + Vector2(-30, 13) * s,
		center + Vector2(-31, -11) * s,
		center + Vector2(-15, -2) * s,
		center + Vector2(-15, -23) * s,
		center + Vector2(0, -7) * s,
		center + Vector2(15, -23) * s,
		center + Vector2(15, -2) * s,
		center + Vector2(31, -11) * s,
		center + Vector2(30, 13) * s,
	])
	draw_colored_polygon(_shift_points(pts, Vector2(0, 3) * s), dark)
	draw_colored_polygon(pts, color)
	# Inner gradient sheen on the left half of the crown.
	var sheen := PackedVector2Array([
		center + Vector2(-26, 9) * s,
		center + Vector2(-27, -7) * s,
		center + Vector2(-15, 0) * s,
		center + Vector2(-15, -18) * s,
		center + Vector2(-3, -5) * s,
		center + Vector2(-2, 9) * s,
	])
	draw_colored_polygon(sheen, Color(1, 1, 1, color.a * 0.22))
	# Band.
	_round_rect(Rect2(center + Vector2(-30, 8) * s, Vector2(60, 13) * s), color.darkened(0.16), 4.0 * s)
	_round_rect(Rect2(center + Vector2(-30, 8) * s, Vector2(60, 6) * s), color.lightened(0.18), 3.0 * s)
	# Jewels on the tips.
	var tips := [Vector2(-31, -11), Vector2(-15, -23), Vector2(0, -7), Vector2(15, -23), Vector2(31, -11)]
	for t in tips:
		draw_circle(center + t * s, 3.4 * s, Color(1, 1, 1, color.a * 0.92))
		draw_circle(center + t * s, 1.9 * s, Color(color.r, color.g, color.b, color.a))
	# Sharp outline.
	var outline_pts := pts.duplicate()
	outline_pts.append(pts[0])
	draw_polyline(outline_pts, outline, 2.0 * s, true)

func _draw_gear(center: Vector2, radius: float, color: Color, hole: Color) -> void:
	var body := _gear_points(center, radius, 8)
	var shadow := _gear_points(center + Vector2(0, 2), radius, 8)
	draw_colored_polygon(shadow, Color(0, 0, 0, 0.30))
	draw_colored_polygon(body, color)
	draw_circle(center, radius * 0.31, hole)
	draw_arc(center, radius * 0.47, 0.0, TAU, 40, Color(color.r, color.g, color.b, 0.70), 1.6, true)

func _gear_points(center: Vector2, radius: float, teeth: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var step := TAU / float(teeth)
	var outer := radius
	var inner := radius * 0.74
	for i in range(teeth):
		var a := step * float(i)
		var half := step * 0.21
		var gap := step * 0.05
		pts.append(center + Vector2.from_angle(a - half) * outer)
		pts.append(center + Vector2.from_angle(a + half) * outer)
		pts.append(center + Vector2.from_angle(a + half + gap) * inner)
		pts.append(center + Vector2.from_angle(a + step - half - gap) * inner)
	return pts

func _draw_crown_score() -> void:
	_draw_crown(Vector2(46, 38), 0.92, Color(1.0, 0.82, 0.25, 0.97))
	var font := ThemeDB.fallback_font
	var txt := str(best_score)
	draw_string(font, Vector2(88, 54), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.03, 0.05, 0.16, 0.75))
	draw_string(font, Vector2(86, 52), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(1.0, 0.90, 0.45))
	draw_string(font, Vector2(86, 72), "BEST", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.95, 0.80, 0.55))

func _draw_place_msg() -> void:
	if place_msg_time <= 0.0 or place_msg_text == "":
		return
	var alpha: float = clampf(place_msg_time / 0.35, 0.0, 1.0)
	var t: float = 1.0 - clampf(place_msg_time / 1.4, 0.0, 1.0)
	var center := Vector2(360.0, 560.0)
	var pop: float = 1.0 + 0.06 * sin(t * PI)

	for i in range(7):
		draw_circle(center, (78.0 - float(i) * 8.0) * pop, Color(1.0, 0.86, 0.35, 0.020 * alpha))

	# Original Bloom candy mascot (mint candy + crown, not the reference art)
	_round_rect(Rect2(center + Vector2(-48, -50) * pop, Vector2(96, 90) * pop), Color(0.42, 0.93, 0.72, alpha), 26.0 * pop)
	_round_rect(Rect2(center + Vector2(-34, -38) * pop, Vector2(68, 24) * pop), Color(1, 1, 1, 0.20 * alpha), 12.0 * pop)
	_draw_crown(center + Vector2(0, -62) * pop, 0.58 * pop, Color(1.0, 0.82, 0.25, alpha))

	draw_circle(center + Vector2(-17, -8) * pop, 6.5 * pop, Color(0.06, 0.12, 0.20, alpha))
	draw_circle(center + Vector2(17, -8) * pop, 6.5 * pop, Color(0.06, 0.12, 0.20, alpha))
	draw_circle(center + Vector2(-15, -10) * pop, 2.1 * pop, Color(1, 1, 1, 0.9 * alpha))
	draw_circle(center + Vector2(19, -10) * pop, 2.1 * pop, Color(1, 1, 1, 0.9 * alpha))
	draw_circle(center + Vector2(-30, 8) * pop, 6.0 * pop, Color(1.0, 0.62, 0.72, 0.45 * alpha))
	draw_circle(center + Vector2(30, 8) * pop, 6.0 * pop, Color(1.0, 0.62, 0.72, 0.45 * alpha))
	draw_arc(center + Vector2(0, 6) * pop, 12.0 * pop, 0.2, PI - 0.2, 12, Color(0.06, 0.12, 0.20, alpha), 3.0 * pop)

	var font := ThemeDB.fallback_font
	var fs := 38
	var w: float = font.get_string_size(place_msg_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var tp := Vector2((get_viewport_rect().size.x - w) * 0.5, center.y + 96.0)
	draw_string(font, tp + Vector2(3, 4), place_msg_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.04, 0.06, 0.18, 0.7 * alpha))
	draw_string(font, tp, place_msg_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.88, 0.35, alpha))

func _draw_bomb_hint() -> void:
	if not bomb_mode:
		return
	var pulse: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() / 140.0)
	var outer := Rect2(board_origin - Vector2(22, 22), Vector2(board_span + 44.0, board_span + 44.0))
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
	draw_rect(Rect2(cx - 14 * scale, cy + 20 * scale, 28 * scale, 8 * scale), Color(1, 0.85, 0.2, 1), true)
	draw_rect(Rect2(cx - 18 * scale, cy + 8 * scale, 36 * scale, 14 * scale), Color(1, 0.85, 0.2, 1), true)
	draw_rect(Rect2(cx - 22 * scale, cy, 44 * scale, 8 * scale), Color(1, 0.85, 0.2, 1), true)
	draw_rect(Rect2(cx - 26 * scale, cy + 4 * scale, 6 * scale, 12 * scale), Color(1, 0.85, 0.2, 0.7), true)
	draw_rect(Rect2(cx + 20 * scale, cy + 4 * scale, 6 * scale, 12 * scale), Color(1, 0.85, 0.2, 0.7), true)
	draw_rect(Rect2(cx - 10 * scale, cy + 2 * scale, 20 * scale, 4 * scale), Color(1, 1, 1, 0.4), true)

# ---------- UI / persistence ----------

func update_labels() -> void:
	score_label.text = str(score)
	# Best score lives next to the crown icon; hide the old centred copy.
	best_label.visible = false
	best_label.text = "Best: " + str(best_score)
	if mode == "adventure":
		lines_label.text = "★ " + str(_total_stars())
	else:
		lines_label.text = "Lines " + str(lines_total)
	if mode == "time":
		timer_label.visible = true
		timer_label.text = "Time: " + str(int(ceil(time_left)))
	else:
		timer_label.visible = false

func _total_stars() -> int:
	if typeof(GameState) == TYPE_NIL:
		return 0
	var total := 0
	for k in GameState.adventure_stars.keys():
		total += int(GameState.adventure_stars[k])
	return total

func _on_restart() -> void:
	AudioManager.play("click", -4.0)
	game_over = false
	level_complete = false
	new_best_this_run = false
	end_reason = "GAME OVER"
	game_over_panel.visible = false
	game_over_panel.modulate = Color(1, 1, 1, 1)
	level_panel.visible = false
	level_panel.modulate = Color(1, 1, 1, 1)
	settings_panel.visible = false
	new_best_badge.visible = false
	score = 0
	combo = 0
	combo_grace = 0
	lines_total = 0
	run_lines = 0
	run_blocks = 0
	run_best_combo = 0
	board_clear_time = 0.0
	board_clear_count = 0
	toast_time = 0.0
	toast_text = ""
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
	place_msg_text = ""
	place_msg_time = 0.0
	shake_time = 0.0
	_init_board()
	spawn_shapes()
	_update_power_buttons()
	update_labels()
	queue_redraw()

func _on_next_level() -> void:
	AudioManager.play("click", -4.0)
	if typeof(GameState) != TYPE_NIL:
		GameState.selected_mode = "adventure"
		GameState.selected_level = mini(level + 1, GameState.MAX_LEVEL)
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_home() -> void:
	AudioManager.play("click", -4.0)
	if mode == "adventure":
		get_tree().change_scene_to_file("res://scenes/Adventure.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/Home.tscn")

func _open_settings() -> void:
	if game_over or level_complete or board_clear_time > 0.0:
		return
	AudioManager.play("click", -4.0)
	settings_panel.visible = true
	_refresh_settings_buttons()

func _close_settings() -> void:
	AudioManager.play("click", -4.0)
	settings_panel.visible = false

func _refresh_settings_buttons() -> void:
	settings_sound_button.text = "Sound: ON" if AudioManager.enabled else "Sound: OFF"
	settings_music_button.text = "Music: ON" if (AudioManager.music_enabled and AudioManager.enabled) else "Music: OFF"
	settings_theme_button.text = _theme_label()

func _toggle_sound() -> void:
	var on := AudioManager.toggle_enabled()
	_refresh_settings_buttons()
	if on:
		AudioManager.play("click", -4.0)

func _toggle_music() -> void:
	AudioManager.toggle_music()
	_refresh_settings_buttons()
	if AudioManager.enabled:
		AudioManager.play("click", -4.0)

func _on_settings_replay() -> void:
	settings_panel.visible = false
	_on_restart()

func _on_settings_home() -> void:
	settings_panel.visible = false
	_on_home()

func _maybe_place_msg(cells: Array, anchor: Vector2i) -> void:
	var corners := [
		Vector2i(0, 0),
		Vector2i(board_size - 1, 0),
		Vector2i(0, board_size - 1),
		Vector2i(board_size - 1, board_size - 1),
	]
	for c in cells:
		var p: Vector2i = anchor + c
		if corners.has(p):
			place_msg_text = "CORNER BLOOM!"
			place_msg_time = 1.4
			AudioManager.play("combo", -7.0)
			return

func _percent_text(s: int) -> String:
	if s <= 0:
		return "Start your bloom!"
	var p := 5
	if s >= 8000:
		p = 97
	elif s >= 5000:
		p = 92
	elif s >= 3500:
		p = 85
	elif s >= 2500:
		p = 76
	elif s >= 1500:
		p = 64
	elif s >= 900:
		p = 50
	elif s >= 500:
		p = 34
	elif s >= 250:
		p = 20
	return "Better than " + str(p) + "%!"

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
