class_name Level07WrongWayController
extends Node2D

const SCREEN_WIDTH := 1280.0
const SCREEN_HEIGHT := 720.0
const FLOOR_Y := 570.0
const OUTER_COLOR := Color("#71899E")
const INNER_COLOR := Color("#DCEAF4")
const SPIKE_COLOR := Color("#344D63")
const SPIKE_HIGHLIGHT := Color("#AFC0C9")

const PILLAR_LEFT := 580.0
const PILLAR_RIGHT := 650.0
const FIRST_SPIKE_X := 680.0
const FIRST_SPIKE_WIDTH := 60.0
const FIRST_PATROL_MIN_X := 480.0
const FIRST_PATROL_MAX_X := 680.0
const FIRST_SPIKE_SPEED := 350.0
const SECOND_SPIKE_X := 940.0
const SECOND_SPIKE_WIDTH := 50.0
const SECOND_PATROL_MIN_X := 740.0
const SECOND_PATROL_MAX_X := 940.0
const SECOND_SPIKE_SPEED := 400.0
const SPIKE_HEIGHT := 34.0
const SPIKE_COUNT := 4
const PLAYER_HALF_WIDTH := 11.0
const HAZARD_SCRIPT := preload("res://scripts/hazard.gd")

var player: CharacterBody2D
var direction_selected: bool = false
var selected_right: bool = false
var traps_activated: bool = false
var first_spike_direction: float = -1.0
var second_spike_direction: float = -1.0

var first_spike: Area2D
var second_spike: Area2D
var _initialized: bool = false


func setup(panda: CharacterBody2D) -> void:
	if _initialized:
		return
	player = panda
	z_index = -10
	_create_floor(Rect2(110.0, 570.0, 990.0, 150.0), "BottomFloor")
	_create_floor(Rect2(430.0, 105.0, 50.0, 295.0), "LeftDivider")
	_create_floor(Rect2(580.0, 155.0, 70.0, 245.0), "StartingPillar")
	_create_floor(Rect2(780.0, 105.0, 55.0, 295.0), "RightDivider")
	first_spike = _create_spike(FIRST_SPIKE_X, FIRST_SPIKE_WIDTH, "FirstMovingSpike", true)
	second_spike = _create_spike(SECOND_SPIKE_X, SECOND_SPIKE_WIDTH, "SecondPatrolSpike", false)
	_initialized = true
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not _initialized or not is_instance_valid(player) or bool(player.get("is_dead")):
		return
	if not player.is_physics_processing():
		return

	var player_position: Vector2 = to_local(player.global_position)
	if not traps_activated:
		var horizontal_input: float = Input.get_axis("move_left", "move_right")
		var jumped_from_pillar: bool = Input.is_action_just_pressed("jump") and player.is_on_floor()
		var moving_left: bool = player_position.x < PILLAR_LEFT or (jumped_from_pillar and horizontal_input < -0.01)
		var moving_right: bool = player_position.x > PILLAR_RIGHT or (jumped_from_pillar and horizontal_input > 0.01)
		if jumped_from_pillar and not moving_left and not moving_right:
			moving_right = true if player.get("facing") >= 0 else false
			moving_left = not moving_right
		if moving_left or moving_right:
			_activate_traps(moving_right)

	if traps_activated:
		first_spike_direction = patrol_spike(
			first_spike,
			first_spike_direction,
			FIRST_SPIKE_SPEED,
			FIRST_PATROL_MIN_X,
			FIRST_PATROL_MAX_X,
			delta
		)
		second_spike_direction = patrol_spike(
			second_spike,
			second_spike_direction,
			SECOND_SPIKE_SPEED,
			SECOND_PATROL_MIN_X,
			SECOND_PATROL_MAX_X,
			delta
		)
		queue_redraw()


func _activate_traps(chose_right: bool) -> void:
	direction_selected = true
	selected_right = chose_right
	traps_activated = true
	second_spike.visible = true
	second_spike.monitoring = true
	for child: Node in second_spike.get_children():
		var collision := child as CollisionShape2D
		if collision != null:
			collision.set_deferred("disabled", false)
	queue_redraw()


func patrol_spike(
	spike: Node2D,
	direction: float,
	speed: float,
	min_x: float,
	max_x: float,
	delta: float
) -> float:
	spike.position.x += direction * speed * delta
	if spike.position.x <= min_x:
		spike.position.x = min_x
		direction = 1.0
	elif spike.position.x >= max_x:
		spike.position.x = max_x
		direction = -1.0
	return direction


func _create_floor(rect: Rect2, floor_name: String) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.name = floor_name
	body.position = rect.position + rect.size * 0.5
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return body


func _create_spike(center_x: float, width: float, spike_name: String, initially_visible: bool) -> Area2D:
	var spike := Area2D.new()
	spike.name = spike_name
	spike.position = Vector2(center_x, FLOOR_Y)
	spike.collision_layer = 0
	spike.collision_mask = 1
	spike.monitoring = initially_visible
	spike.visible = initially_visible
	spike.set_script(HAZARD_SCRIPT)
	var triangle_width: float = width / float(SPIKE_COUNT)
	for index in range(SPIKE_COUNT):
		var collision := CollisionShape2D.new()
		var triangle := ConvexPolygonShape2D.new()
		var left_x: float = -width * 0.5 + float(index) * triangle_width
		triangle.points = PackedVector2Array([
			Vector2(left_x, 1.0),
			Vector2(left_x + triangle_width * 0.5, -SPIKE_HEIGHT),
			Vector2(left_x + triangle_width, 1.0),
		])
		collision.shape = triangle
		collision.disabled = not initially_visible
		spike.add_child(collision)
	add_child(spike)
	return spike


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, SCREEN_WIDTH, SCREEN_HEIGHT), OUTER_COLOR)
	draw_rect(Rect2(110.0, 105.0, 320.0, 465.0), INNER_COLOR)
	draw_rect(Rect2(480.0, 105.0, 300.0, 465.0), INNER_COLOR)
	draw_rect(Rect2(110.0, 400.0, 725.0, 170.0), INNER_COLOR)
	draw_rect(Rect2(835.0, 400.0, 265.0, 170.0), INNER_COLOR)
	draw_rect(Rect2(110.0, FLOOR_Y, 990.0, SCREEN_HEIGHT - FLOOR_Y), OUTER_COLOR)
	draw_rect(Rect2(110.0, FLOOR_Y, 990.0, 4.0), INNER_COLOR)
	draw_rect(Rect2(430.0, 105.0, 50.0, 295.0), OUTER_COLOR)
	draw_rect(Rect2(580.0, 155.0, 70.0, 245.0), OUTER_COLOR)
	draw_rect(Rect2(780.0, 105.0, 55.0, 295.0), OUTER_COLOR)
	_draw_spike(first_spike, FIRST_SPIKE_WIDTH)
	if traps_activated:
		_draw_spike(second_spike, SECOND_SPIKE_WIDTH)


func _draw_spike(spike: Area2D, width: float) -> void:
	if not is_instance_valid(spike) or not spike.visible:
		return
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
			Vector2(left_x + triangle_width * 0.5, FLOOR_Y - 20.0),
			SPIKE_HIGHLIGHT,
			1.5
		)