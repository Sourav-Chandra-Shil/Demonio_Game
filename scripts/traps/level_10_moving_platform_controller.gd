class_name Level10MovingPlatformController
extends Node2D
## Level 10 controller: wide pit room with TWO hidden platforms.
## Platform 1 rises from starting floor, moves right, reverses once, falls at mid-pit.
## Platform 2 appears when Platform 1 falls, moves left with vertical oscillation,
## reverses, moves right toward exit, then falls before exit.
## Requires three precise jumps: onto P1, P1->P2, P2->exit floor.

const LevelData = preload("res://scripts/levels/level_10.gd")

const SCREEN_WIDTH := 1280.0
const SCREEN_HEIGHT := 720.0
const ROOM_RECT := Rect2(80.0, 180.0, 1120.0, 540.0)
const OUTER_COLOR := Color("#71899E")
const INNER_COLOR := Color("#DCEAF4")

const START_FLOOR_Y := 500.0

# Platform 1 constants
const P1_SIZE := Vector2(65.0, 48.0)
const P1_START_X := 320.0
const P1_HIDDEN_Y := START_FLOOR_Y + P1_SIZE.y * 0.5
const P1_RISE_DISTANCE := 48.0
const P1_RAISED_Y := P1_HIDDEN_Y - P1_RISE_DISTANCE
const P1_TRIGGER_X := 250.0
const P1_RISE_SPEED := 900.0
const P1_MOVE_SPEED := 221.0
const P1_REVERSE_TRIGGER_X := 680.0
const P1_REVERSE_DISTANCE := 80.0
const P1_REVERSE_TARGET_X := P1_REVERSE_TRIGGER_X - P1_REVERSE_DISTANCE
const P1_FALL_TRIGGER_X := 885.0
const P1_INITIAL_FALL_SPEED := 30.0
const P1_FALL_ACCEL := 700.0
const P1_FALL_LIMIT_Y := 800.0

# Platform 2 constants
const P2_SIZE := Vector2(52.0, 48.0)
const P2_HIDDEN_X := 1020.0
const P2_HIDDEN_Y := 410.0
const P2_REVEAL_TRIGGER_X := 885.0
const P2_MOVE_LEFT_SPEED := 180.0
const P2_MOVE_RIGHT_SPEED := 200.0
const P2_REVERSE_TRIGGER_X := 900.0
const P2_OSCILLATION_AMPLITUDE := 30.0
const P2_OSCILLATION_SPEED := 2.5
const P2_BASE_Y := 410.0
const P2_FALL_TRIGGER_X := 1080.0
const P2_INITIAL_FALL_SPEED := 30.0
const P2_FALL_ACCEL := 700.0
const P2_FALL_LIMIT_Y := 800.0

enum P1State {
	HIDDEN,
	RISING,
	MOVING_RIGHT_1,
	REVERSING_LEFT,
	MOVING_RIGHT_2,
	FALLING,
	FALLEN,
}

enum P2State {
	HIDDEN,
	ACTIVE_MOVING_LEFT,
	REVERSING_RIGHT,
	MOVING_RIGHT,
	FALLING,
	FALLEN,
}

var player: CharacterBody2D
var platform1: _MovingBlockBody
var platform2: _MovingBlockBody
var p1_state: P1State = P1State.HIDDEN
var p2_state: P2State = P2State.HIDDEN
var p1_has_reversed: bool = false
var p1_fall_speed: float = 0.0
var p2_fall_speed: float = 0.0
var p2_oscillation_time: float = 0.0
var initialized: bool = false


class _MovingBlockBody extends AnimatableBody2D:
	var block_size: Vector2 = Vector2(65.0, 48.0)
	var block_color: Color = Color("#71899E")
	var collision_shape: CollisionShape2D

	func _ready() -> void:
		sync_to_physics = true
		collision_shape = CollisionShape2D.new()
		collision_shape.name = "CollisionShape2D"
		var rect := RectangleShape2D.new()
		rect.size = block_size
		collision_shape.shape = rect
		collision_shape.disabled = true
		add_child(collision_shape)
		hide()
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(-block_size * 0.5, block_size), block_color)

	func set_size(size: Vector2) -> void:
		block_size = size
		if is_instance_valid(collision_shape) and is_instance_valid(collision_shape.shape):
			(collision_shape.shape as RectangleShape2D).size = size
		queue_redraw()


func setup(panda: CharacterBody2D, floor_layer: int) -> void:
	if initialized:
		return
	player = panda
	if is_instance_valid(player):
		player.set("air_friction_override", 0.0)
		player.platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_ADD_UPWARD_VELOCITY
	z_index = -10
	_create_floor_geometry(floor_layer)
	_create_platforms(floor_layer)
	initialized = true
	queue_redraw()


func _create_floor_geometry(floor_layer: int) -> void:
	for floor_rect: Rect2 in LevelData.FLOORS:
		var floor_body := StaticBody2D.new()
		floor_body.name = "Level10Floor_%02d" % get_child_count()
		floor_body.position = floor_rect.position + floor_rect.size * 0.5
		floor_body.collision_layer = floor_layer
		floor_body.collision_mask = 0
		var collision := CollisionShape2D.new()
		collision.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = floor_rect.size
		collision.shape = shape
		floor_body.add_child(collision)
		add_child(floor_body)


func _create_platforms(floor_layer: int) -> void:
	# Platform 1
	platform1 = _MovingBlockBody.new()
	platform1.name = "MovingPlatform1"
	platform1.call("set_size", P1_SIZE)
	platform1.block_color = OUTER_COLOR
	platform1.position = Vector2(P1_START_X, P1_HIDDEN_Y)
	platform1.collision_layer = floor_layer
	platform1.collision_mask = 0
	platform1.z_as_relative = false
	platform1.z_index = -1
	add_child(platform1)

	# Platform 2
	platform2 = _MovingBlockBody.new()
	platform2.name = "MovingPlatform2"
	platform2.call("set_size", P2_SIZE)
	platform2.block_color = OUTER_COLOR
	platform2.position = Vector2(P2_HIDDEN_X, P2_HIDDEN_Y)
	platform2.collision_layer = floor_layer
	platform2.collision_mask = 0
	platform2.z_as_relative = false
	platform2.z_index = -1
	add_child(platform2)


func _physics_process(delta: float) -> void:
	if not initialized or not is_instance_valid(platform1) or not is_instance_valid(platform2):
		return

	# Platform 1 state machine
	match p1_state:
		P1State.HIDDEN:
			if is_instance_valid(player) and not player.is_dead:
				var player_x: float = to_local(player.global_position).x
				if player_x >= P1_TRIGGER_X:
					_activate_platform1()

		P1State.RISING:
			var next_y: float = move_toward(platform1.position.y, P1_RAISED_Y, P1_RISE_SPEED * delta)
			platform1.position = Vector2(P1_START_X, next_y)
			if is_equal_approx(next_y, P1_RAISED_Y):
				p1_state = P1State.MOVING_RIGHT_1

		P1State.MOVING_RIGHT_1:
			var target_x: float = P1_REVERSE_TRIGGER_X
			var next_x: float = move_toward(platform1.position.x, target_x, P1_MOVE_SPEED * delta)
			platform1.position = Vector2(next_x, P1_RAISED_Y)
			if is_equal_approx(next_x, target_x):
				p1_has_reversed = true
				p1_state = P1State.REVERSING_LEFT

		P1State.REVERSING_LEFT:
			var next_x: float = move_toward(platform1.position.x, P1_REVERSE_TARGET_X, P1_MOVE_SPEED * delta)
			platform1.position = Vector2(next_x, P1_RAISED_Y)
			if is_equal_approx(next_x, P1_REVERSE_TARGET_X):
				p1_state = P1State.MOVING_RIGHT_2

		P1State.MOVING_RIGHT_2:
			var target_x: float = P1_FALL_TRIGGER_X
			var next_x: float = move_toward(platform1.position.x, target_x, P1_MOVE_SPEED * delta)
			platform1.position = Vector2(next_x, P1_RAISED_Y)
			if is_equal_approx(next_x, target_x):
				p1_fall_speed = P1_INITIAL_FALL_SPEED
				p1_state = P1State.FALLING
				# Reveal platform 2 when P1 starts falling
				_activate_platform2()

		P1State.FALLING:
			p1_fall_speed += P1_FALL_ACCEL * delta
			var next_y: float = minf(platform1.position.y + p1_fall_speed * delta, P1_FALL_LIMIT_Y)
			platform1.position = Vector2(P1_FALL_TRIGGER_X, next_y)
			if is_equal_approx(next_y, P1_FALL_LIMIT_Y):
				p1_state = P1State.FALLEN
				if is_instance_valid(platform1.collision_shape):
					platform1.collision_shape.disabled = true
				platform1.hide()

		P1State.FALLEN:
			pass

	# Platform 2 state machine
	match p2_state:
		P2State.HIDDEN:
			pass  # Activated by _activate_platform2()

		P2State.ACTIVE_MOVING_LEFT:
			p2_oscillation_time += delta
			var osc_y: float = P2_BASE_Y + sin(p2_oscillation_time * P2_OSCILLATION_SPEED) * P2_OSCILLATION_AMPLITUDE
			var next_x: float = maxf(platform2.position.x - P2_MOVE_LEFT_SPEED * delta, P2_REVERSE_TRIGGER_X)
			platform2.position = Vector2(next_x, osc_y)
			if is_equal_approx(next_x, P2_REVERSE_TRIGGER_X):
				p2_state = P2State.REVERSING_RIGHT

		P2State.REVERSING_RIGHT:
			p2_oscillation_time += delta
			var osc_y: float = P2_BASE_Y + sin(p2_oscillation_time * P2_OSCILLATION_SPEED) * P2_OSCILLATION_AMPLITUDE
			platform2.position = Vector2(P2_REVERSE_TRIGGER_X, osc_y)
			# Instant reverse - no interpolation, just state change
			p2_state = P2State.MOVING_RIGHT

		P2State.MOVING_RIGHT:
			p2_oscillation_time += delta
			var osc_y: float = P2_BASE_Y + sin(p2_oscillation_time * P2_OSCILLATION_SPEED) * P2_OSCILLATION_AMPLITUDE
			var target_x: float = P2_FALL_TRIGGER_X
			var next_x: float = minf(platform2.position.x + P2_MOVE_RIGHT_SPEED * delta, target_x)
			platform2.position = Vector2(next_x, osc_y)
			if is_equal_approx(next_x, target_x):
				p2_fall_speed = P2_INITIAL_FALL_SPEED
				p2_state = P2State.FALLING

		P2State.FALLING:
			p2_fall_speed += P2_FALL_ACCEL * delta
			var next_y: float = minf(platform2.position.y + p2_fall_speed * delta, P2_FALL_LIMIT_Y)
			platform2.position = Vector2(P2_FALL_TRIGGER_X, next_y)
			if is_equal_approx(next_y, P2_FALL_LIMIT_Y):
				p2_state = P2State.FALLEN
				if is_instance_valid(platform2.collision_shape):
					platform2.collision_shape.disabled = true
				platform2.hide()

		P2State.FALLEN:
			pass


func _activate_platform1() -> void:
	p1_state = P1State.RISING
	platform1.show()
	if is_instance_valid(platform1.collision_shape):
		platform1.collision_shape.disabled = false


func _activate_platform2() -> void:
	p2_state = P2State.ACTIVE_MOVING_LEFT
	p2_oscillation_time = 0.0
	platform2.show()
	if is_instance_valid(platform2.collision_shape):
		platform2.collision_shape.disabled = false
	# Position at hidden location, will start moving left immediately
	platform2.position = Vector2(P2_HIDDEN_X, P2_HIDDEN_Y)


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, SCREEN_WIDTH, SCREEN_HEIGHT), OUTER_COLOR)
	draw_rect(ROOM_RECT, INNER_COLOR)
	for floor_rect: Rect2 in LevelData.FLOORS:
		draw_rect(floor_rect, OUTER_COLOR)