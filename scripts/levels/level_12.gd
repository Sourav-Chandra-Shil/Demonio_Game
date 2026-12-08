class_name DemonioLevel12
extends RefCounted
## Level 12: the final gauntlet combines hidden gaps, spikes and crushers.

static func definition() -> Dictionary:
	return {
		"name": "Final Devil",
		"custom_title": "LEVEL 12 - FINAL DEVIL",
		"custom_hint": "Two hidden gaps. Moving hazards. One last escape.",
		"spawn": Vector2(150.0, 470.0),
		"door": Vector2(1155.0, 438.0),
		"align_door_to_floor": true,
		"skip_level_frame": true,
		"skip_default_kill_zone": true,
		"end_game_on_exit": true,
		"floors": [Rect2(80.0, 510.0, 1120.0, 210.0)],
		"platforms": [],
		"traps": [],
		"level_12_final_devil": true,
		"level_kill_zones": [Rect2(0.0, 738.0, 1280.0, 100.0)],
		"level_player_tuning": {
			"speed_multiplier": 1.40,
			"acceleration_multiplier": 1.45,
			"death_explosion": true,
			"left_limit": 92.0,
			"right_limit": 1188.0,
		},
	}
