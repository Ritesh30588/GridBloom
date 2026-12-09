class_name BloomThemes
extends RefCounted

# Six original GridBloom colour themes.
# Each theme only changes colours; geometry and rules stay identical.
# Themes rotate automatically after a board clear (or can be picked in Settings).

const THEMES := [
	{
		"name": "Candy Sky",
		"bg_top": Color(0.16, 0.34, 0.78),
		"bg_bottom": Color(0.07, 0.14, 0.38),
		"panel": Color(0.13, 0.24, 0.50),
		"empty": Color(0.17, 0.30, 0.58),
		"dock": Color(0.12, 0.22, 0.46),
		"trim": Color(0.55, 0.78, 1.0, 0.40),
		"accent": Color(1.0, 0.82, 0.25),
		"sparkle": Color(1.0, 0.90, 1.0),
		"glow": Color(0.45, 0.75, 1.0),
	},
	{
		"name": "Mint Meadow",
		"bg_top": Color(0.13, 0.47, 0.42),
		"bg_bottom": Color(0.03, 0.19, 0.20),
		"panel": Color(0.08, 0.31, 0.28),
		"empty": Color(0.12, 0.39, 0.35),
		"dock": Color(0.07, 0.27, 0.25),
		"trim": Color(0.55, 1.0, 0.82, 0.40),
		"accent": Color(1.0, 0.88, 0.35),
		"sparkle": Color(0.85, 1.0, 0.92),
		"glow": Color(0.35, 0.95, 0.72),
	},
	{
		"name": "Sunset Sherbet",
		"bg_top": Color(0.62, 0.24, 0.48),
		"bg_bottom": Color(0.24, 0.09, 0.24),
		"panel": Color(0.42, 0.15, 0.34),
		"empty": Color(0.50, 0.20, 0.39),
		"dock": Color(0.36, 0.12, 0.29),
		"trim": Color(1.0, 0.72, 0.55, 0.40),
		"accent": Color(1.0, 0.84, 0.38),
		"sparkle": Color(1.0, 0.86, 0.72),
		"glow": Color(1.0, 0.55, 0.55),
	},
	{
		"name": "Lavender Haze",
		"bg_top": Color(0.34, 0.24, 0.68),
		"bg_bottom": Color(0.12, 0.08, 0.30),
		"panel": Color(0.24, 0.17, 0.52),
		"empty": Color(0.30, 0.22, 0.58),
		"dock": Color(0.20, 0.14, 0.45),
		"trim": Color(0.82, 0.70, 1.0, 0.40),
		"accent": Color(1.0, 0.82, 0.35),
		"sparkle": Color(0.92, 0.86, 1.0),
		"glow": Color(0.70, 0.55, 1.0),
	},
	{
		"name": "Ocean Gem",
		"bg_top": Color(0.06, 0.42, 0.52),
		"bg_bottom": Color(0.02, 0.14, 0.22),
		"panel": Color(0.05, 0.28, 0.37),
		"empty": Color(0.08, 0.36, 0.45),
		"dock": Color(0.04, 0.24, 0.33),
		"trim": Color(0.50, 0.92, 1.0, 0.42),
		"accent": Color(1.0, 0.78, 0.30),
		"sparkle": Color(0.80, 0.98, 1.0),
		"glow": Color(0.30, 0.88, 1.0),
	},
	{
		"name": "Golden Cocoa",
		"bg_top": Color(0.38, 0.25, 0.14),
		"bg_bottom": Color(0.15, 0.09, 0.06),
		"panel": Color(0.30, 0.19, 0.11),
		"empty": Color(0.36, 0.24, 0.14),
		"dock": Color(0.26, 0.16, 0.09),
		"trim": Color(1.0, 0.80, 0.45, 0.42),
		"accent": Color(1.0, 0.86, 0.40),
		"sparkle": Color(1.0, 0.90, 0.66),
		"glow": Color(1.0, 0.72, 0.35),
	},
]

static func count() -> int:
	return THEMES.size()

# Themed background texture drawn behind the UI. Called by Home and the game
# board so every theme has its own pattern, not just its own colour gradient.
static func draw_pattern(canvas: CanvasItem, size: Vector2, index: int, strength: float = 1.0) -> void:
	if strength <= 0.001:
		return
	var th := theme(index)
	var sparkle: Color = th["sparkle"]
	var accent: Color = th["accent"]
	var a := clampf(strength, 0.0, 1.0)
	var col := Color(sparkle.r, sparkle.g, sparkle.b, 0.06 * a)
	match posmod(index, THEMES.size()):
		0:
			# Candy Sky: soft wide diagonal bands (Block Blast-style sky).
			col = Color(sparkle.r, sparkle.g, sparkle.b, 0.035 * a)
			var x := -size.y
			while x < size.x:
				canvas.draw_line(Vector2(x, 0), Vector2(x + size.y, size.y), col, 26.0)
				x += 104.0
		1:
			# Mint Meadow: dotted polka grid.
			col = Color(sparkle.r, sparkle.g, sparkle.b, 0.09 * a)
			var row := 0
			var yy := 24.0
			while yy < size.y:
				var xx := 24.0 if row % 2 == 0 else 60.0
				while xx < size.x:
					canvas.draw_circle(Vector2(xx, yy), 3.0, col)
					xx += 72.0
				yy += 64.0
				row += 1
		2:
			# Sunset Sherbet: warm rays fanning from the top.
			col = Color(accent.r, accent.g, accent.b, 0.05 * a)
			var origin := Vector2(size.x * 0.5, -60.0)
			for i in range(9):
				var a0 := PI * (0.14 + 0.09 * float(i))
				var a1 := a0 + 0.05
				canvas.draw_colored_polygon(PackedVector2Array([
					origin,
					origin + Vector2.from_angle(a0) * 1800.0,
					origin + Vector2.from_angle(a1) * 1800.0,
				]), col)
		3:
			# Lavender Haze: scattered four-point stars.
			col = Color(sparkle.r, sparkle.g, sparkle.b, 0.10 * a)
			var sy := 40.0
			while sy < size.y:
				var sx := 40.0
				while sx < size.x:
					var jx := float((int(sx) * 13 + int(sy) * 7) % 36) - 18.0
					var jy := float((int(sx) * 7 + int(sy) * 11) % 26) - 13.0
					var p := Vector2(sx + jx, sy + jy)
					var r := 5.0
					canvas.draw_line(p - Vector2(r, 0), p + Vector2(r, 0), col, 1.5)
					canvas.draw_line(p - Vector2(0, r), p + Vector2(0, r), col, 1.5)
					sx += 120.0
				sy += 120.0
		4:
			# Ocean Gem: layered wave lines.
			col = Color(sparkle.r, sparkle.g, sparkle.b, 0.08 * a)
			for w in range(4):
				var base_y := size.y * (0.22 + 0.19 * float(w))
				var pts := PackedVector2Array()
				var wx := 0.0
				while wx <= size.x:
					pts.append(Vector2(wx, base_y + sin(wx * 0.016 + float(w) * 1.7) * 18.0))
					wx += 30.0
				canvas.draw_polyline(pts, col, 2.0, true)
		5:
			# Golden Cocoa: concentric swirl rings.
			col = Color(accent.r, accent.g, accent.b, 0.06 * a)
			var centers := [Vector2(-30, size.y - 120), Vector2(size.x + 30, size.y - 260)]
			for c in centers:
				for k in range(5):
					canvas.draw_arc(c, 90.0 + float(k) * 46.0, -1.4, 1.4, 40, col, 2.0, true)

static func theme(index: int) -> Dictionary:
	return THEMES[posmod(index, THEMES.size())]

static func theme_name(index: int) -> String:
	return String(theme(index)["name"])
