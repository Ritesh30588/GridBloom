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

static func theme(index: int) -> Dictionary:
	return THEMES[posmod(index, THEMES.size())]

static func theme_name(index: int) -> String:
	return String(theme(index)["name"])
