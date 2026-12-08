class_name DemonioLevel08
extends RefCounted
## Level 8 - Spike Chase.

const SCREEN_HEIGHT := 720.0
const FLOORS := [
	Rect2(80.0, 320.0, 240.0, 400.0),
	Rect2(320.0, 358.0, 40.0, 362.0),
	Rect2(360.0, 396.0, 40.0, 324.0),
	Rect2(400.0, 434.0, 40.0, 286.0),
	Rect2(440.0, 472.0, 40.0, 248.0),
	Rect2(480.0, 510.0, 270.0, 210.0),
	Rect2(750.0, 472.0, 40.0, 248.0),
	Rect2(790.0, 434.0, 40.0, 286.0),
	Rect2(830.0, 396.0, 40.0, 324.0),
	Rect2(870.0, 358.0, 40.0, 362.0),
	Rect2(910.0, 320.0, 65.0, 400.0),
	Rect2(1050.0, 320.0, 160.0, 400.0),
]


static func definition() -> Dictionary:
	return {
		"name": "Spike Chase",
		"custom_title": "LEVEL 08 - SPIKE CHASE",
		"custom_hint": "Keep moving. Never look back.",
		"spawn": Vector2(155.0, 275.0),
		"door": Vector2(1140.0, 275.0),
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
		"level_08_spike_chase": true,
		"level_kill_zones": [Rect2(0.0, SCREEN_HEIGHT, 1280.0, 40.0)],
		"level_player_tuning": {
			"speed_multiplier": 1.20,
			"acceleration_multiplier": 1.20,
			"death_explosion": true,
			"left_limit": 92.0,
			"right_limit": 1198.0,
		},
	}