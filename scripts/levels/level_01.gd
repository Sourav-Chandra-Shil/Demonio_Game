class_name DemonioLevel01
extends Node2D
## Level 1's authoritative layout and trap configuration.

const FLOOR_Y: float = 480.0


static func definition() -> Dictionary:
	return {
		# Level information.
		"name": "Warm Up",
		"custom_title": "LEVEL 01 - WARM UP",
		"custom_hint": "Reach the exit.",

		# Player and exit.
		"spawn": Vector2(190.0, 420.0),
		"door": Vector2(1070.0, 408.0),
		"align_door_to_floor": true,
		"door_size": Vector2(78.0, 96.0),
		"skip_level_frame": true,
		"skip_default_kill_zone": true,
		"level_kill_zones": [
			Rect2(640.0, 520.0, 1400.0, 400.0),
			Rect2(-80.0, 360.0, 210.0, 520.0),
			Rect2(1170.0, 360.0, 210.0, 520.0),
		],
		"level_player_tuning": {
			"speed": 225.0,
			"acceleration": 2080.0,
			"gravity": 1320.0,
			"jump_velocity": -520.0,
			"death_explosion": true,
		},
		"collapse_fall_duration": 0.28,

		# Blue-grey cartoon-corridor palette.
		"level_background_color": Color("#DCEAF4"),
		"palette_override": {
			"floor": Color("#71899E"),
			"wall": Color("#435C72"),
			"block": Color("#58768E"),
			"spike": Color("#344D63"),
		},

		# Starting and final floor sections, bridged by the hidden trap.
		"floors": [
			Rect2(130.0, FLOOR_Y, 630.0, 120.0),
			Rect2(844.0, FLOOR_Y, 306.0, 120.0),
		],

		# No floating ceiling or decorative platform for the enclosed corridor.
		"platforms": [],
		"traps": [
			{
				"type": "collapse",
				"rect": Rect2(760.0, FLOOR_Y, 84.0, 120.0),
				"trigger": 718.0,
				"fall_duration": 0.28,
			},
		],

		# Room art configuration.
		"level_room_art": {
			"outer_color": "#71899E",
			"inner_color": "#DCEAF4",
			"room": Rect2(130.0, 280.0, 1020.0, 200.0),
			"gap": Rect2(760.0, 480.0, 84.0, 120.0),
		},
	}


static func level_data() -> Dictionary:
	return definition()


func build_level(data: Dictionary) -> Dictionary:
	return LevelBuilder.build(data, self, 0)
