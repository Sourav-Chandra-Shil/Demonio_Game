class_name BrokenStairwayController
extends Node2D
## Level 8: a shaking/falling sixth stair and a slowly moving final stair.

const STEP_SIZE: Vector2 = Vector2(96.0, 34.0)
const FALLING_STEP_INDEX: int = 5
const FINAL_STEP_INDEX: int = 7
const SHAKE_DURATION: float = 0.20
const SHAKE_AMPLITUDE: float = 5.0
const SHAKE_FREQUENCY: float = 65.0
const FALL_ACCELERATION: float = 1150.0
const FINAL_STEP_SPEED_X: float = 32.0
const FINAL_STEP_MAX_X: float = 65.0
const FINAL_STEP_SPEED_Y: float = 28.0
const FINAL_STEP_MAX_Y: float = 80.0
const STEP_COLOR: Color = Color("#627D8C")
const STEP_TOP_COLOR: Color = Color("#C9D5DC")
const STEP_BOTTOM_COLOR: Color = Color("#3D5360")
const WARNING_COLOR: Color = Color("#62C4EF")
const PLAYER_LAYER_MASK: int = 1

var step_positions: Array[Vector2] = [
	Vector2(345.0, 545.0), Vector2(435.0, 497.0), Vector2(525.0, 449.0), Vector2(615.0, 401.0),
	Vector2(705.0, 353.0), Vector2(795.0, 305.0), Vector2(885.0, 257.0), Vector2(975.0, 209.0)
]
var steps: Array[AnimatableBody2D] = []
var player: Player
var sixth_step_triggered: bool = false
var sixth_step_shaking: bool = false
var sixth_step_falling: bool = false
var sixth_step_shake_time: float = 0.0
var sixth_step_fall_speed: float = 0.0
var final_step_triggered: bool = false
var final_step_move_time: float = 0.0
var floor_top: float = 560.0
var _sixth_original_position: Vector2 = Vector2.ZERO
var _final_original_position: Vector2 = Vector2.ZERO
var _hint_label: Label


func _ready() -> void:
	_hint_label = get_tree().current_scene.get_node_or_null("HUD/HintLabel") as Label
	for step_index: int in range(step_positions.size()):
		var step: AnimatableBody2D = AnimatableBody2D.new()
		step.name = "Step_%d" % (step_index + 1)
		step.position = step_positions[step_index]
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = STEP_SIZE
		var collision: CollisionShape2D = CollisionShape2D.new()
		collision.shape = shape
		step.add_child(collision)
		steps.append(step)
		add_child(step)
	_sixth_original_position = steps[FALLING_STEP_INDEX].position
	_final_original_position = steps[FINAL_STEP_INDEX].position
	_create_start_platform()
	_create_sixth_trigger()
	_create_final_trigger()
	queue_redraw()


func _create_start_platform() -> void:
	var platform: StaticBody2D = StaticBody2D.new()
	platform.name = "StairStartPlatform"
	platform.position = Vector2(190.0, 595.0)
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(250.0, 250.0)
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	platform.add_child(collision)
	add_child(platform)






func _create_sixth_trigger() -> void:
	var trigger: Area2D = _make_trigger("SixthStepTrigger", Vector2(720.0, 310.0), Vector2(50.0, 160.0))
	trigger.body_entered.connect(_on_sixth_step_body_entered)


func _create_final_trigger() -> void:
	var trigger: Area2D = _make_trigger("FinalStepTrigger", Vector2(975.0, 170.0), Vector2(90.0, 100.0))
	trigger.body_entered.connect(_on_final_step_body_entered)


func _make_trigger(trigger_name: String, trigger_position: Vector2, trigger_size: Vector2) -> Area2D:
	var trigger: Area2D = Area2D.new()
	trigger.name = trigger_name
	trigger.position = trigger_position
	trigger.collision_layer = 0
	trigger.collision_mask = PLAYER_LAYER_MASK
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = trigger_size
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	trigger.add_child(collision)
	add_child(trigger)
	return trigger


func _on_sixth_step_body_entered(body: Node2D) -> void:
	if body != player or sixth_step_triggered:
		return
	sixth_step_triggered = true
	sixth_step_shaking = true
	sixth_step_shake_time = 0.0
	if _hint_label != null:
		_hint_label.text = "WAIT... THAT STEP IS FALLING!"


func _on_final_step_body_entered(body: Node2D) -> void:
	if body != player or final_step_triggered:
		return
	final_step_triggered = true
	final_step_move_time = 0.0
	if _hint_label != null:
		_hint_label.text = "THE LAST STEP IS MOVING! JUMP!"


func _physics_process(delta: float) -> void:
	_update_sixth_step(delta)
	_update_final_step(delta)
	queue_redraw()


func _update_sixth_step(delta: float) -> void:
	if not sixth_step_triggered:
		return
	var step: AnimatableBody2D = steps[FALLING_STEP_INDEX]
	if sixth_step_shaking:
		sixth_step_shake_time += delta
		step.position.x = _sixth_original_position.x + sin(sixth_step_shake_time * SHAKE_FREQUENCY) * SHAKE_AMPLITUDE
		if sixth_step_shake_time >= SHAKE_DURATION:
			sixth_step_shaking = false
			sixth_step_falling = true
			step.position.x = _sixth_original_position.x
		return
	if sixth_step_falling:
		sixth_step_fall_speed += FALL_ACCELERATION * delta
		step.position.y += sixth_step_fall_speed * delta


func _update_final_step(delta: float) -> void:
	if not final_step_triggered:
		return
	final_step_move_time += delta
	var step: AnimatableBody2D = steps[FINAL_STEP_INDEX]
	step.position.x = _final_original_position.x - minf(final_step_move_time * FINAL_STEP_SPEED_X, FINAL_STEP_MAX_X)
	step.position.y = _final_original_position.y + minf(final_step_move_time * FINAL_STEP_SPEED_Y, FINAL_STEP_MAX_Y)


func _draw() -> void:
	draw_rect(Rect2(Vector2(65.0, floor_top - 215.0), Vector2(250.0, 250.0)), STEP_COLOR)
	draw_rect(Rect2(Vector2(65.0, floor_top - 215.0), Vector2(250.0, 7.0)), STEP_TOP_COLOR)
	draw_rect(Rect2(Vector2(1020.0, 132.0), Vector2(220.0, 46.0)), STEP_COLOR)
	draw_rect(Rect2(Vector2(1020.0, 132.0), Vector2(220.0, 6.0)), STEP_TOP_COLOR)
	for step_index: int in range(steps.size()):
		var step: AnimatableBody2D = steps[step_index]
		var rect: Rect2 = Rect2(step.position - STEP_SIZE * 0.5, STEP_SIZE)
		draw_rect(rect, STEP_COLOR)
		draw_rect(Rect2(rect.position, Vector2(STEP_SIZE.x, 6.0)), STEP_TOP_COLOR)
		draw_rect(Rect2(Vector2(rect.position.x, rect.end.y - 5.0), Vector2(STEP_SIZE.x, 5.0)), STEP_BOTTOM_COLOR)
		if step_index == FALLING_STEP_INDEX and sixth_step_shaking:
			draw_rect(Rect2(Vector2(rect.position.x, rect.position.y - 4.0), Vector2(rect.size.x, 4.0)), WARNING_COLOR)
		if step_index == FINAL_STEP_INDEX and final_step_triggered:
			draw_rect(Rect2(Vector2(rect.position.x, rect.position.y - 4.0), Vector2(rect.size.x, 4.0)), WARNING_COLOR)

