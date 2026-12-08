class_name DemonioLevel02
extends RefCounted
## Level 2 - Trust the Floor?


static func definition() -> Dictionary:
	return {
		"name": "Trust the Floor?",
		"custom_title": "LEVEL 02 - TRUST THE FLOOR?",
		"custom_hint": "Reach the exit.",

		"spawn": Vector2(315.0, 400.0),
		"door": Vector2(980.0, 358.0),
		"door_size": Vector2(78.0, 96.0),
		"align_door_to_floor": true,
		"skip_level_frame": true,
		"skip_default_kill_zone": true,

		"level_background_color": Color("#71899E"),
		"level_floor_color": Color("#71899E"),
		"level_floor_top_color": Color("#71899E"),
		"level_floor_edge_color": Color("#71899E"),
		"palette_override": {
			"floor": Color("#71899E"),
			"wall": Color("#71899E"),
			"block": Color("#71899E"),
			"spike": Color("#344D63"),
		},

		"custom_platform_style": true,
		"custom_door_script": "res://scripts/custom_exit_door.gd",

		"floors": [
			Rect2(280.0, 430.0, 70.0, 290.0),
			Rect2(350.0, 480.0, 170.0, 240.0),
			Rect2(580.0, 480.0, 110.0, 240.0),
			Rect2(750.0, 480.0, 100.0, 240.0),
			Rect2(940.0, 430.0, 80.0, 50.0),
			Rect2(940.0, 480.0, 130.0, 240.0),
		],
		"platforms": [],

		"traps": [
			{
				"type": "collapse",
				"rect": Rect2(520.0, 480.0, 60.0, 44.0),
				"contact": false,
				"shake": false,
				"trigger_position": Vector2(550.0, 475.0),
				"trigger_size": Vector2(60.0, 12.0),
				"fall_distance": 320.0,
				"fall_duration": 0.22,
				"instant_collapse": true,
				"trap_gap_index": 0,
				"reveal_gap_on_disable": true,
				"horizontal_activation": true,
				"activation_distance": 25.0,
			},
			{
				"type": "collapse",
				"rect": Rect2(690.0, 480.0, 60.0, 44.0),
				"contact": false,
				"shake": false,
				"trigger_position": Vector2(720.0, 475.0),
				"trigger_size": Vector2(60.0, 12.0),
				"fall_distance": 320.0,
				"fall_duration": 0.22,
				"instant_collapse": true,
				"trap_gap_index": 1,
				"reveal_gap_on_disable": true,
				"horizontal_activation": true,
				"activation_distance": 25.0,
			},
		],

		"level_kill_zones": [
			Rect2(220.0, 680.0, 60.0, 40.0),
			Rect2(520.0, 680.0, 60.0, 40.0),
			Rect2(690.0, 680.0, 60.0, 40.0),
			Rect2(850.0, 680.0, 90.0, 40.0),
		],
		"level_player_tuning": {
			"speed": 225.0,
			"acceleration": 2080.0,
			"gravity": 1320.0,
			"jump_velocity": -520.0,
			"death_explosion": true,
			"left_limit": 220.0,
			"right_limit": 1070.0,
		},
		"level_02_room_art": true,
	}
