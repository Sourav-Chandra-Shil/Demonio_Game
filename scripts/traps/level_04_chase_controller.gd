class_name Level04ChaseController
extends Node2D

const SCREEN_WIDTH := 1280.0
const SCREEN_HEIGHT := 720.0

const ROOM_LEFT := 135.0
const ROOM_RIGHT := 1145.0
const ROOM_TOP := 235.0
const FLOOR_Y := 478.0
const SPAWN_X := 220.0

const INITIAL_CHASE_X := 175.0
const CHASE_START_DISTANCE := 2.0
const CHASE_SPEED_MULTIPLIER := 0.98
const FRONT_GAP_LEFT := 900.0
const FRONT_GAP_WIDTH := 75.0
const FRONT_GAP_RIGHT := FRONT_GAP_LEFT + FRONT_GAP_WIDTH
const FRONT_TRIGGER_X := 840.0

const OUTER_COLOR := Color("#71899E")
const INNER_COLOR := Color("#DCEAF4")

@export var chase_speed: float = 350.0

var chase_x: float = INITIAL_CHASE_X
var chase_started: bool = false
var front_trap_open: bool = false

var player: CharacterBody2D
var main_floor: StaticBody2D
var main_collision: CollisionShape2D
var safe_floor: StaticBody2D
var safe_collision: CollisionShape2D
var initialized: bool = false


func setup(
	panda: CharacterBody2D,
	player_run_speed: float,
	floor_layer: int = 1,
	floor_mask: int = 0
) -> void:
	if initialized:
		return

	player = panda
	chase_speed = player_run_speed * CHASE_SPEED_MULTIPLIER
	chase_x = INITIAL_CHASE_X
	chase_started = false
	front_trap_open = false
	z_index = -10

	main_floor = StaticBody2D.new()
	main_floor.name = "ChasingFloor"
	main_floor.collision_layer = floor_layer
	main_floor.collision_mask = floor_mask
	main_collision = CollisionShape2D.new()
	main_collision.shape = RectangleShape2D.new()
	main_floor.add_child(main_collision)
	add_child(main_floor)

	safe_floor = StaticBody2D.new()
	safe_floor.name = "ExitSafeFloor"
	safe_floor.collision_layer = floor_layer
	safe_floor.collision_mask = floor_mask
	safe_collision = CollisionShape2D.new()
	safe_collision.shape = RectangleShape2D.new()
	safe_floor.add_child(safe_collision)
	add_child(safe_floor)

	initialized = true
	update_floor_collision()
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not initialized or not is_instance_valid(player):
		return
	if bool(player.get("is_dead")):
		return

	var player_x: float = to_local(player.global_position).x
	var changed: bool = false

	if not chase_started and absf(player_x - SPAWN_X) >= CHASE_START_DISTANCE:
		chase_started = true

	if chase_started:
		var next_x: float = minf(chase_x + chase_speed * delta, FRONT_GAP_LEFT)
		if not is_equal_approx(next_x, chase_x):
			chase_x = next_x
			changed = true

	if not front_trap_open and player_x >= FRONT_TRIGGER_X:
		front_trap_open = true
		changed = true

	if changed:
		update_floor_collision()
		queue_redraw()


func update_floor_collision() -> void:
	var main_floor_end: float = FRONT_GAP_RIGHT
	if front_trap_open:
		main_floor_end = FRONT_GAP_LEFT

	set_floor_rectangle(main_collision, chase_x, main_floor_end)
	set_floor_rectangle(safe_collision, FRONT_GAP_RIGHT, ROOM_RIGHT)


func set_floor_rectangle(
	collision: CollisionShape2D,
	left_x: float,
	right_x: float
) -> void:
	var width: float = right_x - left_x
	if width <= 0.01:
		collision.disabled = true
		return

	var height: float = SCREEN_HEIGHT - FLOOR_Y
	var rectangle := collision.shape as RectangleShape2D
	rectangle.size = Vector2(width, height)
	collision.position = Vector2(
		left_x + width * 0.5,
		FLOOR_Y + height * 0.5
	)
	collision.disabled = false


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, SCREEN_WIDTH, SCREEN_HEIGHT), OUTER_COLOR)
	draw_rect(
		Rect2(ROOM_LEFT, ROOM_TOP, ROOM_RIGHT - ROOM_LEFT, FLOOR_Y - ROOM_TOP),
		INNER_COLOR
	)
	draw_rect(
		Rect2(ROOM_LEFT, FLOOR_Y, chase_x - ROOM_LEFT, SCREEN_HEIGHT - FLOOR_Y),
		INNER_COLOR
	)
	if front_trap_open:
		draw_rect(
			Rect2(FRONT_GAP_LEFT, FLOOR_Y, FRONT_GAP_WIDTH, SCREEN_HEIGHT - FLOOR_Y),
			INNER_COLOR
		)