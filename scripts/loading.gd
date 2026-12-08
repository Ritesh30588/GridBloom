extends Control

# GridBloom loading splash: blue gradient, rotating candy-block cluster.

const BG_TOP := Color(0.16, 0.34, 0.86)
const BG_BOTTOM := Color(0.06, 0.16, 0.52)
const LOAD_TIME := 2.2

# L-shaped cluster of cubes (relative cell coords) with candy colours.
const CLUSTER := [
	[Vector2i(0, 0), Color(1.0, 0.55, 0.15)],
	[Vector2i(1, 0), Color(0.25, 0.65, 1.0)],
	[Vector2i(2, 0), Color(0.95, 0.25, 0.30)],
	[Vector2i(0, 1), Color(1.0, 0.82, 0.20)],
	[Vector2i(0, 2), Color(0.72, 0.40, 0.95)],
]

var t := 0.0
var cub := 46.0
var done := false

func _ready() -> void:
	queue_redraw()
	set_process(true)

func _process(delta: float) -> void:
	t += delta
	queue_redraw()
	if t >= LOAD_TIME and not done:
		done = true
		get_tree().change_scene_to_file("res://scenes/Home.tscn")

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

func _draw_cube(center: Vector2, size: float, color: Color) -> void:
	var r := Rect2(center - Vector2(size, size) * 0.5, Vector2(size, size))
	_round_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.30), size * 0.22)
	_round_rect(r, color, size * 0.22)
	_round_rect(Rect2(r.position + Vector2(size * 0.12, size * 0.10), Vector2(size * 0.76, size * 0.22)),
		Color(1, 1, 1, 0.38), size * 0.10)

func _draw() -> void:
	var sz := get_viewport_rect().size

	for i in range(48):
		var f := float(i) / float(48)
		draw_rect(Rect2(0.0, f * sz.y, sz.x, sz.y / 48.0 + 1.0), BG_TOP.lerp(BG_BOTTOM, f), true)

	# Soft rays from centre
	var center := Vector2(360, 640)
	for i in range(36):
		var ang := float(i) * TAU / 36.0
		var dir := Vector2(cos(ang), sin(ang))
		draw_line(center, center + dir * 1400.0, Color(0.55, 0.72, 1.0, 0.05), 26.0)

	# Rotating L-shaped block cluster around centre
	var ang := t * 2.2
	var bx := 360.0
	var by := 720.0
	var cols := 3
	var rows := 3
	var span := cub * 1.06
	var origin := Vector2(-(cols - 1) * 0.5, -(rows - 1) * 0.5) * span
	var cos_a := cos(ang)
	var sin_a := sin(ang)
	for cell in CLUSTER:
		var c: Vector2i = cell[0]
		var col: Color = cell[1]
		var local := origin + Vector2(c.x, c.y) * span
		var pos := Vector2(bx + local.x * cos_a - local.y * sin_a, by + local.x * sin_a + local.y * cos_a)
		_draw_cube(pos, cub, col)

	# Loading bar
	var bar_w := 300.0
	var bar := Rect2(210, 1040, bar_w, 16)
	_round_rect(bar, Color(0, 0, 0, 0.30), 8.0)
	var frac: float = clampf(t / LOAD_TIME, 0.0, 1.0)
	_round_rect(Rect2(bar.position, Vector2(bar_w * frac, bar.size.y)), Color(1.0, 0.85, 0.30), 8.0)

	var font := ThemeDB.fallback_font
	var txt := "Loading..."
	var w: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	draw_string(font, Vector2((720.0 - w) * 0.5, 1018.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22,
		Color(0.85, 0.92, 1.0, 0.9))
