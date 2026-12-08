class_name CeilingSurpriseController
extends Node2D
## Level 10 Trampoline Panic: spikes, bounce pads, and falling ceiling traps.

const PLAYER_MASK: int = 1
const FALL_SPEED: float = 720.0
const RETURN_SPEED: float = 520.0
const TARGET_Y: float = 485.0
const HOLD_TIME: float = 0.35
const BOUNCE_FORCE: float = -760.0
const PLATFORM_COLOR: Color = Color("#607B8A")
const PLATFORM_TOP: Color = Color("#C6D3DA")
const PLATFORM_DARK: Color = Color("#3E5460")
const TRAP_COLOR: Color = Color("#445D6A")
const TRAP_EDGE: Color = Color("#95AAB5")
const TRAP_WARNING: Color = Color("#62C5EF")
const PAD_BASE: Color = Color("#405965")
const PAD_COLOR: Color = Color("#65C7F0")
const PAD_LIGHT: Color = Color("#D6EEF7")
const SPIKE_COLOR: Color = Color("#405965")
const SPIKE_HIGHLIGHT: Color = Color("#B5C8D1")
const SPIKE_POSITIONS: Array[Vector2] = [Vector2(390.0, 545.0), Vector2(665.0, 545.0), Vector2(870.0, 545.0)]
const SPIKE_WIDTHS: Array[float] = [75.0, 88.0, 70.0]

var player: Player
var hint_label: Label
var geometry_nodes: Array[StaticBody2D] = []
var geometry_sizes: Array[Vector2] = []
var spike_nodes: Array[Area2D] = []
var pad_nodes: Array[Area2D] = []
var pad_compression: Array[float] = []
var traps: Array[Dictionary] = []
var final_triggered: bool = false
var _jump_event_seen: bool = false
var _trigger_area: Area2D
var _trigger_shape: CollisionShape2D


func _ready() -> void:
	_create_geometry(Vector2(640.0, 642.0), Vector2(1280.0, 155.0))
	for spike_index: int in range(SPIKE_POSITIONS.size()):
		_create_spike(spike_index)
	_create_pad(Vector2(280.0, 552.0))
	_create_pad(Vector2(555.0, 552.0))
	_create_pad(Vector2(790.0, 552.0))
	_create_final_trigger()
	_create_trap(Vector2(970.0, 195.0), 0.00)
	_create_trap(Vector2(1035.0, 165.0), 0.22)
	_create_trap(Vector2(1100.0, 185.0), 0.42)
	queue_redraw()


func _create_spike(spike_index: int) -> void:
	var spike: Area2D = Area2D.new()
	spike.name = "GroundSpike%d" % (spike_index + 1)
	spike.position = SPIKE_POSITIONS[spike_index]
	spike.collision_layer = 0
	spike.collision_mask = PLAYER_MASK
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(SPIKE_WIDTHS[spike_index], 30.0)
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.position.y = -5.0
	collision.shape = shape
	spike.add_child(collision)
	spike.body_entered.connect(_on_trap_body_entered)
	add_child(spike)
	spike_nodes.append(spike)


func _create_geometry(pos: Vector2, size: Vector2) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.position = pos
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	geometry_nodes.append(body)
	geometry_sizes.append(size)


func _create_pad(pos: Vector2) -> void:
	var pad: Area2D = Area2D.new()
	pad.position = pos
	pad.collision_layer = 0
	pad.collision_mask = PLAYER_MASK
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(46.0, 18.0)
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	pad.add_child(collision)
	pad.body_entered.connect(_on_pad_body_entered.bind(pad))
	add_child(pad)
	pad_nodes.append(pad)
	pad_compression.append(0.0)


func _on_pad_body_entered(body: Node2D, pad: Area2D) -> void:
	if body != player or player == null or player.is_dead:
		return
	if player.velocity.y < -30.0:
		return
	player.velocity.y = BOUNCE_FORCE
	var pad_index: int = pad_nodes.find(pad)
	if pad_index >= 0:
		pad_compression[pad_index] = 1.0
	if hint_label != null:
		hint_label.text = "BOING! Keep climbing!"
	_reset_hint()


func _reset_hint() -> void:
	await get_tree().create_timer(0.5, false).timeout
	if hint_label != null and is_instance_valid(hint_label) and player != null and not player.is_dead:
		hint_label.text = "Use the trampolines, avoid spikes, watch the ceiling!"


func _create_final_trigger() -> void:
	_trigger_area = Area2D.new()
	_trigger_area.position = Vector2(950.0, 500.0)
	_trigger_area.collision_layer = 0
	_trigger_area.collision_mask = PLAYER_MASK
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(70.0, 150.0)
	_trigger_shape = CollisionShape2D.new()
	_trigger_shape.shape = shape
	_trigger_area.add_child(_trigger_shape)
	_trigger_area.body_entered.connect(_on_final_trigger_body_entered)
	add_child(_trigger_area)


func _on_final_trigger_body_entered(body: Node2D) -> void:
	if body != player or final_triggered:
		return
	final_triggered = true
	if _trigger_area != null:
		_trigger_area.set_deferred("monitoring", false)
	if hint_label != null:
		hint_label.text = "LOOK UP! CEILING TRAPS!"
	_start_ceiling_traps()


func _start_ceiling_traps() -> void:
	if _jump_event_seen:
		return
	_jump_event_seen = true
	for trap_data: Dictionary in traps:
		trap_data["elapsed"] = 0.0


func _create_trap(pos: Vector2, delay: float) -> void:
	var trap: Area2D = Area2D.new()
	trap.position = pos
	trap.collision_layer = 0
	trap.collision_mask = PLAYER_MASK
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(48.0, 90.0)
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	collision.set_deferred("disabled", true)
	trap.add_child(collision)
	trap.body_entered.connect(_on_trap_body_entered)
	add_child(trap)
	traps.append({"node": trap, "collision": collision, "start_y": pos.y, "delay": delay, "elapsed": 0.0, "hold": 0.0, "state": 0})


func _on_trap_body_entered(body: Node2D) -> void:
	if body == player and player != null and not player.is_dead:
		player.die()


func _physics_process(delta: float) -> void:
	if final_triggered and _jump_event_seen:
		for trap_data: Dictionary in traps:
			var trap: Area2D = trap_data["node"] as Area2D
			if not is_instance_valid(trap):
				continue
			trap_data["elapsed"] = float(trap_data["elapsed"]) + delta
			var state: int = int(trap_data["state"])
			if state == 0 and float(trap_data["elapsed"]) >= float(trap_data["delay"]):
				trap_data["state"] = 1
				(trap_data["collision"] as CollisionShape2D).set_deferred("disabled", false)
			elif state == 1:
				trap.position.y = minf(trap.position.y + FALL_SPEED * delta, TARGET_Y)
				if trap.position.y >= TARGET_Y:
					trap_data["state"] = 2
			elif state == 2:
				trap_data["hold"] = float(trap_data["hold"]) + delta
				if float(trap_data["hold"]) >= HOLD_TIME:
					trap_data["state"] = 3
			elif state == 3:
				trap.position.y = maxf(trap.position.y - RETURN_SPEED * delta, float(trap_data["start_y"]))
				if trap.position.y <= float(trap_data["start_y"]):
					trap_data["state"] = 4
					(trap_data["collision"] as CollisionShape2D).set_deferred("disabled", true)
	for pad_index: int in range(pad_compression.size()):
		pad_compression[pad_index] = move_toward(pad_compression[pad_index], 0.0, delta * 5.0)
	queue_redraw()


func _draw() -> void:
	for spike_index: int in range(spike_nodes.size()):
		var spike_pos: Vector2 = spike_nodes[spike_index].position
		var spike_width: float = SPIKE_WIDTHS[spike_index]
		var tooth_count: int = 5
		var tooth_width: float = spike_width / float(tooth_count)
		for tooth_index: int in range(tooth_count):
			var left_x: float = spike_pos.x - spike_width * 0.5 + float(tooth_index) * tooth_width
			var points: PackedVector2Array = PackedVector2Array([Vector2(left_x, 565.0), Vector2(left_x + tooth_width * 0.5, 532.0), Vector2(left_x + tooth_width, 565.0)])
			draw_colored_polygon(points, SPIKE_COLOR)
			draw_line(Vector2(left_x + tooth_width * 0.5, 535.0), Vector2(left_x + tooth_width * 0.5, 546.0), SPIKE_HIGHLIGHT, 2.0)
	for geometry_index: int in range(geometry_nodes.size()):
		var size: Vector2 = geometry_sizes[geometry_index]
		var rect: Rect2 = Rect2(geometry_nodes[geometry_index].position - size * 0.5, size)
		draw_rect(rect, PLATFORM_COLOR)
		draw_rect(Rect2(rect.position, Vector2(size.x, 6.0)), PLATFORM_TOP)
		draw_rect(Rect2(Vector2(rect.position.x, rect.end.y - 5.0), Vector2(size.x, 5.0)), PLATFORM_DARK)
	for pad_index: int in range(pad_nodes.size()):
		var pos: Vector2 = pad_nodes[pad_index].position
		var compress: float = pad_compression[pad_index] * 4.0
		draw_rect(Rect2(pos + Vector2(-24.0, -6.0 + compress), Vector2(48.0, 12.0 - compress)), PAD_BASE)
		draw_rect(Rect2(pos + Vector2(-20.0, -10.0 + compress), Vector2(40.0, 7.0 - compress * 0.5)), PAD_COLOR)
		draw_rect(Rect2(pos + Vector2(-13.0, -9.0 + compress), Vector2(26.0, 2.0)), PAD_LIGHT)
	for trap_data: Dictionary in traps:
		var trap: Area2D = trap_data["node"] as Area2D
		if not is_instance_valid(trap) or int(trap_data["state"]) == 0:
			continue
		var rect: Rect2 = Rect2(trap.position + Vector2(-24.0, -45.0), Vector2(48.0, 90.0))
		draw_rect(rect, TRAP_COLOR)
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, 6.0)), TRAP_EDGE)
		draw_rect(Rect2(rect.position + Vector2(7.0, 14.0), Vector2(rect.size.x - 14.0, 5.0)), TRAP_WARNING)
		for spike_index: int in range(3):
			var left: float = rect.position.x + float(spike_index) * 16.0
			var points: PackedVector2Array = PackedVector2Array([Vector2(left, rect.end.y - 10.0), Vector2(left + 8.0, rect.end.y + 9.0), Vector2(left + 16.0, rect.end.y - 10.0)])
			draw_colored_polygon(points, TRAP_COLOR)
