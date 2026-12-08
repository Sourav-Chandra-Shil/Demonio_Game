class_name DemonioLevel07
extends RefCounted
## Level 7 - Wrong Way.

const ROOM_LEFT := 110.0
const ROOM_RIGHT := 1100.0
const FLOOR_Y := 570.0
const SCREEN_HEIGHT := 720.0
const OUTER_COLOR := Color("#71899E")


static func definition() -> Dictionary:
	return {
		"name": "Wrong Way",
		"custom_title": "LEVEL 07 - WRONG WAY",
		"custom_hint": "Choose your direction wisely.",
		"spawn": Vector2(615.0, 110.0),
		"door": Vector2(1030.0, 525.0),
		"align_door_to_floor": true,
		"skip_level_frame": true,
		"skip_default_kill_zone": true,
		"level_background_color": OUTER_COLOR,
		"palette_override": {
			"floor": OUTER_COLOR,
			"wall": OUTER_COLOR,
			"block": OUTER_COLOR,
			"spike": Color("#344D63"),
		},
		"custom_platform_style": true,
		"custom_door_script": "res://scripts/custom_exit_door.gd",
		"floors": [
			Rect2(ROOM_LEFT, FLOOR_Y, ROOM_RIGHT - ROOM_LEFT, SCREEN_HEIGHT - FLOOR_Y),
			Rect2(430.0, 105.0, 50.0, 295.0),
			Rect2(580.0, 155.0, 70.0, 245.0),
			Rect2(780.0, 105.0, 55.0, 295.0),
		],
		"platforms": [],
		"traps": [],
		"level_07_wrong_way": true,
		"level_kill_zones": [Rect2(0.0, SCREEN_HEIGHT, 1280.0, 40.0)],
		"level_player_tuning": {
			"speed_multiplier": 1.20,
			"acceleration_multiplier": 1.20,
			"death_explosion": true,
			"left_limit": ROOM_LEFT + 12.0,
			"right_limit": ROOM_RIGHT - 12.0,
		},
	}