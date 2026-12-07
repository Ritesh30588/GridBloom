extends Control

# GridBloom — v1.2 Bloom Candy home menu
# Purple candy background, Bloom mascot, mode cards, original look.

const BG_TOP := Color(0.12, 0.06, 0.20)
const BG_BOTTOM := Color(0.20, 0.10, 0.30)

var t := 0.0
var rng := RandomNumberGenerator.new()
var sparkles := []
var bg_tex: Texture2D = null
var logo_rect: TextureRect = null

@onready var sound_button := $SoundButton
@onready var music_button := $MusicButton
@onready var title_label := $Title

func _ready() -> void:
	rng.seed = 20261226

	if ResourceLoader.exists("res://assets/images/logo.png"):
		bg_tex = null  # draw gradient instead; logo shown as mascot

	for i in range(40):
		sparkles.append([
			rng.randf_range(0.0, 720.0),
			rng.randf_range(0.0, 1280.0),
			rng.randf_range(0.5, 2.0),
			rng.randf_range(2.0, 6.0),
			rng.randf_range(0.0, TAU),
			rng.randf_range(0.2, 0.9),
		])

	var best := 0
	if FileAccess.file_exists("user://savegame.json"):
		var f := FileAccess.open("user://savegame.json", FileAccess.READ)
		if f != null:
			var data = JSON.parse_string(f.get_as_text())
			f.close()
			if data != null:
				best = int(data.get("best_score", 0))

	_style_button($ClassicButton, Color(0.95, 0.45, 0.55))
	_style_button($DailyButton, Color(0.45, 0.80, 0.95))
	_style_button($ZenButton, Color(0.90, 0.70, 0.40))
	_style_button($JourneyButton, Color(0.50, 0.50, 0.60))
	_style_button(sound_button, Color(0.30, 0.20, 0.50))
	_style_button(music_button, Color(0.60, 0.30, 0.70))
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
	$sound_button.pressed.connect(_toggle_sound)
	$music_button.pressed.connect(_toggle_music)

	_add_logo()
	queue_redraw()
	set_process(true)

func _add_logo() -> void:
	if not ResourceLoader.exists("res://assets/images/logo.png"):
		return
	var tex = load("res://assets/images/logo.png")
	if tex == null:
		return
	logo_rect = TextureRect.new()
	logo_rect.texture = tex
	logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_rect.position = Vector2(360, 290)
	logo_rect.size = Vector2(200, 200)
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
	btn.add_theme_color_override("font_color", Color(0.05, 0.05, 0.10))
	btn.add_theme_color_override("font_hover_color", Color(0.05, 0.05, 0.10))
	btn.add_theme_color_override("font_pressed_color", Color(0.05, 0.05, 0.10))
	btn.add_theme_font_size_override("font_size", 30)

func _process(delta: float) -> void:
	t += delta

	for s in sparkles:
		s[1] += s[3] * delta
		s[0] += sin(t * 1.1 + s[4]) * 6.0 * delta
		if s[1] > 1290.0:
			s[1] = -12.0
			s[0] = rng.randf_range(0.0, 720.0)

	if logo_rect != null:
		logo_rect.position = Vector2(360.0, 290.0 + sin(t * 1.5) * 8.0)
		logo_rect.rotation = sin(t * 0.9) * 0.02

	if title_label != null:
		title_label.modulate = Color(1, 1, 1, 0.90 + 0.10 * sin(t * 2.0))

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

func _draw() -> void:
	var sz := get_viewport_rect().size

	var bands := 48
	for i in range(bands):
		var f := float(i) / float(bands)
		draw_rect(Rect2(0.0, f * sz.y, sz.x, sz.y / float(bands) + 1.0), BG_TOP.lerp(BG_BOTTOM, f), true)

	for s in sparkles:
		var a: float = 0.30 + 0.70 * abs(sin(t * 2.5 + s[4]))
		draw_circle(Vector2(s[0], s[1]), s[2], Color(1.0, 0.90, 1.0, s[5] * a))

	# Glow behind logo
	for i in range(12):
		var rad := 200.0 - float(i) * 14.0
		draw_circle(Vector2(360, 390), rad, Color(1.0, 0.80, 0.60, 0.008))

	# Floating candies
	for i in range(5):
		var cx := 100.0 + float(i) * 120.0
		var cy := 520.0 + sin(t * 1.0 + float(i)) * 20.0
		draw_circle(Vector2(cx, cy), 10.0, Color(0.95, 0.45, 0.55))
		draw_circle(Vector2(cx, cy), 4.0, Color(1, 1, 1, 0.6))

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
