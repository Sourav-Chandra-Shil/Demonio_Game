class_name Level06MovingSpikesController
extends Node2D

signal hidden_gap_open_requested

const SCREEN_WIDTH := 1280.0
const SCREEN_HEIGHT := 720.0
const ROOM_RECT := Rect2(90.0, 250.0, 1100.0, 180.0)
const FLOOR_Y := 430.0
const ROOM_LEFT := 90.0
const ROOM_RIGHT := 1190.0

const OUTER_COLOR := Color("#71899E")
const INNER_COLOR := Color("#DCEAF4")
const SPIKE_COLOR := Color("#344D63")
const SPIKE_HIGHLIGHT := Color("#AFC0C9")

const FIRST_SPIKE_X := 355.0
const FIRST_TRIGGER_X := 250.0
const FIRST_MOVE_DISTANCE := 65.0
const SECOND_SPIKE_X := 640.0
const THIRD_SPIKE_X := 900.0
const THIRD_TRIGGER_X := 810.0
const THIRD_MOVE_DISTANCE := 70.0
const SPIKE_MOVE_SPEED := 1200.0
const GAP_LEFT := 465.0
const GAP_WIDTH := 80.0
const GAP_TRIGGER_X := 410.0
const SPIKE_WIDTH := 70.0
const SPIKE_HEIGHT := 34.0
const SPIKE_COUNT := 4

var first_activated: bool = false
var first_passed: bool = false
var third_activated: bool = false
var gap_open: bool = false

var player: CharacterBody2D
var first_spike: Area2D
var third_spike: Area2D
var _hidden_floor_collision: CollisionShape2D
var _spikes: Array[Area2D] = []
var _initialized: bool = false


func setup(panda: CharacterBody2D) -> void:
	if _initialized:
		return
	player = panda
	z_index = -10
	hidden_gap_open_requested.connect(_remove_hidden_floor_collision)
	_create_floor(ROOM_LEFT, GAP_LEFT, "LowerLeftFloor")
	_create_floor(GAP_LEFT, GAP_LEFT + GAP_WIDTH, "HiddenFloor")
	_hidden_floor_collision = get_node("HiddenFloor/CollisionShape2D") as CollisionShape2D
	_create_floor(GAP_LEFT + GAP_WIDTH, ROOM_RIGHT, "LowerRightFloor")
	_create_spike(FIRST_SPIKE_X, "FirstMovingSpike")
	_create_spike(SECOND_SPIKE_X, "StationaryMiddleSpike")
	_create_spike(THIRD_SPIKE_X, "ThirdMovingSpike")
	first_spike = _spikes[0]
	third_spike = _spikes[2]
	_initialized = true
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not _initialized or not is_instance_valid(player) or bool(player.get("is_dead")):
		return
	if not is_instance_valid(first_spike) or not is_instance_valid(third_spike):
		return

	var player_x: float = to_local(player.global_position).x
	var changed: bool = false

	if not first_activated and player_x >= FIRST_TRIGGER_X:
		first_activated = true
	if first_activated:
		changed = move_spike(first_spike, FIRST_SPIKE_X - FIRST_MOVE_DISTANCE, delta) or changed

	if first_activated and not first_passed and player_x >= GAP_TRIGGER_X:
		first_passed = true
	if first_passed and not gap_open:
		gap_open = true
		hidden_gap_open_requested.emit()
		changed = true

	if not third_activated and player_x >= THIRD_TRIGGER_X:
		third_activated = true
	if third_activated:
		changed = move_spike(third_spike, THIRD_SPIKE_X + THIRD_MOVE_DISTANCE, delta) or changed

	if changed:
		queue_redraw()


func move_spike(spike: Node2D, target_x: float, delta: float) -> bool:
	var local_position: Vector2 = to_local(spike.global_position)
	var next_x: float = move_toward(local_position.x, target_x, SPIKE_MOVE_SPEED * delta)
	if is_equal_approx(next_x, local_position.x):
		return false
	local_position.x = next_x
	spike.global_position = to_global(local_position)
	return true


func _create_floor(left_x: float, right_x: float, floor_name: String) -> StaticBody2D:
	var floor_body := StaticBody2D.new()
	floor_body.name = floor_name
	floor_body.position = Vector2((left_x + right_x) * 0.5, (FLOOR_Y + SCREEN_HEIGHT) * 0.5)
	floor_body.collision_layer = 1
	floor_body.collision_mask = 0
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(right_x - left_x, SCREEN_HEIGHT - FLOOR_Y)
	collision.shape = shape
	floor_body.add_child(collision)
	add_child(floor_body)
	return floor_body


func _create_spike(center_x: float, spike_name: String) -> void:
	var spike := Area2D.new()
	spike.name = spike_name
	spike.position = Vector2(center_x, FLOOR_Y)
	spike.collision_layer = 0
	spike.collision_mask = 1
	spike.monitoring = true
	spike.body_entered.connect(_on_spike_body_entered)
	var triangle_width: float = SPIKE_WIDTH / float(SPIKE_COUNT)
	for index in range(SPIKE_COUNT):
		var left_x: float = -SPIKE_WIDTH * 0.5 + float(index) * triangle_width
		var collision := CollisionShape2D.new()
		var triangle := ConvexPolygonShape2D.new()
		triangle.points = PackedVector2Array([
			Vector2(left_x, 0.0),
			Vector2(left_x + triangle_width * 0.5, -SPIKE_HEIGHT),
			Vector2(left_x + triangle_width, 0.0),
		])
		collision.shape = triangle
		spike.add_child(collision)
	add_child(spike)
	_spikes.append(spike)


func _on_spike_body_entered(body: Node2D) -> void:
	if body == player and is_instance_valid(player) and not bool(player.get("is_dead")):
		player.call("die")


func _remove_hidden_floor_collision() -> void:
	if is_instance_valid(_hidden_floor_collision):
		_hidden_floor_collision.set_deferred("disabled", true)


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, SCREEN_WIDTH, SCREEN_HEIGHT), OUTER_COLOR)
	draw_rect(ROOM_RECT, INNER_COLOR)
	_draw_floor(ROOM_LEFT, GAP_LEFT)
	if not gap_open:
		_draw_floor(GAP_LEFT, GAP_LEFT + GAP_WIDTH)
	else:
		draw_rect(Rect2(GAP_LEFT, FLOOR_Y, GAP_WIDTH, SCREEN_HEIGHT - FLOOR_Y), INNER_COLOR)
	_draw_floor(GAP_LEFT + GAP_WIDTH, ROOM_RIGHT)
	_draw_spikes()


func _draw_floor(left_x: float, right_x: float) -> void:
	draw_rect(Rect2(left_x, FLOOR_Y, right_x - left_x, SCREEN_HEIGHT - FLOOR_Y), OUTER_COLOR)
	draw_rect(Rect2(left_x, FLOOR_Y, right_x - left_x, 4.0), INNER_COLOR)


func _draw_spikes() -> void:
	for spike: Area2D in _spikes:
		var triangle_width: float = SPIKE_WIDTH / float(SPIKE_COUNT)
		for index in range(SPIKE_COUNT):
			var left_x: float = spike.position.x - SPIKE_WIDTH * 0.5 + float(index) * triangle_width
			var points := PackedVector2Array([
				Vector2(left_x, FLOOR_Y),
				Vector2(left_x + triangle_width * 0.5, FLOOR_Y - SPIKE_HEIGHT),
				Vector2(left_x + triangle_width, FLOOR_Y),
			])
			draw_colored_polygon(points, SPIKE_COLOR)
			draw_line(
				Vector2(left_x + triangle_width * 0.5, FLOOR_Y - SPIKE_HEIGHT + 3.0),
				Vector2(left_x + triangle_width * 0.5, FLOOR_Y - SPIKE_HEIGHT + 11.0),
				SPIKE_HIGHLIGHT,
				1.5
			)