class_name MovingThirdSpikeController
extends Node2D
## Level 7 spike clusters; the third cluster charges left when approached.

var floor_top: float = 560.0
const SPIKE_COLOR: Color = Color("#435B68")
const SPIKE_TOP_COLOR: Color = Color("#AFC0C9")
const SPIKE_GLOW: Color = Color("#66C5EE")
const THIRD_TRAP_SPEED: float = 270.0
const PLAYER_LAYER_MASK: int = 1
const TRIGGER_X: float = 760.0
const STOP_X: float = 430.0

var player: Player
var spike_nodes: Array[Area2D] = []
var spike_positions: Array[Vector2] = [Vector2(390.0, 540.0), Vector2(625.0, 540.0), Vector2(860.0, 540.0)]
var spike_widths: Array[float] = [70.0, 70.0, 78.0]
var third_spike_active: bool = false
var _trigger: Area2D


func _ready() -> void:
	for spike_index: int in range(spike_positions.size()):
		var spike: Area2D = _create_spike_cluster(spike_index)
		spike_nodes.append(spike)
		add_child(spike)
	_create_trigger()
	queue_redraw()


func _create_spike_cluster(spike_index: int) -> Area2D:
	var spike: Area2D = Area2D.new()
	spike.name = "MovingSpike" if spike_index == 2 else "StationarySpike%d" % (spike_index + 1)
	spike.position = spike_positions[spike_index]
	spike.collision_layer = 0
	spike.collision_mask = PLAYER_LAYER_MASK
	spike.monitoring = true
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(spike_widths[spike_index], 38.0)
	collision.shape = shape
	collision.position.y = -5.0
	spike.add_child(collision)
	spike.body_entered.connect(_on_spike_body_entered)
	return spike


func _create_trigger() -> void:
	_trigger = Area2D.new()
	_trigger.name = "ThirdSpikeTrigger"
	_trigger.position = Vector2(TRIGGER_X, 500.0)
	_trigger.collision_layer = 0
	_trigger.collision_mask = PLAYER_LAYER_MASK
	_trigger.monitoring = true
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(55.0, 150.0)
	collision.shape = shape
	_trigger.add_child(collision)
	_trigger.body_entered.connect(_on_trigger_body_entered)
	add_child(_trigger)


func _on_spike_body_entered(body: Node2D) -> void:
	if body == player and is_instance_valid(player) and not player.is_dead:
		player.die()


func _on_trigger_body_entered(body: Node2D) -> void:
	if body != player or third_spike_active:
		return
	third_spike_active = true
	var hint_label: Label = get_tree().current_scene.get_node_or_null("HUD/HintLabel") as Label
	if hint_label != null:
		hint_label.text = "WATCH OUT! THE THIRD SPIKE MOVES!"


func _physics_process(delta: float) -> void:
	if third_spike_active and spike_nodes.size() >= 3:
		var moving_spike: Area2D = spike_nodes[2]
		moving_spike.position.x -= THIRD_TRAP_SPEED * delta
		if moving_spike.position.x <= STOP_X:
			moving_spike.position.x = STOP_X
			third_spike_active = false
		queue_redraw()


func _draw() -> void:
	for spike_index: int in range(spike_nodes.size()):
		var spike: Area2D = spike_nodes[spike_index]
		var width: float = spike_widths[spike_index]
		var triangle_width: float = width / 4.0
		for triangle_index: int in range(4):
			var left_x: float = spike.position.x - width * 0.5 + float(triangle_index) * triangle_width
			var points: PackedVector2Array = PackedVector2Array([
				Vector2(left_x, floor_top),
				Vector2(left_x + triangle_width * 0.5, floor_top - 30.0),
				Vector2(left_x + triangle_width, floor_top)
			])
			draw_colored_polygon(points, SPIKE_COLOR)
			draw_line(Vector2(left_x + triangle_width * 0.5, floor_top - 27.0), Vector2(left_x + triangle_width * 0.5, floor_top - 20.0), SPIKE_TOP_COLOR, 2.0)
	if third_spike_active and spike_nodes.size() >= 3:
		var third_x: float = spike_nodes[2].position.x
		draw_line(Vector2(third_x - spike_widths[2] * 0.5, floor_top + 4.0), Vector2(third_x + spike_widths[2] * 0.5, floor_top + 4.0), SPIKE_GLOW, 5.0)
