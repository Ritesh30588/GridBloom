extends Control

# Original golden trophy drawing used on the game-over card.
# No external art: everything is drawn with the Canvas primitives.

var _t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(delta: float) -> void:
	_t += delta
	if visible:
		queue_redraw()

func _draw() -> void:
	var c := size * 0.5
	var s: float = min(size.x, size.y) / 140.0
	if s <= 0.0:
		return

	# Soft golden glow
	var pulse: float = 0.75 + 0.25 * sin(_t * 2.4)
	for i in range(9):
		var rad: float = (58.0 - float(i) * 5.5) * s
		draw_circle(c, rad, Color(1.0, 0.84, 0.30, 0.020 * pulse))

	var gold := Color(1.0, 0.82, 0.28)
	var gold_dark := Color(0.84, 0.58, 0.12)
	var shine := Color(1.0, 0.96, 0.72, 0.85)

	# Handles
	draw_arc(c + Vector2(-30, -14) * s, 19.0 * s, PI * 0.55, PI * 1.55, 18, gold_dark, 6.0 * s)
	draw_arc(c + Vector2(30, -14) * s, 19.0 * s, -PI * 0.55, PI * 0.45, 18, gold_dark, 6.0 * s)

	# Cup
	var cup := PackedVector2Array([
		c + Vector2(-30, -30) * s,
		c + Vector2(30, -30) * s,
		c + Vector2(20, 6) * s,
		c + Vector2(0, 20) * s,
		c + Vector2(-20, 6) * s,
	])
	draw_colored_polygon(cup, gold)
	draw_polyline(PackedVector2Array([cup[0], cup[1], cup[2], cup[3], cup[4], cup[0]]),
		gold_dark, 2.0 * s, true)

	# Rim
	_round_rect(Rect2(c + Vector2(-34, -38) * s, Vector2(68, 12) * s), gold, 5.0 * s)
	_round_rect(Rect2(c + Vector2(-26, -36) * s, Vector2(24, 4) * s), shine, 2.0 * s)

	# Stem and base
	_round_rect(Rect2(c + Vector2(-7, 16) * s, Vector2(14, 18) * s), gold_dark, 4.0 * s)
	_round_rect(Rect2(c + Vector2(-24, 32) * s, Vector2(48, 10) * s), gold, 4.0 * s)
	_round_rect(Rect2(c + Vector2(-30, 42) * s, Vector2(60, 11) * s), gold_dark, 4.0 * s)

	# Gem
	var gem := PackedVector2Array([
		c + Vector2(0, -16) * s,
		c + Vector2(9, -8) * s,
		c + Vector2(0, 2) * s,
		c + Vector2(-9, -8) * s,
	])
	draw_colored_polygon(gem, Color(1.0, 0.30, 0.42))
	draw_polyline(PackedVector2Array([gem[0], gem[1], gem[2], gem[3], gem[0]]),
		Color(0.96, 0.78, 0.30), 1.6 * s, true)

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
