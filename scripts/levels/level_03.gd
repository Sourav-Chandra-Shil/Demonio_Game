class_name DemonioLevel03
extends RefCounted
## Level 3 - Moving Trap.

const ROOM_RECT := Rect2(275.0, 338.0, 805.0, 144.0)
const FLOOR_Y := 482.0

const SPAWN_POSITION := Vector2(400.0, 440.0)
const DOOR_POSITION := Vector2(1010.0, 410.0)

const OUTER_COLOR := Color("#71899E")
const INNER_COLOR := Color("#DCEAF4")


static func definition() -> Dictionary:
	return {
		"name": "Moving Trap",
		"custom_title": "LEVEL 03 - MOVING TRAP",
		"custom_hint": "Jump the moving gap, then jump again when the hidden shaft opens.",
		"spawn": SPAWN_POSITION,
		"door": DOOR_POSITION,
		"door_size": Vector2(78.0, 96.0),
		"align_door_to_floor": true,
		"door_floor_offset": 0.0,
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
		"floors": [Rect2(ROOM_RECT.position.x, FLOOR_Y, ROOM_RECT.size.x, 238.0)],
		"traps": [],
		"level_03_moving_trap": true,
		"level_kill_zones": [Rect2(ROOM_RECT.position.x, 720.0, ROOM_RECT.size.x, 20.0)],
		"level_player_tuning": {
			"speed": 225.0,
			"acceleration": 2080.0,
			"gravity": 1320.0,
			"jump_velocity": -520.0,
			"death_explosion": true,
			"left_limit": ROOM_RECT.position.x + 12.0,
			"right_limit": ROOM_RECT.end.x - 12.0,
		},
	}