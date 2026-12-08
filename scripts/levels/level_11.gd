class_name DemonioLevel11
extends RefCounted
## Level 11: four independently timed ceiling crushers and one hidden gap.

static func definition() -> Dictionary:
	return {
		"name": "The Crushing Room",
		"custom_title": "LEVEL 11 - THE CRUSHING ROOM",
		"custom_hint": "Watch the ceiling. Time your jumps and keep moving.",
		"spawn": Vector2(150.0, 470.0),
		"door": Vector2(1155.0, 438.0),
		"align_door_to_floor": true,
		"skip_level_frame": true,
		"skip_default_kill_zone": true,
		"floors": [Rect2(80.0, 510.0, 1120.0, 210.0)],
		"platforms": [],
		"traps": [],
		"level_11_crushing_room": true,
		"level_kill_zones": [Rect2(0.0, 738.0, 1280.0, 100.0)],
		"level_player_tuning": {
			"speed_multiplier": 1.30,
			"acceleration_multiplier": 1.30,
			"death_explosion": true,
			"left_limit": 92.0,
			"right_limit": 1188.0,
		},
	}
