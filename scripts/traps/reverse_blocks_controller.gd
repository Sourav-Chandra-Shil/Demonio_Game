class_name ReverseBlocksController
extends Node2D
## Triggers a delayed fake-out wave of blue-edged blocks that reverse toward the panda.

signal warning_started

const PLAYER_LAYER_MASK: int = 1
const BLOCK_SPEED: float = 260.0
const BLOCK_CHASE_START_DELAY: float = 0.8
const BODY_COLOR := Color("#566D7A")
const TOP_COLOR := Color("#90A4AE")
const WARNING_COLOR := Color("#55C7F3")
const FACE_COLOR := Color("#101A21")

var player: Player
var hud_hint: Label
var trigger_position: Vector2 = Vector2(500.0, 500.0)
var trigger_size: Vector2 = Vector2(55.0, 120.0)
var blocks: Array[Area2D] = []
var _started: bool = false
var _lost: bool = false


func _ready() -> void:
	z_index = 10
	var trigger: Area2D = Area2D.new()
	trigger.name = "ReverseBlocksTrigger"
	trigger.position = trigger_position
	trigger.collision_layer = 0
	trigger.collision_mask = PLAYER_LAYER_MASK
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = trigger_size
	collision.shape = shape
	trigger.add_child(collision)
	trigger.body_entered.connect(_on_trigger_body_entered)
	add_child(trigger)


func _process(_delta: float) -> void:
	queue_redraw()


func _physics_process(delta: float) -> void:
	if _lost or player == null or not is_instance_valid(player):
		return
	for block: Area2D in blocks:
		if not is_instance_valid(block) or not bool(block.get_meta("active", false)):
			continue
		block.position.x += BLOCK_SPEED * delta
		if block.position.x > 1220.0:
			block.queue_free()
			blocks.erase(block)
		elif player.position.x >= 1060.0 and block.position.x < player.position.x - 100.0:
			block.queue_free()
			blocks.erase(block)


func _on_trigger_body_entered(body: Node2D) -> void:
	if _started or body != player:
		return
	_started = true
	warning_started.emit()
	if hud_hint != null:
		hud_hint.text = "WAIT... WHAT?!"
	call_deferred("_start_attack")


func _start_attack() -> void:
	# Leave a readable gap before the first chase block launches.
	await get_tree().create_timer(BLOCK_CHASE_START_DELAY, false).timeout
	if _lost or not is_instance_valid(player):
		return
	var first_spawn_x: float = maxf(150.0, player.position.x - 170.0)
	_spawn_reverse_block(Vector2(first_spawn_x, 0.0), Vector2(48.0, 55.0))
	await get_tree().create_timer(1.15, false).timeout
	if _lost:
		return
	var second_spawn_x: float = maxf(180.0, player.position.x - 210.0)
	_spawn_reverse_block(Vector2(second_spawn_x, 0.0), Vector2(54.0, 70.0))
	await get_tree().create_timer(1.2, false).timeout
	if _lost:
		return
	var third_spawn_x: float = maxf(180.0, player.position.x - 180.0)
	_spawn_reverse_block(Vector2(third_spawn_x, 0.0), Vector2(42.0, 47.0))
	if not _lost and hud_hint != null:
		hud_hint.text = "KEEP RUNNING! JUMP OVER THE BLOCKS!"


func _spawn_reverse_block(spawn_position: Vector2, block_size: Vector2) -> void:
	if _lost:
		return
	var block: Area2D = Area2D.new()
	block.name = "ReverseBlock"
	block.position = Vector2(spawn_position.x, 555.0 + block_size.y * 0.5)
	block.set_meta("block_size", block_size)
	block.set_meta("active", false)
	block.collision_layer = 0
	block.collision_mask = PLAYER_LAYER_MASK
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = block_size
	collision.shape = shape
	block.add_child(collision)
	block.body_entered.connect(_on_block_body_entered)
	block.monitoring = false
	blocks.append(block)
	call_deferred("add_child", block)
	var final_y: float = 532.0 - block_size.y * 0.5
	var pop_tween: Tween = create_tween()
	pop_tween.set_trans(Tween.TRANS_BACK)
	pop_tween.set_ease(Tween.EASE_OUT)
	pop_tween.tween_property(block, "position:y", final_y, 0.25)
	await pop_tween.finished
	if not is_instance_valid(block) or _lost:
		return
	var fake_move: Tween = create_tween()
	fake_move.tween_property(block, "position:x", block.position.x + 42.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await fake_move.finished
	if is_instance_valid(block) and not _lost:
		block.set_meta("active", true)
		block.set_deferred("monitoring", true)
		if hud_hint != null:
			hud_hint.text = "JUMP! THE BLOCK IS CHASING YOU!"


func _on_block_body_entered(body: Node2D) -> void:
	if body != player or _lost:
		return
	_lost = true
	if hud_hint != null:
		hud_hint.text = "PANDA GOT BONKED! 🐼"
	player.die()


func _draw() -> void:
	for block: Area2D in blocks:
		if not is_instance_valid(block):
			continue
		var size: Vector2 = block.get_meta("block_size", Vector2(50.0, 55.0))
		var rect := Rect2(block.position - size * 0.5, size)
		draw_rect(rect, BODY_COLOR)
		draw_rect(Rect2(rect.position, Vector2(size.x, 6.0)), TOP_COLOR)
		draw_rect(Rect2(rect.position + Vector2(5.0, 11.0), Vector2(size.x - 10.0, 4.0)), WARNING_COLOR)
		draw_circle(block.position + Vector2(-8.0, -2.0), 2.2, FACE_COLOR)
		draw_circle(block.position + Vector2(8.0, -2.0), 2.2, FACE_COLOR)
		draw_line(block.position + Vector2(-8.0, 11.0), block.position + Vector2(8.0, 11.0), FACE_COLOR, 2.0)
