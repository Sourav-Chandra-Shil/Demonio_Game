class_name TrampolineController
extends Node2D
## Level 9 trampoline pads and spike hazards.

const FLOOR_TOP: float = 570.0
const PLAYER_LAYER_MASK: int = 1
const BOUNCE_FORCE: float = -760.0
const SPIKE_COLOR: Color = Color("#435965")
const SPIKE_LIGHT: Color = Color("#AFC1CA")
const TRAMPOLINE_BASE: Color = Color("#3F5967")
const TRAMPOLINE_PAD: Color = Color("#70C9EF")
const TRAMPOLINE_LIGHT: Color = Color("#D5EDF7")

var player: Player
var hint_label: Label
var spike_positions: Array[Vector2] = [Vector2(310.0, FLOOR_TOP), Vector2(545.0, FLOOR_TOP), Vector2(790.0, FLOOR_TOP), Vector2(990.0, FLOOR_TOP)]
var spike_widths: Array[float] = [72.0, 82.0, 92.0, 65.0]
var spike_counts: Array[int] = [4, 5, 5, 4]
var trampoline_positions: Array[Vector2] = [Vector2(220.0, FLOOR_TOP - 8.0), Vector2(455.0, FLOOR_TOP - 8.0), Vector2(690.0, FLOOR_TOP - 8.0), Vector2(915.0, FLOOR_TOP - 8.0)]
var trampoline_nodes: Array[Area2D] = []
var trampoline_bounce_amounts: Array[float] = []
var _message_serial: int = 0


func _ready() -> void:
	for spike_index: int in range(spike_positions.size()):
		_create_spike(spike_index)
	for trampoline_index: int in range(trampoline_positions.size()):
		_create_trampoline(trampoline_index)
	queue_redraw()


func _create_spike(spike_index: int) -> void:
	var spike: Area2D = Area2D.new()
	spike.name = "SpikeCluster%d" % (spike_index + 1)
	spike.position = spike_positions[spike_index]
	spike.collision_layer = 0
	spike.collision_mask = PLAYER_LAYER_MASK
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(spike_widths[spike_index], 34.0)
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.position.y = -12.0
	collision.shape = shape
	spike.add_child(collision)
	spike.body_entered.connect(_on_spike_body_entered)
	add_child(spike)


func _create_trampoline(trampoline_index: int) -> void:
	var trampoline: Area2D = Area2D.new()
	trampoline.name = "Trampoline%d" % (trampoline_index + 1)
	trampoline.position = trampoline_positions[trampoline_index]
	trampoline.collision_layer = 0
	trampoline.collision_mask = PLAYER_LAYER_MASK
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(48.0, 22.0)
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.position.y = -7.0
	collision.shape = shape
	trampoline.add_child(collision)
	trampoline.body_entered.connect(_on_trampoline_body_entered.bind(trampoline_index))
	add_child(trampoline)
	trampoline_nodes.append(trampoline)
	trampoline_bounce_amounts.append(0.0)


func _on_spike_body_entered(body: Node2D) -> void:
	if body == player and is_instance_valid(player) and not player.is_dead:
		player.die()


func _on_trampoline_body_entered(body: Node2D, trampoline_index: int) -> void:
	if body != player or not is_instance_valid(player) or player.is_dead:
		return
	if player.velocity.y < 0.0:
		return
	player.velocity.y = BOUNCE_FORCE
	trampoline_bounce_amounts[trampoline_index] = 1.0
	_message_serial += 1
	var serial: int = _message_serial
	if hint_label != null:
		hint_label.text = "BOING! Use the trampolines!"
	_reset_bounce_message(serial)


func _reset_bounce_message(serial: int) -> void:
	await get_tree().create_timer(0.35, false).timeout
	if serial == _message_serial and hint_label != null and is_instance_valid(hint_label):
		hint_label.text = "Bounce over the spikes and reach the door!"


func _process(delta: float) -> void:
	for trampoline_index: int in range(trampoline_bounce_amounts.size()):
		trampoline_bounce_amounts[trampoline_index] = move_toward(trampoline_bounce_amounts[trampoline_index], 0.0, delta * 6.0)
	queue_redraw()


func _draw() -> void:
	for spike_index: int in range(spike_positions.size()):
		var width: float = spike_widths[spike_index]
		var count: int = spike_counts[spike_index]
		var tooth_width: float = width / float(count)
		var spike_x: float = spike_positions[spike_index].x
		for tooth_index: int in range(count):
			var left: float = spike_x - width * 0.5 + float(tooth_index) * tooth_width
			var points: PackedVector2Array = PackedVector2Array([
				Vector2(left, FLOOR_TOP),
				Vector2(left + tooth_width * 0.5, FLOOR_TOP - 28.0),
				Vector2(left + tooth_width, FLOOR_TOP)
			])
			draw_colored_polygon(points, SPIKE_COLOR)
			draw_line(Vector2(left + tooth_width * 0.5, FLOOR_TOP - 25.0), Vector2(left + tooth_width * 0.5, FLOOR_TOP - 18.0), SPIKE_LIGHT, 2.0)
	for trampoline_index: int in range(trampoline_nodes.size()):
		var pos: Vector2 = trampoline_nodes[trampoline_index].position
		var compress: float = trampoline_bounce_amounts[trampoline_index] * 5.0
		draw_rect(Rect2(pos + Vector2(-26.0, -8.0 + compress), Vector2(52.0, 16.0 - compress)), TRAMPOLINE_BASE)
		draw_rect(Rect2(pos + Vector2(-22.0, -13.0 + compress), Vector2(44.0, 8.0 - compress * 0.5)), TRAMPOLINE_PAD)
		draw_rect(Rect2(pos + Vector2(-15.0, -11.0 + compress), Vector2(30.0, 2.0)), TRAMPOLINE_LIGHT)
		draw_line(pos + Vector2(-14.0, -4.0 + compress), pos + Vector2(-8.0, 6.0), TRAMPOLINE_LIGHT, 2.0)
		draw_line(pos + Vector2(8.0, -4.0 + compress), pos + Vector2(14.0, 6.0), TRAMPOLINE_LIGHT, 2.0)
