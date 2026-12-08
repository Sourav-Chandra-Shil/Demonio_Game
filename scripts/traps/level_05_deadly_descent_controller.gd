class_name Level05DeadlyDescentController
extends Node2D
## Level 5 room, moving spike, and landing-triggered hidden floor.

const SCREEN_WIDTH := 1280.0
const SCREEN_HEIGHT := 720.0
const ROOM_LEFT := 230.0
const ROOM_RIGHT := 1000.0
const FLOOR_Y := 475.0
const FLOOR_DEPTH := SCREEN_HEIGHT - FLOOR_Y

const OUTER_COLOR := Color("#71899E")
const INNER_COLOR := Color("#DCEAF4")
const SPIKE_COLOR := Color("#344D63")
const SPIKE_HIGHLIGHT := Color("#AFC0C9")

const MOVING_SPIKE_START_X := 580.0
const MOVING_SPIKE_MOVE_DISTANCE := 85.0
const MOVING_SPIKE_TARGET_X := MOVING_SPIKE_START_X - MOVING_SPIKE_MOVE_DISTANCE
const MOVING_SPIKE_TRIGGER_DISTANCE := 100.0
const MOVING_SPIKE_SPEED := 1500.0
const MOVING_SPIKE_WIDTH := 72.0
const STATIONARY_SPIKE_X := 825.0
const STATIONARY_SPIKE_WIDTH := 72.0
const SPIKE_HEIGHT := 30.0
const SPIKE_COUNT := 4
const LOWER_LANDING_Y := FLOOR_Y - 65.0

var player: CharacterBody2D
var panda_descended: bool = false
var spike_activated: bool = false
var initialized: bool = false

var _spike_areas: Array[Area2D] = []


func setup(panda: CharacterBody2D) -> void:
	if initialized:
		return
	player = panda
	z_index = -10
	_create_floor(660.0, 850.0, 280.0, 328.0, "UpperStartFloor")
	_create_floor(ROOM_LEFT, ROOM_RIGHT, FLOOR_Y, SCREEN_HEIGHT, "LowerFloor")
	_create_spike_cluster(STATIONARY_SPIKE_X, STATIONARY_SPIKE_WIDTH, "StationarySpike")
	_create_spike_cluster(MOVING_SPIKE_START_X, MOVING_SPIKE_WIDTH, "MovingSpike")
	initialized = true
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not initialized or not is_instance_valid(player) or bool(player.get("is_dead")):
		return

	if not panda_descended and player.is_on_floor() \
	and player.global_position.y >= LOWER_LANDING_Y:
		panda_descended = true

	if panda_descended and not spike_activated \
	and player.global_position.x >= MOVING_SPIKE_START_X \
	and player.global_position.x - MOVING_SPIKE_START_X <= MOVING_SPIKE_TRIGGER_DISTANCE:
		spike_activated = true

	if spike_activated:
		var moving_spike: Area2D = _spike_areas[1]
		var next_x: float = move_toward(
			moving_spike.position.x,
			MOVING_SPIKE_TARGET_X,
			MOVING_SPIKE_SPEED * delta
		)
		if not is_equal_approx(next_x, moving_spike.position.x):
			moving_spike.position.x = next_x
			queue_redraw()


func _create_floor(
	left_x: float,
	right_x: float,
	top_y: float,
	bottom_y: float,
	floor_name: String
) -> StaticBody2D:
	var floor_body := StaticBody2D.new()
	floor_body.name = floor_name
	floor_body.position = Vector2(
		(left_x + right_x) * 0.5,
		(top_y + bottom_y) * 0.5
	)
	floor_body.collision_layer = 1
	floor_body.collision_mask = 0
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(right_x - left_x, bottom_y - top_y)
	collision.shape = rectangle
	floor_body.add_child(collision)
	add_child(floor_body)
	return floor_body


func _create_spike_cluster(center_x: float, width: float, spike_name: String) -> void:
	var spike := Area2D.new()
	spike.name = spike_name
	spike.position = Vector2(center_x, FLOOR_Y)
	spike.collision_layer = 0
	spike.collision_mask = 1
	spike.monitoring = true
	spike.body_entered.connect(_on_spike_body_entered)
	var triangle_width: float = width / float(SPIKE_COUNT)
	for index in range(SPIKE_COUNT):
		var left_x: float = -width * 0.5 + float(index) * triangle_width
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
	_spike_areas.append(spike)


func _on_spike_body_entered(body: Node2D) -> void:
	if body == player and is_instance_valid(player) and not bool(player.get("is_dead")):
		player.call("die")


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, SCREEN_WIDTH, SCREEN_HEIGHT), OUTER_COLOR)
	draw_rect(Rect2(660.0, 185.0, 340.0, 95.0), INNER_COLOR)
	draw_rect(Rect2(850.0, 280.0, 150.0, 195.0), INNER_COLOR)
	draw_rect(Rect2(230.0, 328.0, 770.0, 147.0), INNER_COLOR)

	_draw_floor(660.0, 850.0, 280.0, 328.0)
	_draw_floor(ROOM_LEFT, ROOM_RIGHT, FLOOR_Y, SCREEN_HEIGHT)
	_draw_spikes()


func _draw_floor(left_x: float, right_x: float, top_y: float, bottom_y: float) -> void:
	draw_rect(Rect2(left_x, top_y, right_x - left_x, bottom_y - top_y), OUTER_COLOR)
	draw_rect(Rect2(left_x, top_y, right_x - left_x, 4.0), INNER_COLOR)


func _draw_spikes() -> void:
	for spike: Area2D in _spike_areas:
		var width: float = STATIONARY_SPIKE_WIDTH if spike.name == "StationarySpike" else MOVING_SPIKE_WIDTH
		var triangle_width: float = width / float(SPIKE_COUNT)
		for index in range(SPIKE_COUNT):
			var left_x: float = spike.position.x - width * 0.5 + float(index) * triangle_width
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