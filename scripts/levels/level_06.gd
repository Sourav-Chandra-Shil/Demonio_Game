class_name DemonioLevel06
extends RefCounted
## Level 6 - Moving Spikes.

const ROOM_LEFT := 90.0
const ROOM_RIGHT := 1190.0
const FLOOR_Y := 430.0
const SCREEN_HEIGHT := 720.0


static func definition() -> Dictionary:
	return {
		"name": "Moving Spikes",
		"custom_title": "LEVEL 06 - MOVING SPIKES",
		"custom_hint": "Run fast. Time your jumps.",
		"spawn": Vector2(165.0, 390.0),
		"door": Vector2(1120.0, 390.0),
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
		"floors": [
			Rect2(ROOM_LEFT, FLOOR_Y, 375.0, SCREEN_HEIGHT - FLOOR_Y),
			Rect2(465.0, FLOOR_Y, 80.0, SCREEN_HEIGHT - FLOOR_Y),
			Rect2(545.0, FLOOR_Y, ROOM_RIGHT - 545.0, SCREEN_HEIGHT - FLOOR_Y),
		],
		"platforms": [],
		"traps": [],
		"level_06_moving_spikes": true,
		"level_kill_zones": [Rect2(0.0, SCREEN_HEIGHT, 1280.0, 40.0)],
		"level_player_tuning": {
			"speed_multiplier": 1.20,
			"acceleration_multiplier": 1.20,
			"death_explosion": true,
			"left_limit": ROOM_LEFT + 12.0,
			"right_limit": ROOM_RIGHT - 12.0,
		},
	}