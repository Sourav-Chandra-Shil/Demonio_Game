class_name Level03MovingTrapController
extends Node2D
## Level 3 moving and hidden floor gaps.

const ROOM_RECT := Rect2(275.0, 338.0, 805.0, 144.0)
const FLOOR_Y := 482.0
const ROOM_LEFT := ROOM_RECT.position.x
const ROOM_RIGHT := ROOM_RECT.end.x
const VISIBLE_FLOOR_BOTTOM := 720.0

const FIRST_GAP_START_X := 850.0
const FIRST_GAP_END_X := 560.0
const FIRST_GAP_WIDTH := 95.0
const FIRST_TRIGGER_X := 510.0
const GAP_MOVE_SPEED := 1500.0

const SECOND_GAP_X := 750.0
const SECOND_GAP_WIDTH := 90.0
const SECOND_TRIGGER_X := 690.0

const OUTER_COLOR := Color("#71899E")
const INNER_COLOR := Color("#DCEAF4")
const SEGMENT_COUNT := 3

var player: CharacterBody2D
var first_gap_x: float = FIRST_GAP_START_X
var first_trap_activated: bool = false
var first_trap_passed: bool = false
var second_trap_open: bool = false

var _floor_bodies: Array[StaticBody2D] = []
var _floor_shapes: Array[CollisionShape2D] = []


func _ready() -> void:
	z_index = -100
	_create_floor_segments()
	_sync_floor_segments()
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or player.get("is_dead"):
		return

	var player_x: float = player.global_position.x
	if not first_trap_activated and player_x >= FIRST_TRIGGER_X:
		first_trap_activated = true

	if first_trap_activated:
		first_gap_x = move_toward(first_gap_x, FIRST_GAP_END_X, GAP_MOVE_SPEED * delta)
		if is_equal_approx(first_gap_x, FIRST_GAP_END_X):
			if player_x > FIRST_GAP_END_X + FIRST_GAP_WIDTH + 15.0 \
			and player.global_position.y < FLOOR_Y:
				first_trap_passed = true

	if first_trap_passed and player_x >= SECOND_TRIGGER_X:
		second_trap_open = true

	_sync_floor_segments()
	queue_redraw()


func _create_floor_segments() -> void:
	for index in range(SEGMENT_COUNT):
		var body := StaticBody2D.new()
		body.name = "FloorSegment%d" % index
		body.collision_layer = 1
		body.collision_mask = 0
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2.ONE
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
		_floor_bodies.append(body)
		_floor_shapes.append(collision)


func _sync_floor_segments() -> void:
	var segments: Array[Vector2] = _get_solid_segments()
	var floor_depth: float = VISIBLE_FLOOR_BOTTOM - FLOOR_Y
	for index in range(SEGMENT_COUNT):
		var collision: CollisionShape2D = _floor_shapes[index]
		if index >= segments.size():
			collision.disabled = true
			continue
		var segment: Vector2 = segments[index]
		var width: float = segment.y - segment.x
		var shape := collision.shape as RectangleShape2D
		shape.size = Vector2(width, floor_depth)
		_floor_bodies[index].position = Vector2(
			(segment.x + segment.y) * 0.5,
			FLOOR_Y + floor_depth * 0.5
		)
		collision.disabled = false


func _get_solid_segments() -> Array[Vector2]:
	var gaps: Array[Vector2] = [Vector2(first_gap_x, FIRST_GAP_WIDTH)]
	if second_trap_open:
		gaps.append(Vector2(SECOND_GAP_X, SECOND_GAP_WIDTH))
	gaps.sort_custom(func(left: Vector2, right: Vector2) -> bool: return left.x < right.x)

	var segments: Array[Vector2] = []
	var cursor: float = ROOM_LEFT
	for gap: Vector2 in gaps:
		var gap_left: float = maxf(gap.x, ROOM_LEFT)
		var gap_right: float = minf(gap.x + gap.y, ROOM_RIGHT)
		if gap_right <= cursor:
			continue
		if gap_left > cursor:
			segments.append(Vector2(cursor, gap_left))
		cursor = maxf(cursor, gap_right)
	if cursor < ROOM_RIGHT:
		segments.append(Vector2(cursor, ROOM_RIGHT))
	return segments


func _get_gap_intervals() -> Array[Vector2]:
	var gaps: Array[Vector2] = [Vector2(first_gap_x, FIRST_GAP_WIDTH)]
	if second_trap_open:
		gaps.append(Vector2(SECOND_GAP_X, SECOND_GAP_WIDTH))
	return gaps


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280.0, 720.0)), OUTER_COLOR)
	draw_rect(ROOM_RECT, INNER_COLOR)
	for gap: Vector2 in _get_gap_intervals():
		draw_rect(
			Rect2(gap.x, FLOOR_Y, gap.y, VISIBLE_FLOOR_BOTTOM - FLOOR_Y),
			INNER_COLOR
		)
	for segment: Vector2 in _get_solid_segments():
		draw_rect(
			Rect2(segment.x, FLOOR_Y, segment.y - segment.x, VISIBLE_FLOOR_BOTTOM - FLOOR_Y),
			OUTER_COLOR
		)