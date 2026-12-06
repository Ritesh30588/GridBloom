extends Control

# GridBloom — v1.1 Christmas Edition home menu
# Animated snow, decorated tree, gifts, golden ornaments and original music.

const BG_TOP := Color(0.04, 0.08, 0.18)
const BG_BOTTOM := Color(0.10, 0.18, 0.30)

var t := 0.0
var rng := RandomNumberGenerator.new()
var snow := []
var bg_tex: Texture2D = null
var logo_rect: TextureRect = null

@onready var best_label := $BestLabel
@onready var sound_button := $SoundButton
@onready var music_button := $MusicButton
@onready var title_label := $Title

func _ready() -> void:
	rng.seed = 20261225

	if ResourceLoader.exists("res://assets/images/xmas_bg.png"):
		bg_tex = load("res://assets/images/xmas_bg.png")

	for i in range(78):
		snow.append([
			rng.randf_range(0.0, 720.0),
			rng.randf_range(0.0, 1280.0),
			rng.randf_range(1.2, 4.6),
			rng.randf_range(16.0, 58.0),
			rng.randf_range(0.0, TAU),
			rng.randf_range(0.18, 0.70),
		])

	var best := 0
	if FileAccess.file_exists("user://savegame.json"):
		var f := FileAccess.open("user://savegame.json", FileAccess.READ)
		if f != null:
			var data = JSON.parse_string(f.get_as_text())
			f.close()
			if data != null:
				best = int(data.get("best_score", 0))
	best_label.text = "Best Score: " + str(best)

	_style_button($ClassicButton, Color(0.32, 0.82, 0.46))
	_style_button($TimeButton, Color(0.90, 0.25, 0.27))
	_style_button($DailyButton, Color(1.00, 0.76, 0.26))
	_style_button(sound_button, Color(0.24, 0.34, 0.54))
	_style_button(music_button, Color(0.90, 0.25, 0.27))
	sound_button.add_theme_font_size_override("font_size", 22)
	music_button.add_theme_font_size_override("font_size", 22)
	for b in [sound_button, music_button]:
		b.add_theme_color_override("font_color", Color(1, 1, 1))
		b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
		b.add_theme_color_override("font_pressed_color", Color(1, 1, 1))
	sound_button.text = "Sound: ON" if AudioManager.enabled else "Sound: OFF"
	music_button.text = "Music: ON" if (AudioManager.music_enabled and AudioManager.enabled) else "Music: OFF"

	$ClassicButton.pressed.connect(_start.bind("classic"))
	$TimeButton.pressed.connect(_start.bind("time"))
	$DailyButton.pressed.connect(_start.bind("daily"))
	sound_button.pressed.connect(_toggle_sound)
	music_button.pressed.connect(_toggle_music)

	_add_logo()
	queue_redraw()
	set_process(true)

func _add_logo() -> void:
	if not ResourceLoader.exists("res://assets/images/logo_xmas.png"):
		return
	var tex = load("res://assets/images/logo_xmas.png")
	if tex == null:
		return
	logo_rect = TextureRect.new()
	logo_rect.texture = tex
	logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_rect.position = Vector2(246, 46)
	logo_rect.size = Vector2(228, 228)
	logo_rect.pivot_offset = logo_rect.size * 0.5
	logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_rect.z_index = 2
	add_child(logo_rect)

func _style_button(btn: Button, color: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(24)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 4)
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

func _process(delta: float) -> void:
	t += delta
	for s in snow:
		s[1] += s[3] * delta
		s[0] += sin(t * 1.3 + s[4]) * 9.0 * delta
		if s[1] > 1290.0:
			s[1] = -12.0
			s[0] = rng.randf_range(0.0, 720.0)
		if s[0] < -12.0:
			s[0] = 732.0
		elif s[0] > 732.0:
			s[0] = -12.0

	if logo_rect != null:
		logo_rect.position = Vector2(246.0, 46.0 + sin(t * 1.7) * 7.0)
		logo_rect.rotation = sin(t * 1.1) * 0.03

	if title_label != null:
		title_label.modulate = Color(1, 1, 1, 0.90 + 0.10 * sin(t * 2.1))

	var merry := get_node_or_null("MerryLabel")
	if merry != null:
		merry.modulate = Color(1, 1, 1, 0.72 + 0.28 * sin(t * 2.6))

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

func _draw_star(center: Vector2, radius: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(10):
		var ang := -PI / 2.0 + float(i) * PI / 5.0
		var r := radius if i % 2 == 0 else radius * 0.44
		pts.append(center + Vector2(cos(ang), sin(ang)) * r)
	draw_colored_polygon(pts, color)

func _draw_ornament(base_x: float, top: float, ball_y: float, radius: float, color: Color, phase: float) -> void:
	var sway := sin(t * 1.15 + phase) * 7.0
	var pos := Vector2(base_x + sway, ball_y)
	draw_line(Vector2(base_x, top), pos - Vector2(0.0, radius + 6.0), Color(0.82, 0.88, 0.98, 0.55), 2.0)
	draw_rect(Rect2(pos.x - 4.5, pos.y - radius - 8.0, 9.0, 9.0), Color(0.86, 0.72, 0.34))
	draw_circle(pos, radius, color)
	draw_circle(pos + Vector2(-radius * 0.30, -radius * 0.30), radius * 0.34, Color(1, 1, 1, 0.34))
	draw_arc(pos, radius * 0.72, PI * 0.15, PI * 0.72, 14, Color(1, 1, 1, 0.20), 2.0)

func _draw_tree(base: Vector2) -> void:
	# trunk
	draw_rect(Rect2(base.x - 11.0, base.y - 26.0, 22.0, 32.0), Color(0.36, 0.21, 0.11))
	# three snowy pine tiers
	var tiers := [
		[Vector2(base.x, base.y - 192.0), base.y - 118.0, 52.0, Color(0.07, 0.34, 0.20)],
		[Vector2(base.x, base.y - 158.0), base.y - 72.0, 68.0, Color(0.08, 0.42, 0.24)],
		[Vector2(base.x, base.y - 120.0), base.y - 20.0, 84.0, Color(0.10, 0.50, 0.28)],
	]
	for tier in tiers:
		var apex: Vector2 = tier[0]
		var bottom: float = tier[1]
		var half: float = tier[2]
		var col: Color = tier[3]
		var pts := PackedVector2Array([
			apex,
			Vector2(base.x - half, bottom),
			Vector2(base.x + half, bottom),
		])
		draw_colored_polygon(pts, col)
		draw_line(Vector2(base.x - half, bottom), Vector2(base.x - half * 0.45, bottom - 5.0),
			Color(0.86, 0.94, 1.0, 0.55), 3.0)
		draw_line(Vector2(base.x + half * 0.45, bottom - 5.0), Vector2(base.x + half, bottom),
			Color(0.86, 0.94, 1.0, 0.55), 3.0)

	# glowing star on top
	var pulse: float = 0.55 + 0.45 * abs(sin(t * 2.2))
	draw_circle(Vector2(base.x, base.y - 200.0), 26.0, Color(1.0, 0.86, 0.35, 0.10 * pulse))
	_draw_star(Vector2(base.x, base.y - 200.0), 18.0, Color(1.0, 0.84, 0.30, 0.95))

	# baubles
	var baubles := [
		[base.x - 24.0, base.y - 145.0, 7.0, Color(0.98, 0.32, 0.34)],
		[base.x + 22.0, base.y - 132.0, 7.0, Color(1.00, 0.78, 0.28)],
		[base.x - 40.0, base.y - 88.0, 8.0, Color(0.40, 0.76, 1.00)],
		[base.x + 40.0, base.y - 78.0, 8.0, Color(0.96, 0.30, 0.32)],
		[base.x - 8.0, base.y - 60.0, 8.0, Color(1.00, 0.80, 0.30)],
		[base.x + 58.0, base.y - 34.0, 7.0, Color(0.54, 0.92, 0.62)],
	]
	for bb in baubles:
		var tw: float = 0.55 + 0.45 * abs(sin(t * 2.6 + float(bb[0])))
		draw_circle(Vector2(bb[0], bb[1]), bb[2], bb[3])
		draw_circle(Vector2(bb[0] - 2.0, bb[1] - 2.0), bb[2] * 0.36, Color(1, 1, 1, 0.65 * tw))

func _draw_gift(x: float, y: float, w: float, h: float, box: Color, ribbon: Color) -> void:
	draw_rect(Rect2(x + 3.0, y + h - 2.0, w, 7.0), Color(0, 0, 0, 0.25), true)
	draw_rect(Rect2(x, y, w, h), box, true)
	draw_rect(Rect2(x, y, w, 5.0), box.lightened(0.22), true)
	draw_rect(Rect2(x + w * 0.5 - 4.0, y, 8.0, h), ribbon, true)
	draw_rect(Rect2(x, y + h * 0.45, w, 7.0), ribbon, true)
	# bow
	draw_circle(Vector2(x + w * 0.5 - 7.0, y - 3.0), 8.0, ribbon)
	draw_circle(Vector2(x + w * 0.5 + 7.0, y - 3.0), 8.0, ribbon)
	draw_circle(Vector2(x + w * 0.5, y - 2.0), 4.0, ribbon.lightened(0.25))

func _draw() -> void:
	var sz := get_viewport_rect().size

	if bg_tex != null:
		draw_texture_rect(bg_tex, Rect2(Vector2.ZERO, sz), false)
	else:
		var bands := 48
		for i in range(bands):
			var f := float(i) / float(bands)
			draw_rect(Rect2(0.0, f * sz.y, sz.x, sz.y / float(bands) + 1.0), BG_TOP.lerp(BG_BOTTOM, f), true)

	# Falling snow
	for s in snow:
		draw_circle(Vector2(s[0], s[1]), s[2], Color(0.90, 0.95, 1.0, s[5]))

	# Warm glow behind the logo
	for i in range(16):
		var rad := 190.0 - float(i) * 9.0
		draw_circle(Vector2(360, 170), rad, Color(1.0, 0.84, 0.40, 0.010))

	# Golden ball ornaments hanging from the top corners
	_draw_ornament(44.0, -6.0, 102.0, 27.0, Color(0.88, 0.20, 0.24), 0.0)
	_draw_ornament(676.0, -6.0, 132.0, 24.0, Color(0.97, 0.72, 0.22), 2.2)
	_draw_ornament(88.0, -6.0, 58.0, 15.0, Color(0.36, 0.74, 1.0), 4.0)

	# Small twinkle stars
	var twinkles := [
		[152.0, 362.0, 0.0],
		[572.0, 372.0, 1.7],
		[92.0, 470.0, 3.1],
		[636.0, 470.0, 4.6],
		[118.0, 676.0, 2.4],
		[612.0, 700.0, 0.9],
	]
	for tw in twinkles:
		var a: float = 0.20 + 0.75 * abs(sin(t * 2.0 + float(tw[2])))
		var c := Vector2(tw[0], tw[1])
		draw_line(c - Vector2(7, 0), c + Vector2(7, 0), Color(1.0, 0.88, 0.45, a), 2.0)
		draw_line(c - Vector2(0, 7), c + Vector2(0, 7), Color(1.0, 0.88, 0.45, a), 2.0)

	# Christmas tree + gifts
	_draw_tree(Vector2(82.0, 1148.0))
	_draw_gift(588.0, 1104.0, 44.0, 38.0, Color(0.86, 0.20, 0.24), Color(1.0, 0.82, 0.32))
	_draw_gift(636.0, 1112.0, 47.0, 42.0, Color(0.14, 0.56, 0.34), Color(0.96, 0.28, 0.30))
	_draw_gift(686.0, 1128.0, 30.0, 28.0, Color(0.28, 0.56, 0.92), Color(0.95, 0.97, 1.0))

func _start(mode_name: String) -> void:
	AudioManager.play("click", -4.0)
	AudioManager.start_music()
	if typeof(GameState) != TYPE_NIL:
		GameState.selected_mode = mode_name
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _toggle_sound() -> void:
	var on := AudioManager.toggle_enabled()
	sound_button.text = "Sound: ON" if on else "Sound: OFF"
	music_button.text = "Music: ON" if (AudioManager.music_enabled and on) else "Music: OFF"
	if on:
		AudioManager.play("click", -4.0)

func _toggle_music() -> void:
	var on := AudioManager.toggle_music()
	music_button.text = "Music: ON" if (on and AudioManager.enabled) else "Music: OFF"
	if on:
		AudioManager.play("jingle", -7.0)
