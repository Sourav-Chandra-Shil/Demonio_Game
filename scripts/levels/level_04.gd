class_name DemonioLevel04
extends RefCounted
## Level 4 - Continuous Chasing Floor.

const ROOM_LEFT := 135.0
const ROOM_RIGHT := 1145.0
const FLOOR_Y := 478.0
const SCREEN_HEIGHT := 720.0

const SPAWN_POSITION := Vector2(220.0, 435.0)
const DOOR_POSITION := Vector2(1085.0, 435.0)
const OUTER_COLOR := Color("#71899E")


static func definition() -> Dictionary:
	return {
		"name": "Chasing Floor",
		"custom_title": "LEVEL 04 - CHASING FLOOR",
		"custom_hint": "Keep running. Trust nothing.",
		"spawn": SPAWN_POSITION,
		"door": DOOR_POSITION,
		"door_size": Vector2(78.0, 96.0),
		"align_door_to_floor": true,
		"skip_level_frame": true,
		"skip_default_kill_zone": true,
		"level_background_color": OUTER_COLOR,
		"custom_platform_style": true,
		"custom_door_script": "res://scripts/custom_exit_door.gd",
		"floors": [Rect2(ROOM_LEFT, FLOOR_Y, ROOM_RIGHT - ROOM_LEFT, SCREEN_HEIGHT - FLOOR_Y)],
		"platforms": [],
		"traps": [],
		"level_04_chase": true,
		"level_kill_zones": [Rect2(ROOM_LEFT, SCREEN_HEIGHT, ROOM_RIGHT - ROOM_LEFT, 40.0)],
		"level_player_tuning": {
			"speed_multiplier": 1.40,
			"acceleration_multiplier": 1.40,
			"death_explosion": true,
			"left_limit": ROOM_LEFT + 12.0,
			"right_limit": ROOM_RIGHT - 12.0,
		},
	}