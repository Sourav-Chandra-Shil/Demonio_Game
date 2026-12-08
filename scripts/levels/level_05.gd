class_name DemonioLevel05
extends RefCounted
## Level 5 - Deadly Descent.

const ROOM_LEFT := 230.0
const ROOM_RIGHT := 1000.0
const FLOOR_Y := 475.0
const SCREEN_HEIGHT := 720.0


static func definition() -> Dictionary:
	return {
		"name": "Deadly Descent",
		"custom_title": "LEVEL 05 - DEADLY DESCENT",
		"custom_hint": "Watch your step. Nothing is safe.",
		"spawn": Vector2(780.0, 235.0),
		"door": Vector2(310.0, 430.0),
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
			Rect2(660.0, 280.0, 190.0, 48.0),
			Rect2(ROOM_LEFT, FLOOR_Y, ROOM_RIGHT - ROOM_LEFT, SCREEN_HEIGHT - FLOOR_Y),
		],
		"platforms": [],
		"traps": [],
		"level_05_deadly_descent": true,
		"level_kill_zones": [Rect2(0.0, SCREEN_HEIGHT, 1280.0, 40.0)],
		"level_player_tuning": {
			"death_explosion": true,
			"left_limit": ROOM_LEFT - 10.0,
			"right_limit": ROOM_RIGHT + 10.0,
		},
	}