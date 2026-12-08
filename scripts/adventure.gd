extends Control

# GridBloom Adventure level map: 96 levels, stars, locked/unlocked tiles.

const COLS := 8
const ROWS := 12
const TILE_W := 66.0
const TILE_H := 58.0
const GAP_X := 10.0
const GAP_Y := 6.0
const GRID_TOP := 190.0

const LOCKED_COLOR := Color(0.16, 0.22, 0.46)
const OPEN_COLOR := Color(0.22, 0.52, 1.0)
const DONE_COLOR := Color(0.20, 0.70, 0.40)
const TILE_BORDER := Color(0.55, 0.70, 1.0, 0.35)

var level_rects := {}  # level -> Rect2

func _ready() -> void:
	_style_button($BackButton)
	$BackButton.pressed.connect(_on_back)
	_build_rects()
	queue_redraw()

func _build_rects() -> void:
	level_rects.clear()
	var total_w := COLS * TILE_W + (COLS - 1) * GAP_X
	var x0 := (720.0 - total_w) * 0.5
	for lv in range(1, GameState.MAX_LEVEL + 1):
		var idx := lv - 1
		var col := idx % COLS
		var row := idx / COLS
		var pos := Vector2(x0 + col * (TILE_W + GAP_X), GRID_TOP + row * (TILE_H + GAP_Y))
		level_rects[lv] = Rect2(pos, Vector2(TILE_W, TILE_H))

func _style_button(btn: Button) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.20, 0.42, 0.85, 0.9)
	sb.set_corner_radius_all(18)
	btn.add_theme_stylebox_override("normal", sb)
	var hover := sb.duplicate()
	hover.bg_color = Color(0.28, 0.52, 0.95, 0.9)
	btn.add_theme_stylebox_override("hover", hover)
	var pressed := sb.duplicate()
	pressed.bg_color = Color(0.16, 0.34, 0.72, 0.9)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_color_override("font_color", Color(1, 1, 1))
	btn.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	btn.add_theme_color_override("font_pressed_color", Color(1, 1, 1))

func _process(_delta: float) -> void:
	queue_redraw()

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

func _draw() -> void:
	var sz := get_viewport_rect().size
	var top := Color(0.18, 0.30, 0.66)
	var bottom := Color(0.10, 0.18, 0.44)
	for i in range(48):
		var f := float(i) / 48.0
		draw_rect(Rect2(0.0, f * sz.y, sz.x, sz.y / 48.0 + 1.0), top.lerp(bottom, f), true)

	# Trophy badge at the top-right of the map
	_draw_trophy(Vector2(632, 128))

	var font := ThemeDB.fallback_font
	for lv in level_rects.keys():
		var r: Rect2 = level_rects[lv]
		var unlocked: bool = lv <= GameState.adventure_unlocked
		var stars: int = int(GameState.adventure_stars.get(str(lv), 0))
		var col := LOCKED_COLOR
		if stars > 0:
			col = DONE_COLOR
		elif unlocked:
			col = OPEN_COLOR
		_round_rect(Rect2(r.position + Vector2(0, 3), r.size), Color(0, 0, 0, 0.30), 12.0)
		_round_rect(r, col, 12.0)
		if unlocked:
			draw_rect(r, TILE_BORDER, false, 2.0)
		var label := str(lv)
		var fs := 24
		var w: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var txt_col := Color(1, 1, 1) if unlocked else Color(0.55, 0.62, 0.80)
		draw_string(font, Vector2(r.position.x + (r.size.x - w) * 0.5, r.position.y + 30.0),
			label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, txt_col)
		if stars > 0:
			_draw_stars(Vector2(r.position.x + r.size.x * 0.5, r.position.y + 46.0), stars)
		elif not unlocked:
			_draw_lock(Vector2(r.position.x + r.size.x * 0.5, r.position.y + 42.0))

func _draw_stars(center: Vector2, count: int) -> void:
	for i in range(3):
		var x := center.x + (float(i) - 1.0) * 14.0
		var c := Color(1.0, 0.85, 0.32) if i < count else Color(0.35, 0.42, 0.60)
		_draw_star(Vector2(x, center.y), 5.0, c)

func _draw_star(center: Vector2, radius: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(10):
		var ang := -PI / 2.0 + float(i) * PI / 5.0
		var rr := radius if i % 2 == 0 else radius * 0.44
		pts.append(center + Vector2(cos(ang), sin(ang)) * rr)
	draw_colored_polygon(pts, color)

func _draw_lock(center: Vector2) -> void:
	draw_rect(Rect2(center - Vector2(7, 2), Vector2(14, 12)), Color(0.70, 0.78, 0.95), true, 3)
	draw_arc(center + Vector2(0, -3), 6.0, PI, TAU, 10, Color(0.70, 0.78, 0.95), 2.0)

func _draw_trophy(center: Vector2) -> void:
	var gold := Color(1.0, 0.82, 0.25)
	draw_rect(Rect2(center + Vector2(-16, 28), Vector2(32, 7)), gold, true, 3)
	draw_rect(Rect2(center + Vector2(-22, 14), Vector2(44, 15)), gold, true, 4)
	draw_rect(Rect2(center + Vector2(-26, 4), Vector2(52, 8)), gold, true, 4)
	draw_rect(Rect2(center + Vector2(-32, 8), Vector2(7, 14)), Color(1.0, 0.82, 0.25, 0.7), true, 3)
	draw_rect(Rect2(center + Vector2(25, 8), Vector2(7, 14)), Color(1.0, 0.82, 0.25, 0.7), true, 3)

func _input(event: InputEvent) -> void:
	var pressed := false
	var pos := Vector2.ZERO
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		pressed = true
		pos = event.position
	elif event is InputEventScreenTouch and event.pressed:
		pressed = true
		pos = event.position
	if not pressed:
		return
	for lv in level_rects.keys():
		if (level_rects[lv] as Rect2).has_point(pos):
			if lv <= GameState.adventure_unlocked:
				_start_level(lv)
			return

func _start_level(lv: int) -> void:
	AudioManager.play("click", -4.0)
	GameState.selected_mode = "adventure"
	GameState.selected_level = lv
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_back() -> void:
	AudioManager.play("click", -4.0)
	get_tree().change_scene_to_file("res://scenes/Home.tscn")
