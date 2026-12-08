class_name DemonioLevel09
extends RefCounted
## Level 9 - Spike Escape.

const SCREEN_HEIGHT := 720.0
const FLOORS := [
	Rect2(80.0, 435.0, 435.0, 285.0),
	Rect2(590.0, 435.0, 530.0, 285.0),
	Rect2(1120.0, 535.0, 90.0, 185.0),
	Rect2(1210.0, 435.0, 30.0, 285.0),
]


static func definition() -> Dictionary:
	return {
		"name": "Spike Escape",
		"custom_title": "LEVEL 09 - SPIKE ESCAPE",
		"custom_hint": "Find shelter. Time your escape.",
		"spawn": Vector2(1080.0, 390.0),
		"door": Vector2(145.0, 390.0),
		"align_door_to_floor": true,
		"skip_level_frame": true,
		"skip_default_kill_zone": true,
		"level_background_color": Color("#71899E"),
		"palette_override": {
			"floor": Color("#71899E"),
			"wall": Color("#71899E"),
			"block": Color("#71899E"),
			"spike": Color("#344D63"),
		},
		"custom_platform_style": true,
		"custom_door_script": "res://scripts/custom_exit_door.gd",
		"floors": FLOORS.duplicate(),
		"platforms": [],
		"traps": [],
		"level_09_spike_escape": true,
		"level_kill_zones": [Rect2(0.0, SCREEN_HEIGHT, 1280.0, 40.0)],
		"level_player_tuning": {
			"speed_multiplier": 1.20,
			"acceleration_multiplier": 1.20,
			"death_explosion": true,
			"left_limit": 92.0,
			"right_limit": 1198.0,
		},
	}