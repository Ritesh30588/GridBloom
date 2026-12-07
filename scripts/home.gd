extends Control

# GridBloom — v1.2 Bloom Candy home menu
# Purple radial burst bg, glossy candy buttons, mascot, floating blocks.

const BG_TOP := Color(0.25, 0.10, 0.40)
const BG_BOTTOM := Color(0.10, 0.05, 0.20)

var t := 0.0
var rng := RandomNumberGenerator.new()
var sparkles := []
var blocks := []
var logo_rect: TextureRect = null

@onready var best_label := $BestLabel
@onready var sound_button := $SoundButton
@onready var music_button := $MusicButton
@onready var title_label := $Title
@onready var mascot := $Mascot

func _ready() -> void:
	rng.seed = 20261227

	if ResourceLoader.exists("res://assets/images/logo.png"):
		var tex = load("res://assets/images/logo.png")
		if tex != null:
			mascot.texture = tex
			mascot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			mascot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE

	for i in range(80):
		sparkles.append([
			rng.randf_range(0.0, 720.0),
			rng.randf_range(0.0, 1280.0),
			rng.randf_range(0.5, 2.5),
			rng.randf_range(3.0, 8.0),
			rng.randf_range(0.0, TAU),
			rng.randf_range(0.3, 1.0),
		])

	var block_colors := [
		Color(1.0, 0.50, 0.60),
		Color(0.50, 0.85, 1.0),
		Color(1.0, 0.80, 0.30),
		Color(0.60, 0.95, 0.60),
		Color(0.95, 0.55, 1.0),
	]
	for i in range(8):
		var side := i % 4
		var x := 0.0
		var y := 0.0
		match side:
			0:
				x = -30.0
				y = rng.randf_range(100.0, 1180.0)
			1:
				x = 750.0
				y = rng.randf_range(100.0, 1180.0)
			2:
				x = rng.randf_range(0.0, 720.0)
				y = -30.0
			3:
				x = rng.randf_range(0.0, 720.0)
				y = 1310.0
		blocks.append({
			"pos": Vector2(x, y),
			"color": block_colors[i % block_colors.size()],
			"speed": rng.randf_range(20.0, 60.0),
			"scale": rng.randf_range(0.8, 1.4),
			"rot": rng.randf_range(0.0, TAU),
			"rot_speed": rng.randf_range(-1.0, 1.0),
		})

	var best := 0
	if FileAccess.file_exists("user://savegame.json"):
		var f := FileAccess.open("user://savegame.json", FileAccess.READ)
		if f != null:
			var data = JSON.parse_string(f.get_as_text())
			f.close()
			if data != null:
				best = int(data.get("best_score", 0))
	best_label.text = "Best: " + str(best)

	_style_button($ClassicButton, Color(1.0, 0.55, 0.65))
	_style_button($DailyButton, Color(0.50, 0.85, 1.0))
	_style_button($ZenButton, Color(1.0, 0.80, 0.30))
	_style_button($JourneyButton, Color(0.60, 0.60, 0.70))
	_style_button(sound_button, Color(0.40, 0.30, 0.60))
	_style_button(music_button, Color(0.70, 0.40, 0.80))
	sound_button.add_theme_font_size_override("font_size", 22)
	music_button.add_theme_font_size_override("font_size", 22)
	for b in [sound_button, music_button]:
		b.add_theme_color_override("font_color", Color(1, 1, 1))
		b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
		b.add_theme_color_override("font_pressed_color", Color(1, 1, 1))
	sound_button.text = "Sound: ON" if AudioManager.enabled else "Sound: OFF"
	music_button.text = "Music: ON" if (AudioManager.music_enabled and AudioManager.enabled) else "Music: OFF"

	$ClassicButton.pressed.connect(_start.bind("classic"))
	$DailyButton.pressed.connect(_start.bind("daily"))
	$ZenButton.pressed.connect(_start.bind("zen"))
	sound_button.pressed.connect(_toggle_sound)
	music_button.pressed.connect(_toggle_music)

	queue_redraw()
	set_process(true)

func _style_button(btn: Button, color: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(30)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	sb.shadow_color = Color(0, 0, 0, 0.40)
	sb.shadow_size = 12
	sb.shadow_offset = Vector2(0, 6)
	btn.add_theme_stylebox_override("normal", sb)
	var hover := sb.duplicate()
	hover.bg_color = color.lightened(0.12)
	btn.add_theme_stylebox_override("hover", hover)
	var pressed := sb.duplicate()
	pressed.bg_color = color.darkened(0.18)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_color_override("font_color", Color(1, 1, 1))
	btn.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	btn.add_theme_color_override("font_pressed_color", Color(1, 1, 1))
	btn.add_theme_font_size_override("font_size", 28)

func _draw_candy_block(pos: Vector2, size: Vector2, color: Color, rot: float, scale: float) -> void:
	var s := size * scale
	var r := Rect2(pos - s * 0.5, s)
	var rad: float = min(s.x, s.y) * 0.25
	_round_rect(Rect2(r.position + Vector2(4, 4), r.size), Color(0, 0, 0, 0.35), rad)
	_round_rect(r, color, rad)
	var hi := Rect2(r.position + Vector2(6, 6), Vector2(s.x * 0.6, s.y * 0.25))
	var hi_col := Color(1, 1, 1, 0.35)
	draw_rect(hi, hi_col, true, rad * 0.5)

func _draw() -> void:
	var sz := get_viewport_rect().size

	var center := sz * 0.5
	var max_dist := sqrt(sz.x * sz.x + sz.y * sz.y)
	for i in range(80):
		var ang := float(i) * TAU / 80.0
		var dir := Vector2(cos(ang), sin(ang))
		var len := max_dist
		var r := 0.50 + 0.30 * sin(float(i) * 0.7)
		var g := 0.10 + 0.20 * sin(float(i) * 0.5 + 1.0)
		var b := 0.70 + 0.25 * sin(float(i) * 0.3 + 2.0)
		var col := Color(r, g, b, 0.50) * (1.0 - float(i) / 80.0)
		draw_line(center, center + dir * len, col, 8.0)

	draw_circle(center, 350.0, Color(0.45, 0.20, 0.65, 0.35))

	var pulse: float = sin(t * 2.0)
	for b in blocks:
		b["pos"] -= Vector2(0.0, b["speed"]) * (1.0 + 0.3 * pulse)
		if b["pos"].y > 1340.0:
			b["pos"].y = -40.0
			b["pos"].x = rng.randf_range(0.0, 720.0)
		if b["pos"].y < -40.0:
			b["pos"].y = 1320.0
			b["pos"].x = rng.randf_range(0.0, 720.0)
		b["rot"] += b["rot_speed"] * 0.05
		var s_size: Vector2 = Vector2(46.0, 46.0)
		_draw_candy_block(b["pos"], s_size, b["color"], b["rot"], b["scale"])

	for s in sparkles:
		s[1] += s[3] * 0.6
		s[0] += sin(t * 1.1 + s[4]) * 5.0 * 0.6
		if s[1] > 1290.0:
			s[1] = -12.0
			s[0] = rng.randf_range(0.0, 720.0)
		var a: float = 0.40 + 0.60 * abs(sin(t * 3.0 + s[4]))
		draw_circle(Vector2(s[0], s[1]), s[2], Color(1.0, 0.90, 1.0, s[5] * a))
		if int(t * 10.0) % 3 == 0:
			draw_rect(Rect2(Vector2(s[0], s[1]), Vector2(2, 2)), Color(1.0, 0.70, 1.0, s[5] * a))

	if mascot != null:
		var bob: float = sin(t * 2.0) * 10.0
		mascot.position = Vector2(230.0, 340.0 + bob)
		mascot.rotation = sin(t * 1.5) * 0.03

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
