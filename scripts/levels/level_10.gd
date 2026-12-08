class_name DemonioLevel10
extends RefCounted
## Level 10 - Moving Platform.

const SCREEN_HEIGHT := 720.0
const FLOORS := [
	Rect2(80.0, 500.0, 320.0, 220.0),
	Rect2(960.0, 430.0, 240.0, 290.0),
]


static func definition() -> Dictionary:
	return {
		"name": "Moving Platform",
		"custom_title": "LEVEL 10 - MOVING PLATFORM",
		"custom_hint": "Ride the rising platform across the pit. Jump to the second platform.",
		"spawn": Vector2(150.0, 455.0),
		"door": Vector2(1110.0, 385.0),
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
		"level_10_moving_platform": true,
		"level_kill_zones": [Rect2(0.0, SCREEN_HEIGHT, 1280.0, 40.0)],
		"level_player_tuning": {
			"speed_multiplier": 1.44,
			"acceleration_multiplier": 1.50,
			"death_explosion": true,
			"left_limit": 92.0,
			"right_limit": 1188.0,
		},
	}