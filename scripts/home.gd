extends Control

# GridBloom — Home / main menu (colorful, animated)

const BG_TOP := Color(0.10, 0.09, 0.20)
const BG_BOTTOM := Color(0.30, 0.15, 0.42)

var t := 0.0
var blob_boxes := []

@onready var best_label := $BestLabel
@onready var sound_button := $SoundButton

# Floating decorative blocks: x, base_y, size, color, phase, speed
var blobs := [
	[70.0, 180.0, 88.0, Color(1.00, 0.42, 0.42), 0.0, 0.7],
	[600.0, 240.0, 70.0, Color(0.36, 0.80, 1.00), 1.1, 0.9],
	[120.0, 1040.0, 76.0, Color(1.00, 0.80, 0.30), 2.0, 0.6],
	[590.0, 980.0, 92.0, Color(0.45, 0.90, 0.55), 0.6, 0.8],
	[330.0, 1180.0, 60.0, Color(0.75, 0.50, 1.00), 1.6, 0.5],
	[40.0, 620.0, 54.0, Color(0.30, 0.90, 0.85), 2.4, 0.9],
	[660.0, 560.0, 48.0, Color(1.00, 0.55, 0.80), 3.0, 0.7],
]

func _ready() -> void:
	for b in blobs:
		var col: Color = b[3]
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(col.r, col.g, col.b, 0.12)
		sb.set_corner_radius_all(18)
		blob_boxes.append(sb)

	var best := 0
	if FileAccess.file_exists("user://savegame.json"):
		var f := FileAccess.open("user://savegame.json", FileAccess.READ)
		if f != null:
			var data = JSON.parse_string(f.get_as_text())
			f.close()
			if data != null:
				best = int(data.get("best_score", 0))
	best_label.text = "Best Score: " + str(best)

	_style_button($ClassicButton, Color(0.45, 0.90, 0.55))
	_style_button($TimeButton, Color(1.00, 0.72, 0.30))
	_style_button($DailyButton, Color(0.36, 0.80, 1.00))
	_style_button(sound_button, Color(0.46, 0.52, 0.70))
	sound_button.add_theme_font_size_override("font_size", 22)
	sound_button.text = "Sound: ON" if AudioManager.enabled else "Sound: OFF"

	$ClassicButton.pressed.connect(_start.bind("classic"))
	$TimeButton.pressed.connect(_start.bind("time"))
	$DailyButton.pressed.connect(_start.bind("daily"))
	sound_button.pressed.connect(_toggle_sound)

	_add_logo()
	queue_redraw()
	set_process(true)

func _add_logo() -> void:
	if not ResourceLoader.exists("res://assets/images/logo.png"):
		return
	var tex = load("res://assets/images/logo.png")
	if tex == null:
		return
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.position = Vector2(250, 55)
	tr.size = Vector2(220, 220)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tr)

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
	var bands := 48
	for i in range(bands):
		var f := float(i) / float(bands)
		draw_rect(Rect2(0.0, f * sz.y, sz.x, sz.y / float(bands) + 1.0), BG_TOP.lerp(BG_BOTTOM, f), true)

	# Soft glow behind the logo
	for i in range(14):
		var rad := 172.0 - float(i) * 8.0
		draw_circle(Vector2(360, 175), rad, Color(0.55, 0.85, 0.70, 0.012))

	# Floating translucent blocks
	for i in range(blobs.size()):
		var b = blobs[i]
		var x: float = b[0]
		var base_y: float = b[1]
		var s: float = b[2]
		var phase: float = b[4]
		var speed: float = b[5]
		var y: float = base_y + sin(t * speed + phase) * 18.0
		draw_style_box(blob_boxes[i], Rect2(x, y, s, s))

func _start(mode_name: String) -> void:
	AudioManager.play("click", -4.0)
	if typeof(GameState) != TYPE_NIL:
		GameState.selected_mode = mode_name
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _toggle_sound() -> void:
	var on := AudioManager.toggle_enabled()
	sound_button.text = "Sound: ON" if on else "Sound: OFF"
	if on:
		AudioManager.play("click", -4.0)
