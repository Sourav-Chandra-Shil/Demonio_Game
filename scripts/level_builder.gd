class_name LevelBuilder
extends RefCounted
## Builds a level Dictionary (see Levels) into a live node tree under `parent`.

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const CUSTOM_PLAYER_SCRIPT := preload("res://scripts/custom_player.gd")
const COLLAPSE_SCRIPT := preload("res://scripts/traps/collapsing_floor.gd")
const BLOCK_SCRIPT := preload("res://scripts/traps/falling_block.gd")
const SPIKES_SCRIPT := preload("res://scripts/traps/rising_spikes.gd")
const HAZARD_SCRIPT := preload("res://scripts/hazard.gd")
const DOOR_SCRIPT := preload("res://scripts/exit_door.gd")
const MOVING_SCRIPT := preload("res://scripts/moving_platform.gd")

const DOOR_TEXTURE := "res://assets/generated/cozy_blue_grey_door.png"
const COZY_DOOR_TEXTURE: Texture2D = preload("res://assets/generated/cozy_blue_grey_door.png")

const GROUND_COLOR := Color(0.215686, 0.235294, 0.278431, 1)
const WALL_COLOR := Color(0.145098, 0.160784, 0.196078, 1)
const BLOCK_COLOR := Color(0.290196, 0.309804, 0.349020, 1)
const SPIKE_COLOR := Color(0.85098, 0.870588, 0.913725, 1)
const DOOR_COLOR := Color(0.329412, 0.231373, 0.113725, 1)
const DOOR_INNER_COLOR := Color(0.529412, 0.384314, 0.192157, 1)
const LEGACY_DOOR_SCRIPT: Script = preload("res://scripts/exit_door.gd")

const FLOOR_TOP := 600.0
const CUSTOM_PLATFORM_SCRIPT := preload("res://scripts/custom_platform.gd")
const FLOOR_TRIGGER_SCRIPT := preload("res://scripts/traps/floor_trigger.gd")
const CUSTOM_DOOR_SCRIPT := preload("res://scripts/custom_exit_door.gd")
const REVERSE_BLOCKS_SCRIPT := preload("res://scripts/traps/reverse_blocks_controller.gd")
const FLOATING_PLATFORM_SCRIPT := preload("res://scripts/floating_platform.gd")
const LEVEL_ROOM_ART_SCRIPT := preload("res://scripts/levels/level_room_art.gd")
const LEVEL_02_ROOM_ART_SCRIPT := preload("res://scripts/levels/level_02_room_art.gd")
const LEVEL_03_MOVING_TRAP_SCRIPT := preload("res://scripts/traps/level_03_moving_trap_controller.gd")
const LEVEL_04_CHASE_SCRIPT := preload("res://scripts/traps/level_04_chase_controller.gd")
const LEVEL_05_DEADLY_DESCENT_SCRIPT := preload("res://scripts/traps/level_05_deadly_descent_controller.gd")
const LEVEL_06_MOVING_SPIKES_SCRIPT := preload("res://scripts/traps/level_06_moving_spikes_controller.gd")
const LEVEL_07_WRONG_WAY_SCRIPT := preload("res://scripts/traps/level_07_wrong_way_controller.gd")
const LEVEL_08_SPIKE_CHASE_SCRIPT := preload("res://scripts/traps/level_08_spike_chase_controller.gd")
const LEVEL_09_SPIKE_ESCAPE_SCRIPT := preload("res://scripts/traps/level_09_spike_escape_controller.gd")
const LEVEL_10_MOVING_PLATFORM_SCRIPT := preload("res://scripts/traps/level_10_moving_platform_controller.gd")

const LEVEL_11_CRUSHING_ROOM_SCRIPT := preload("res://scripts/traps/level_11_crushing_room_controller.gd")
const LEVEL_12_FINAL_DEVIL_SCRIPT := preload("res://scripts/traps/level_12_final_devil_controller.gd")


static func build(data: Dictionary, parent: Node, index: int = 0) -> Dictionary:
	var theme: Dictionary = Levels.theme(index).duplicate()
	var palette_override: Dictionary = data.get("palette_override", {})
	theme.merge(palette_override, true)
	var custom_style: bool = bool(data.get("custom_platform_style", false))
	var custom_player_script: Script = load(String(data.custom_player_script)) if data.has("custom_player_script") else null
	var floor_col: Color = theme.floor
	var wall_col: Color = theme.wall
	var block_col: Color = theme.block
	var spike_col: Color = theme.spike
	if bool(data.get("skip_default_kill_zone", false)):
		parent.set_meta("skip_default_kill_zone", true)


	# Static frame: ceiling and two side walls.
	if not bool(data.get("skip_level_frame", false)): 
		_add_block(parent, Vector2(640, 15), Vector2(1300, 30), wall_col)
		_add_block(parent, Vector2(-15, 360), Vector2(30, 720), wall_col)
		_add_block(parent, Vector2(1295, 360), Vector2(30, 720), wall_col)
	for frame_rect: Rect2 in data.get("level_frame_rects", []):
		_add_block(parent, frame_rect.position + frame_rect.size * 0.5, frame_rect.size, wall_col)

	# Solid ground.
	var floors: Array = data.get("floors", [])
	parent.set_meta("floating_platform_style", bool(data.get("floating_platform_style", false)))
	var moving_trap_controller: Node = null
	var level_04_chase_controller: Node = null
	var level_05_deadly_descent_controller: Node = null
	var level_06_moving_spikes_controller: Node = null
	var level_07_wrong_way_controller: Node = null
	var level_08_spike_chase_controller: Node = null
	var level_09_spike_escape_controller: Node = null
	var level_10_moving_platform_controller: Node = null
	var final_room_controller: Node = null
	if bool(data.get("level_03_moving_trap", false)):
		moving_trap_controller = LEVEL_03_MOVING_TRAP_SCRIPT.new()
		moving_trap_controller.name = "Level03MovingTrapController"
		parent.add_child(moving_trap_controller)
	elif bool(data.get("level_04_chase", false)):
		level_04_chase_controller = LEVEL_04_CHASE_SCRIPT.new()
		level_04_chase_controller.name = "Level04ChaseController"
		parent.add_child(level_04_chase_controller)
	elif bool(data.get("level_05_deadly_descent", false)):
		level_05_deadly_descent_controller = LEVEL_05_DEADLY_DESCENT_SCRIPT.new()
		level_05_deadly_descent_controller.name = "Level05DeadlyDescentController"
		parent.add_child(level_05_deadly_descent_controller)
	elif bool(data.get("level_06_moving_spikes", false)):
		level_06_moving_spikes_controller = LEVEL_06_MOVING_SPIKES_SCRIPT.new()
		level_06_moving_spikes_controller.name = "Level06MovingSpikesController"
		parent.add_child(level_06_moving_spikes_controller)
	elif bool(data.get("level_07_wrong_way", false)):
		level_07_wrong_way_controller = LEVEL_07_WRONG_WAY_SCRIPT.new()
		level_07_wrong_way_controller.name = "Level07WrongWayController"
		parent.add_child(level_07_wrong_way_controller)
	elif bool(data.get("level_08_spike_chase", false)):
		level_08_spike_chase_controller = LEVEL_08_SPIKE_CHASE_SCRIPT.new()
		level_08_spike_chase_controller.name = "Level08SpikeChaseController"
		parent.add_child(level_08_spike_chase_controller)
	elif bool(data.get("level_09_spike_escape", false)):
		level_09_spike_escape_controller = LEVEL_09_SPIKE_ESCAPE_SCRIPT.new()
		level_09_spike_escape_controller.name = "Level09SpikeEscapeController"
		parent.add_child(level_09_spike_escape_controller)
	elif bool(data.get("level_10_moving_platform", false)):
		level_10_moving_platform_controller = LEVEL_10_MOVING_PLATFORM_SCRIPT.new()
		level_10_moving_platform_controller.name = "Level10MovingPlatformController"
		parent.add_child(level_10_moving_platform_controller)
	elif bool(data.get("level_11_crushing_room", false)):
		final_room_controller = LEVEL_11_CRUSHING_ROOM_SCRIPT.new()
		final_room_controller.name = "Level11CrushingRoomController"
		parent.add_child(final_room_controller)
	elif bool(data.get("level_12_final_devil", false)):
		final_room_controller = LEVEL_12_FINAL_DEVIL_SCRIPT.new()
		final_room_controller.name = "Level12FinalDevilController"
		parent.add_child(final_room_controller)
	else:
		for r: Rect2 in floors:
			var floor_center: Vector2 = r.position + r.size * 0.5
			if custom_style:
				var custom_floor: StaticBody2D = _add_custom_platform(parent, floor_center, r.size, false)
				if data.has("level_floor_color"):
					custom_floor.set("body_color", Color(data.level_floor_color))
					custom_floor.set("top_color", Color(data.get("level_floor_top_color", Color.WHITE)))
					custom_floor.set("edge_color", Color(data.get("level_floor_edge_color", "#425764")))
			else:
				_add_block(parent, floor_center, r.size, floor_col)

	var floating_decor: bool = bool(data.get("floating_platform_style", false))

	# Floating platforms the panda can climb. Some levels make them drift.
	var platforms: Array = data.get("platforms", [])
	var motion: Dictionary = data.get("platform_motion_override", Levels.platform_motion(index))
	var p: int = 0
	for r: Rect2 in platforms:
		var centre: Vector2 = r.position + r.size * 0.5
		if floating_decor:
			_add_floating_platform(parent, centre, r.size, float(p) * 0.9)
		elif motion.is_empty():
			_add_block(parent, centre, r.size, floor_col)
		else:
			_add_moving_block(parent, centre, r.size, floor_col, motion, float(p) * 0.9)
		p += 1

	# Traps.
	var custom_trap_floor: StaticBody2D = null
	if bool(data.get("reverse_blocks", false)):
		var reverse_blocks: Node2D = REVERSE_BLOCKS_SCRIPT.new()
		reverse_blocks.name = "ReverseBlocksController"
		parent.add_child(reverse_blocks)

	for trap_data: Dictionary in data.traps:
		if custom_style and bool(trap_data.get("contact", false)) and not bool(trap_data.get("horizontal_activation", false)):
			custom_trap_floor = _add_custom_platform(parent, trap_data.rect.position + trap_data.rect.size * 0.5, trap_data.rect.size, true)
			custom_trap_floor.set("body_color", Color(data.get("level_floor_color", floor_col)))
			custom_trap_floor.set("top_color", Color(data.get("level_floor_top_color", floor_col)))
			custom_trap_floor.set("edge_color", Color(data.get("level_floor_edge_color", block_col)))
			custom_trap_floor.set("fall_distance", float(trap_data.get("fall_distance", 320.0)))
			custom_trap_floor.set("fall_duration", float(trap_data.get("fall_duration", 0.55)))
			custom_trap_floor.set("reveal_gap_on_disable", bool(trap_data.get("reveal_gap_on_disable", false)))
			custom_trap_floor.set("instant_collapse", bool(trap_data.get("instant_collapse", false)))
			custom_trap_floor.set("trap_gap_index", int(trap_data.get("trap_gap_index", -1)))
			custom_trap_floor.set("horizontal_activation", bool(trap_data.get("horizontal_activation", false)))
			custom_trap_floor.set("activation_distance", float(trap_data.get("activation_distance", 25.0)))
			custom_trap_floor.set("trap_left_x", float(trap_data.rect.position.x))
			custom_trap_floor.set("trap_right_x", float(trap_data.rect.end.x))
		else:
			_make_trap(parent, trap_data, floor_col, block_col, spike_col)
		if custom_style and bool(trap_data.get("contact", false)):
			var trigger_area: Area2D = Area2D.new()
			trigger_area.set_script(FLOOR_TRIGGER_SCRIPT)
			trigger_area.position = trap_data.trigger_position
			trigger_area.set("trigger_size", trap_data.trigger_size)
			trigger_area.set("target_floor", custom_trap_floor)
			trigger_area.collision_layer = 0
			trigger_area.collision_mask = 1
			parent.add_child(trigger_area)

	_add_kill_zone(parent, data)

	var door_pos: Vector2 = data.door
	var door_script: Script = CUSTOM_DOOR_SCRIPT
	var door_floor_top: float = FLOOR_TOP
	var matching_floor: bool = false
	for floor_rect: Rect2 in data.get("floors", []):
		if door_pos.x >= floor_rect.position.x and door_pos.x <= floor_rect.end.x:
			if not matching_floor or floor_rect.position.y < door_floor_top:
				door_floor_top = floor_rect.position.y
			matching_floor = true
	door_pos.y = door_floor_top - 72.0
	var door_size: Vector2 = data.get("door_size", Vector2(108.0, 144.0))
	var door: Area2D = _make_door(parent, door_pos, Levels.door_tint(index), door_script, door_floor_top, door_size)
	if bool(data.get("align_door_to_floor", false)) and parent is Node2D:
		_align_door_to_floor(door, parent as Node2D, door_floor_top, float(data.get("door_floor_offset", 1.0)))


	var player: Player = PLAYER_SCENE.instantiate()
	if custom_player_script != null:
		player.set_script(custom_player_script)
		if player.has_method("setup_for_custom_level"):
			player.call("setup_for_custom_level")
	player.position = data.spawn
	if data.has("level_player_tuning"):
		var tuning: Dictionary = data.level_player_tuning
		var speed_multiplier: float = float(tuning.get("speed_multiplier", 1.0))
		var acceleration_multiplier: float = float(tuning.get("acceleration_multiplier", 1.0))
		player.set("speed_override", float(tuning.get("speed", 180.0)) * speed_multiplier)
		player.set("acceleration_override", float(tuning.get("acceleration", 1600.0)) * acceleration_multiplier)
		player.set("gravity_override", float(tuning.get("gravity", 1100.0)))
		player.set("jump_velocity_override", float(tuning.get("jump_velocity", -480.0)))
		player.set("death_explosion", bool(tuning.get("death_explosion", false)))
		player.set("left_limit", float(tuning.get("left_limit", -INF)))
		player.set("right_limit", float(tuning.get("right_limit", INF)))
	parent.add_child(player)
	if moving_trap_controller != null:
		moving_trap_controller.set("player", player)
	if level_04_chase_controller != null:
		level_04_chase_controller.call(
			"setup",
			player,
			player.speed_override,
			player.collision_mask,
			0
		)
	if level_05_deadly_descent_controller != null:
		level_05_deadly_descent_controller.call("setup", player)
	if level_06_moving_spikes_controller != null:
		level_06_moving_spikes_controller.call("setup", player)
	if level_07_wrong_way_controller != null:
		level_07_wrong_way_controller.call("setup", player)
	if level_08_spike_chase_controller != null:
		level_08_spike_chase_controller.call("setup", player, player.speed_override, player.collision_layer)
	if level_09_spike_escape_controller != null:
		level_09_spike_escape_controller.call("setup", player, player.speed_override, player.collision_layer)
	if level_10_moving_platform_controller != null:
		level_10_moving_platform_controller.call("setup", player, player.collision_layer)
	if final_room_controller != null:
		final_room_controller.call("setup", player, player.collision_mask)
	if bool(data.get("reverse_blocks", false)):
		var controller: Node = parent.get_node("ReverseBlocksController")
		controller.set("player", player)
		controller.set("hud_hint", parent.get_tree().current_scene.get_node_or_null("HUD/HintLabel"))

	if data.has("level_room_art"):
		var room_art: Node = LEVEL_ROOM_ART_SCRIPT.new()
		room_art.name = "LevelRoomArt"
		parent.add_child(room_art)
		parent.move_child(room_art, 0)
		var art_data: Dictionary = data.level_room_art
		room_art.set("outer_color", Color(art_data.get("outer_color", "#71899E")))
		room_art.set("inner_color", Color(art_data.get("inner_color", "#DCEAF4")))
		room_art.call("setup", art_data.get("room", Rect2()), art_data.get("gap", Rect2()))

	if bool(data.get("level_02_room_art", false)):
		var room_art_02: Node = LEVEL_02_ROOM_ART_SCRIPT.new()
		room_art_02.name = "Level02RoomArt"
		parent.add_child(room_art_02)
		parent.move_child(room_art_02, 0)

	return {"player": player, "door": door}


static func load_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	if FileAccess.file_exists(path):
		# Fallback while the editor hasn't imported the image yet.
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null:
			return ImageTexture.create_from_image(img)
	return null


static func _add_decorative_strip(parent: Node, centre: Vector2, size: Vector2, color: Color, top_color: Color) -> void:
	var strip: Polygon2D = Polygon2D.new()
	strip.position = centre
	strip.polygon = _rect_points(size)
	strip.color = color
	strip.z_index = -1
	parent.add_child(strip)
	var top: Polygon2D = Polygon2D.new()
	top.position = Vector2(centre.x, centre.y - size.y * 0.5 + 3.0)
	top.polygon = _rect_points(Vector2(size.x, 6.0))
	top.color = top_color
	top.z_index = -1
	parent.add_child(top)


static func _add_floating_platform(parent: Node, centre: Vector2, size: Vector2, phase: float) -> void:
	var body: AnimatableBody2D = FLOATING_PLATFORM_SCRIPT.new()
	body.position = centre
	body.collision_layer = 1
	body.collision_mask = 0
	body.call("setup", size, 50.0, 1.25, phase)
	parent.add_child(body)


static func _add_moving_block(parent: Node, centre: Vector2, size: Vector2, color: Color, motion: Dictionary, phase: float) -> void:
	var body := AnimatableBody2D.new()
	body.set_script(MOVING_SCRIPT)
	body.position = centre
	body.z_index = 0
	body.collision_layer = 1
	body.collision_mask = 0
	var axis: Vector2 = Vector2(0, 1) if String(motion.get("axis", "y")) == "y" else Vector2(1, 0)
	body.call("setup", float(motion.get("amplitude", 10.0)), float(motion.get("speed", 1.3)), axis, phase)
	body.add_child(_shape(size))
	body.add_child(_polygon(size, color))
	parent.add_child(body)


static func _add_custom_platform(parent: Node, centre: Vector2, size: Vector2, is_trap: bool) -> StaticBody2D:
	var platform: StaticBody2D = StaticBody2D.new()
	platform.set_script(CUSTOM_PLATFORM_SCRIPT)
	platform.position = centre
	platform.collision_layer = 1
	platform.collision_mask = 0
	platform.set("platform_size", size)
	platform.set("is_trap", is_trap)
	if bool(parent.get_meta("floating_platform_style", false)):
		platform.set("body_color", Color("#6B8596"))
		platform.set("top_color", Color("#C7D3DA"))
		platform.set("edge_color", Color("#425764"))
	parent.add_child(platform)
	return platform


static func _add_block(parent: Node, center: Vector2, size: Vector2, color: Color, z: int = 0) -> void:
	var body := StaticBody2D.new()
	body.position = center
	body.z_index = z
	body.collision_layer = 1
	body.collision_mask = 0
	body.add_child(_shape(size))
	var poly := Polygon2D.new()
	poly.polygon = _rect_points(size)
	poly.color = color
	body.add_child(poly)
	parent.add_child(body)


static func _make_trap(parent: Node, t: Dictionary, floor_col: Color, block_col: Color, spike_col: Color) -> void:
	match String(t.get("type", "")):
		"collapse":
			if bool(t.get("contact", false)):
				return
			if bool(t.get("contact", false)):
				return
			var r: Rect2 = t.rect
			var falling: StaticBody2D = StaticBody2D.new()
			if bool(t.get("contact", false)):
				falling.set_script(preload("res://scripts/traps/trap_floor.gd"))
				falling.set("platform_size", r.size)
			else:
				falling.set_script(COLLAPSE_SCRIPT)
				falling.add_child(_shape(r.size))
				falling.add_child(_polygon(r.size, floor_col))
			falling.position = r.position + r.size * 0.5
			falling.collision_layer = 1
			falling.collision_mask = 0
			falling.set("trigger_x", INF if bool(t.get("horizontal_activation", false)) else float(t.get("trigger", 0.0)))
			if bool(t.get("horizontal_activation", false)):
				falling.set("horizontal_activation", true)
				falling.set("activation_distance", float(t.get("activation_distance", 25.0)))
				falling.set("trap_left_x", r.position.x)
				falling.set("trap_right_x", r.end.x)
				falling.set("trap_gap_index", int(t.get("trap_gap_index", -1)))
			parent.add_child(falling)
			if bool(t.get("contact", false)):
				var trigger_area: Area2D = Area2D.new()
				trigger_area.position = Vector2(t.trigger_position)
				trigger_area.collision_layer = 0
				trigger_area.collision_mask = 1
				trigger_area.set_script(preload("res://scripts/traps/floor_trigger.gd"))
				trigger_area.set("trigger_size", Vector2(t.trigger_size))
				trigger_area.set("target_floor", falling)
				parent.add_child(trigger_area)
		"block":
			var w: float = float(t.w)
			var h: float = float(t.h)
			var surface: float = float(t.get("y", FLOOR_TOP))
			var drop := StaticBody2D.new()
			drop.set_script(BLOCK_SCRIPT)
			drop.position = Vector2(float(t.x) + w * 0.5, -h * 0.5 - 40.0)
			drop.collision_layer = 1
			drop.collision_mask = 0
			drop.set("trigger_x", float(t.trigger))
			drop.set("drop_distance", surface + 40.0)
			drop.add_child(_shape(Vector2(w, h)))
			drop.add_child(_polygon(Vector2(w, h), block_col))
			parent.add_child(drop)
		"pillar":
			var w: float = float(t.w)
			var h: float = float(t.h)
			var surface: float = float(t.get("y", FLOOR_TOP))
			var rise := StaticBody2D.new()
			rise.set_script(BLOCK_SCRIPT)
			rise.position = Vector2(float(t.x) + w * 0.5, surface + h * 0.5 + 40.0)
			rise.z_index = -1
			rise.collision_layer = 1
			rise.collision_mask = 0
			rise.set("trigger_x", float(t.trigger))
			rise.set("drop_distance", -(h + 40.0))
			rise.add_child(_shape(Vector2(w, h)))
			rise.add_child(_polygon(Vector2(w, h), block_col))
			parent.add_child(rise)
		"spikes_up":
			var w: float = float(t.w)
			var surface: float = float(t.get("y", FLOOR_TOP))
			var area := Area2D.new()
			area.set_script(SPIKES_SCRIPT)
			area.position = Vector2(float(t.x) + w * 0.5, surface + 40.0)
			area.z_index = -1
			area.collision_layer = 0
			area.collision_mask = 1
			area.set("trigger_x", float(t.trigger))
			area.set("rise_distance", 40.0)
			var cs := _shape(Vector2(w, 36.0))
			cs.position = Vector2(0, -18)
			area.add_child(cs)
			var poly := Polygon2D.new()
			poly.polygon = _spike_points(w)
			poly.color = spike_col
			area.add_child(poly)
			parent.add_child(area)


static func _add_kill_zone(parent: Node, data: Dictionary) -> void:
	if parent.has_meta("skip_default_kill_zone") and bool(parent.get_meta("skip_default_kill_zone")):
		var zones: Array = data.get("level_kill_zones", [])
		for zone_rect: Rect2 in zones:
			var kill_area := Area2D.new()
			kill_area.name = "Level1KillZone"
			kill_area.set_script(HAZARD_SCRIPT)
			kill_area.position = zone_rect.position + zone_rect.size * 0.5
			kill_area.collision_layer = 0
			kill_area.collision_mask = 1
			kill_area.add_child(_shape(zone_rect.size))
			parent.add_child(kill_area)
		return
	var default_area := Area2D.new()
	default_area.set_script(HAZARD_SCRIPT)
	default_area.position = Vector2(640, 830)
	default_area.collision_layer = 0
	default_area.collision_mask = 1
	default_area.add_child(_shape(Vector2(1400, 200)))
	parent.add_child(default_area)


static func _make_door(parent: Node, pos: Vector2, tint: Color = Color.WHITE, door_script: Script = DOOR_SCRIPT, _floor_top: float = FLOOR_TOP, door_size: Vector2 = Vector2(108.0, 144.0)) -> Area2D:
	var door: Area2D = Area2D.new()
	door.name = "Door"
	door.set_script(door_script)
	door.position = pos
	door.collision_layer = 0
	door.collision_mask = 1
	if door_script == CUSTOM_DOOR_SCRIPT:
		door.set("door_size", door_size)
		parent.add_child(door)
		return door
	var tex: Texture2D = COZY_DOOR_TEXTURE
	var target_height: float = 144.0
	var door_center_y: float = -target_height * 0.5
	if tex != null:
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = tex
		sprite.centered = true
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.flip_h = false
		sprite.flip_v = false
		var scale_x: float = 108.0 / float(tex.get_width())
		var scale_y: float = target_height / float(tex.get_height())
		sprite.scale = Vector2(scale_x, scale_y)
		sprite.position.y = door_center_y
		door.add_child(sprite)
	else:
		door_size = Vector2(38.0, target_height)
		var fallback: Polygon2D = _polygon(door_size, DOOR_COLOR)
		fallback.color = tint
		fallback.position.y = door_center_y
		door.add_child(fallback)
	var default_hitbox: CollisionShape2D = _shape(door_size)
	default_hitbox.position.y = door_center_y
	door.add_child(default_hitbox)
	parent.add_child(door)
	return door


static func _align_door_to_floor(door: Area2D, parent: Node2D, door_floor_top: float, floor_offset: float = 1.0) -> void:
	for child in door.get_children():
		var art := child as Sprite2D
		if art == null:
			continue
		var floor_global_y: float = parent.to_global(Vector2(0.0, door_floor_top)).y
		var visual_bottom: float = art.to_global(Vector2(0.0, art.get_rect().end.y)).y
		door.global_position.y += floor_global_y - visual_bottom - floor_offset
		return


static func _shape(size: Vector2) -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	cs.shape = rect
	return cs


static func _polygon(size: Vector2, color: Color) -> Polygon2D:
	var poly := Polygon2D.new()
	poly.polygon = _rect_points(size)
	poly.color = color
	return poly


static func _rect_points(size: Vector2) -> PackedVector2Array:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	return PackedVector2Array([Vector2(-hx, -hy), Vector2(hx, -hy), Vector2(hx, hy), Vector2(-hx, hy)])


static func _spike_points(w: float) -> PackedVector2Array:
	var n: int = max(1, int(w / 20.0))
	var seg: float = w / float(2 * n)
	var pts := PackedVector2Array()
	for k in range(2 * n + 1):
		var y: float = -40.0 if k % 2 == 1 else 0.0
		pts.append(Vector2(-w * 0.5 + seg * float(k), y))
	return pts
