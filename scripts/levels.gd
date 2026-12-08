class_name Levels
extends RefCounted
## The 12 levels of the game, in order, as plain data that LevelBuilder turns
## into nodes. Floors are Rect2(x, y, width, height) with the walking surface at
## y = 600. Traps each have a `trigger` = the player x that springs them.


static func all() -> Array:
	return [
		preload("res://scripts/levels/level_01.gd").definition(),
		preload("res://scripts/levels/level_02.gd").definition(),
		preload("res://scripts/levels/level_03.gd").definition(),
		preload("res://scripts/levels/level_04.gd").definition(),

		preload("res://scripts/levels/level_05.gd").definition(),
		preload("res://scripts/levels/level_06.gd").definition(),
		preload("res://scripts/levels/level_07.gd").definition(),
		preload("res://scripts/levels/level_08.gd").definition(),
		preload("res://scripts/levels/level_09.gd").definition(),
		preload("res://scripts/levels/level_10.gd").definition(),
		preload("res://scripts/levels/level_11.gd").definition(),
		preload("res://scripts/levels/level_12.gd").definition(),
	]


## Background image for a level, chosen to match its theme/mood.
static func background(index: int) -> String:
	var names := [
		"bg_01", "bg_02", "bg_03", "bg_04", "bg_05",
		"bg_06", "bg_07", "bg_08", "bg_09", "bg_10",
		"bg_11", "bg_12",
	]
	var n: String = names[clampi(index, 0, names.size() - 1)]
	return "res://assets/backgrounds/%s.jpg" % n


## Ground/wall/block/spike colours tuned to suit each level's background.
static func theme(index: int) -> Dictionary:
	var themes := [
		{"floor": Color(0.28, 0.2, 0.13), "wall": Color(0.16, 0.11, 0.08), "block": Color(0.35, 0.4, 0.28), "spike": Color(0.9, 0.9, 0.8), "overlay": 0.3},
		{"floor": Color(0.22, 0.3, 0.16), "wall": Color(0.12, 0.17, 0.1), "block": Color(0.3, 0.36, 0.22), "spike": Color(0.92, 0.95, 0.86), "overlay": 0.32},
		{"floor": Color(0.42, 0.46, 0.54), "wall": Color(0.28, 0.32, 0.4), "block": Color(0.52, 0.56, 0.62), "spike": Color(0.95, 0.96, 0.98), "overlay": 0.22},
		{"floor": Color("#6B8596"), "wall": Color("#425764"), "block": Color("#8DA2AF"), "spike": Color("#D7E1E7"), "overlay": 0.18},
		{"floor": Color(0.46, 0.55, 0.68), "wall": Color(0.32, 0.4, 0.54), "block": Color(0.58, 0.64, 0.74), "spike": Color(0.97, 0.98, 1.0), "overlay": 0.22},
		{"floor": Color(0.24, 0.34, 0.24), "wall": Color(0.13, 0.2, 0.15), "block": Color(0.34, 0.33, 0.3), "spike": Color(0.9, 0.95, 0.95), "overlay": 0.3},
		{"floor": Color(0.26, 0.36, 0.24), "wall": Color(0.15, 0.22, 0.15), "block": Color(0.36, 0.36, 0.32), "spike": Color(0.92, 0.95, 0.92), "overlay": 0.3},
		{"floor": Color(0.26, 0.14, 0.15), "wall": Color(0.13, 0.08, 0.1), "block": Color(0.3, 0.17, 0.18), "spike": Color(0.9, 0.75, 0.75), "overlay": 0.3},
		{"floor": Color(0.24, 0.22, 0.34), "wall": Color(0.13, 0.12, 0.2), "block": Color(0.3, 0.27, 0.4), "spike": Color(0.85, 0.83, 0.95), "overlay": 0.3},
		{"floor": Color(0.2, 0.17, 0.24), "wall": Color(0.1, 0.08, 0.13), "block": Color(0.26, 0.22, 0.3), "spike": Color(0.85, 0.8, 0.92), "overlay": 0.34},
		{"floor": Color(0.28, 0.13, 0.13), "wall": Color(0.14, 0.07, 0.07), "block": Color(0.32, 0.16, 0.16), "spike": Color(0.92, 0.75, 0.68), "overlay": 0.3},
		{"floor": Color(0.24, 0.11, 0.13), "wall": Color(0.12, 0.06, 0.08), "block": Color(0.3, 0.14, 0.16), "spike": Color(0.95, 0.8, 0.75), "overlay": 0.3},
	]
	return themes[clampi(index, 0, themes.size() - 1)]


## A subtle door tint to harmonize with each level's background image.
static func door_tint(index: int) -> Color:
	var tints: Array[Color] = [
		Color(1.0, 0.82, 0.58), # Mushroom forest: warm honey wood.
		Color(0.95, 1.0, 0.88), # Bamboo: fresh pale green.
		Color(1.0, 0.98, 0.9), # Cloud pandas: warm cream with a blue shimmer.
		Color(1.0, 0.84, 0.76), # Cozy sunset room: peach.
		Color(0.9, 1.0, 1.0), # Pixel waterfall: icy blue-white.
		Color(1.0, 0.94, 0.78), # Mountain lake: warm sunlight gold.
		Color(0.82, 0.9, 1.0), # Moonlit temple: moon silver-blue.
		Color(0.9, 0.84, 1.0), # Gothic castle: pale violet glint.
		Color(0.88, 0.86, 1.0), # Moonlit woods: soft lavender.
		Color(1.0, 0.82, 0.76), # Red moon: pale ember rose.
		Color(1.0, 0.78, 0.72), # Crimson forest: warm rose.
		Color(1.0, 0.68, 0.62), # Dragon lake: ember red.
	]
	var background_tint_indices: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
	var level_index: int = clampi(index, 0, background_tint_indices.size() - 1)
	return tints[background_tint_indices[level_index]]


## Some (not all) levels have drifting floating platforms.
static func platform_motion(index: int) -> Dictionary:
	match index:
		_: 
			return {}
