extends Control

# GridBloom — v1.2 home menu (blue candy style)
# Colourful logo, floating glossy blocks, Adventure / Classic / Daily modes.

const BG_TOP := Color(0.20, 0.42, 0.92)
const BG_BOTTOM := Color(0.08, 0.20, 0.58)

const LOGO_LETTERS := [
	["G", Color(1.00, 0.62, 0.20)],
	["r", Color(0.30, 0.72, 1.00)],
	["i", Color(1.00, 0.88, 0.22)],
	["d", Color(0.36, 0.86, 0.46)],
	["B", Color(0.98, 0.40, 0.46)],
	["l", Color(0.60, 0.45, 1.00)],
	["o", Color(0.30, 0.80, 0.95)],
	["o", Color(0.98, 0.55, 0.75)],
	["m", Color(1.00, 0.72, 0.30)],
]

var t := 0.0
var rng := RandomNumberGenerator.new()
var blocks := []
var sparkles := []

@onready var adventure_button := $AdventureButton
@onready var classic_button := $ClassicButton
@onready var classic8_button := $Classic8Button
@onready var daily_button := $DailyButton
@onready var settings_button := $SettingsButton
@onready var stats_button := $StatsButton
@onready var settings_panel := $SettingsPanel
@onready var stats_panel := $StatsPanel
@onready var stats_label := $StatsPanel/Card/StatsLabel
@onready var sound_button := $SettingsPanel/Card/SoundButton
@onready var music_button := $SettingsPanel/Card/MusicButton
@onready var theme_button := $SettingsPanel/Card/ThemeButton

func _ready() -> void:
	rng.seed = 20261228

	var colors := [
		Color(1.0, 0.55, 0.25),
		Color(0.30, 0.72, 1.0),
		Color(0.98, 0.40, 0.46),
		Color(1.0, 0.85, 0.25),
		Color(0.45, 0.90, 0.55),
		Color(0.72, 0.48, 1.0),
	]
	for i in range(12):
		blocks.append({
			"pos": Vector2(rng.randf_range(0.0, 720.0), rng.randf_range(0.0, 1280.0)),
			"color": colors[i % colors.size()],
			"size": rng.randf_range(34.0, 70.0),
			"speed": rng.randf_range(14.0, 40.0),
			"rot": rng.randf_range(-0.5, 0.5),
		})
	for i in range(70):
		sparkles.append([
			rng.randf_range(0.0, 720.0),
			rng.randf_range(0.0, 1280.0),
			rng.randf_range(0.6, 2.4),
			rng.randf_range(2.0, 7.0),
			rng.randf_range(0.0, TAU),
			rng.randf_range(0.2, 0.9),
		])

	_style_mode_button(adventure_button, Color(0.98, 0.62, 0.15))
	_style_mode_button(classic_button, Color(0.20, 0.78, 0.52))
	_style_mode_button(classic8_button, Color(0.16, 0.66, 0.62))
	_style_mode_button(daily_button, Color(0.22, 0.56, 0.95))
	_style_small_button(settings_button, Color(0.16, 0.34, 0.74))
	_style_small_button(stats_button, Color(0.16, 0.34, 0.74))
	_style_small_button(sound_button, Color(0.20, 0.44, 0.86))
	_style_small_button(music_button, Color(0.20, 0.44, 0.86))
	_style_small_button(theme_button, Color(0.42, 0.32, 0.72))
	_style_small_button($SettingsPanel/Card/CloseButton, Color(0.20, 0.44, 0.86))
	_style_small_button($StatsPanel/Card/CloseButton, Color(0.20, 0.44, 0.86))

	adventure_button.pressed.connect(_on_adventure)
	classic_button.pressed.connect(_start.bind("classic"))
	classic8_button.pressed.connect(_start.bind("classic8"))
	daily_button.pressed.connect(_start.bind("daily"))
	settings_button.pressed.connect(_open_settings)
	stats_button.pressed.connect(_open_stats)
	$SettingsPanel/Card/CloseButton.pressed.connect(_close_settings)
	$StatsPanel/Card/CloseButton.pressed.connect(_close_stats)
	sound_button.pressed.connect(_toggle_sound)
	music_button.pressed.connect(_toggle_music)
	theme_button.pressed.connect(_cycle_theme)

	settings_panel.visible = false
	stats_panel.visible = false
	_refresh_toggles()
	queue_redraw()
	set_process(true)

func _style_mode_button(btn: Button, color: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(26)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	sb.shadow_color = Color(0, 0, 0, 0.38)
	sb.shadow_size = 10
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
	btn.add_theme_font_size_override("font_size", 36)

func _style_small_button(btn: Button, color: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(20)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sb.shadow_color = Color(0, 0, 0, 0.30)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 4)
	btn.add_theme_stylebox_override("normal", sb)
	var hover := sb.duplicate()
	hover.bg_color = color.lightened(0.12)
	btn.add_theme_stylebox_override("hover", hover)
	var pressed := sb.duplicate()
	pressed.bg_color = color.darkened(0.15)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_color_override("font_color", Color(1, 1, 1))
	btn.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	btn.add_theme_color_override("font_pressed_color", Color(1, 1, 1))
	btn.add_theme_font_size_override("font_size", 22)

func _process(delta: float) -> void:
	t += delta
	for b in blocks:
		b["pos"].y += b["speed"] * delta
		b["pos"].x += sin(t * 0.7 + b["size"]) * 8.0 * delta
		if b["pos"].y > 1330.0:
			b["pos"].y = -60.0
			b["pos"].x = rng.randf_range(0.0, 720.0)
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

func _draw_block(b: Dictionary) -> void:
	var s: float = b["size"]
	var r := Rect2(b["pos"] - Vector2(s, s) * 0.5, Vector2(s, s))
	_round_rect(Rect2(r.position + Vector2(3, 5), r.size), Color(0, 0, 0, 0.28), s * 0.22)
	_round_rect(r, b["color"], s * 0.22)
	_round_rect(Rect2(r.position + Vector2(s * 0.13, s * 0.10), Vector2(s * 0.74, s * 0.22)),
		Color(1, 1, 1, 0.35), s * 0.10)

func _draw_crown(center: Vector2) -> void:
	var gold := Color(1.0, 0.82, 0.20)
	var pts := PackedVector2Array([
		center + Vector2(-42, 14), center + Vector2(-42, -16),
		center + Vector2(-20, 2), center + Vector2(0, -26),
		center + Vector2(20, 2), center + Vector2(42, -16),
		center + Vector2(42, 14),
	])
	draw_colored_polygon(pts, gold)
	draw_rect(Rect2(center + Vector2(-42, 14), Vector2(84, 10)), gold.darkened(0.12), true)
	for p in [center + Vector2(-42, -16), center + Vector2(0, -26), center + Vector2(42, -16)]:
		draw_circle(p, 7.0, gold.lightened(0.15))

func _draw_logo() -> void:
	var font := ThemeDB.fallback_font
	var size := 74
	var total_w := 0.0
	for item in LOGO_LETTERS:
		total_w += font.get_string_size(item[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var x := 360.0 - total_w * 0.5
	var y := 300.0
	var bob := sin(t * 1.6) * 6.0
	for item in LOGO_LETTERS:
		var ch: String = item[0]
		var col: Color = item[1]
		var w: float = font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_string(font, Vector2(x + 3, y + bob + 4), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.35))
		for off in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3)]:
			draw_string(font, Vector2(x + off.x, y + bob + off.y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.06, 0.12, 0.35))
		draw_string(font, Vector2(x, y + bob), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
		x += w
	_draw_crown(Vector2(360, 190))

	var sub := "B L O C K   P U Z Z L E"
	var sw: float = font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	draw_string(font, Vector2((720.0 - sw) * 0.5, 356.0), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.80, 0.90, 1.0, 0.92))

func _draw() -> void:
	var sz := get_viewport_rect().size

	var ti := 0
	if typeof(GameState) != TYPE_NIL:
		ti = GameState.theme_index
	var th := BloomThemes.theme(ti)
	var bg_top: Color = th["bg_top"]
	var bg_bottom: Color = th["bg_bottom"]
	for i in range(48):
		var f := float(i) / 48.0
		draw_rect(Rect2(0.0, f * sz.y, sz.x, sz.y / 48.0 + 1.0), bg_top.lerp(bg_bottom, f), true)

	# Per-theme texture layer behind the menu.
	BloomThemes.draw_pattern(self, sz, ti, 1.0)

	# Soft light rays from the top centre
	var ray: Color = th["trim"]
	for i in range(30):
		var ang := PI * 0.15 + float(i) * PI * 0.7 / 30.0
		var dir := Vector2(cos(ang), sin(ang))
		draw_line(Vector2(360, 300), Vector2(360, 300) + dir * 1200.0, Color(ray.r, ray.g, ray.b, 0.05), 26.0)

	for b in blocks:
		_draw_block(b)

	for s in sparkles:
		s[1] += s[3] * 0.5
		s[0] += sin(t * 1.1 + s[4]) * 4.0 * 0.5
		if s[1] > 1290.0:
			s[1] = -12.0
			s[0] = rng.randf_range(0.0, 720.0)
		var a: float = 0.40 + 0.60 * abs(sin(t * 2.6 + s[4]))
		draw_circle(Vector2(s[0], s[1]), s[2], Color(1.0, 0.98, 1.0, s[5] * a))

	_draw_logo()

func _start(mode_name: String) -> void:
	AudioManager.play("click", -4.0)
	AudioManager.start_music()
	if typeof(GameState) != TYPE_NIL:
		GameState.selected_mode = mode_name
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_adventure() -> void:
	AudioManager.play("click", -4.0)
	AudioManager.start_music()
	if typeof(GameState) != TYPE_NIL:
		GameState.selected_mode = "adventure"
	get_tree().change_scene_to_file("res://scenes/Adventure.tscn")

func _open_settings() -> void:
	AudioManager.play("click", -4.0)
	stats_panel.visible = false
	settings_panel.visible = true
	_refresh_toggles()

func _close_settings() -> void:
	AudioManager.play("click", -4.0)
	settings_panel.visible = false

func _open_stats() -> void:
	AudioManager.play("click", -4.0)
	settings_panel.visible = false
	stats_panel.visible = true
	_refresh_stats()

func _close_stats() -> void:
	AudioManager.play("click", -4.0)
	stats_panel.visible = false

func _refresh_toggles() -> void:
	sound_button.text = "Sound: ON" if AudioManager.enabled else "Sound: OFF"
	music_button.text = "Music: ON" if (AudioManager.music_enabled and AudioManager.enabled) else "Music: OFF"
	theme_button.text = _theme_label()

func _theme_label() -> String:
	if typeof(GameState) == TYPE_NIL:
		return "Theme: Candy Sky"
	if GameState.auto_theme:
		return "Theme: Auto"
	return "Theme: " + BloomThemes.theme_name(GameState.theme_index)

func _cycle_theme() -> void:
	if typeof(GameState) == TYPE_NIL:
		return
	if GameState.auto_theme:
		GameState.auto_theme = false
		GameState.theme_index = posmod(GameState.theme_index + 1, BloomThemes.count())
	else:
		GameState.theme_index = posmod(GameState.theme_index + 1, BloomThemes.count())
		if GameState.theme_index == 0:
			GameState.auto_theme = true
	GameState.save_profile()
	AudioManager.play("theme", -4.0)
	_refresh_toggles()
	queue_redraw()

func _refresh_stats() -> void:
	if typeof(GameState) == TYPE_NIL:
		return
	var s: Dictionary = GameState.stats
	var names := []
	for id in GameState.ACHIEVEMENT_ORDER:
		if GameState.is_unlocked(id):
			names.append("• " + String(GameState.ACHIEVEMENTS[id]))
	var ach_line := "none yet"
	if not names.is_empty():
		ach_line = "\n".join(names)
	stats_label.text = "Best score: %d\nGames: %d    Average: %d\nLines: %d    Blocks: %d\nLargest combo: x%d\nBoard clears: %d\nDaily streak: %d\n\nAchievements %d/%d\n%s" % [
		int(s["best_score"]), int(s["games"]), GameState.average_score(),
		int(s["lines"]), int(s["blocks"]),
		mini(int(s["largest_combo"]) + 1, 8),
		int(s["board_clears"]), int(s["longest_streak"]),
		GameState.achievement_count(), GameState.ACHIEVEMENTS.size(),
		ach_line,
	]

func _toggle_sound() -> void:
	var on := AudioManager.toggle_enabled()
	_refresh_toggles()
	if on:
		AudioManager.play("click", -4.0)

func _toggle_music() -> void:
	AudioManager.toggle_music()
	_refresh_toggles()
