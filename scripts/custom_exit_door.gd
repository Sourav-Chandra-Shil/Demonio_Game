class_name CustomExitDoor
extends ExitDoor
## Cozy rounded blue-grey door that opens and lets Panda enter.

signal animation_finished

const GATE_OPEN_TIME: float = 0.28

const DOOR_TEXTURE: Texture2D = preload("res://assets/generated/cozy_blue_grey_door.png")
const DOOR_SIZE: Vector2 = Vector2(108.0, 144.0)
const ENTER_TIME: float = 0.32
const SINK_DISTANCE: float = 108.0

@export var door_size: Vector2 = DOOR_SIZE

var completed: bool = false
var _sprite: Sprite2D
var _collision: CollisionShape2D
var _panda: Player


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var is_default_door: bool = door_size == DOOR_SIZE
	var shape: RectangleShape2D = RectangleShape2D.new()
	if is_default_door:
		shape.size = Vector2(52.0, 100.0)
		_collision = CollisionShape2D.new()
		_collision.name = "CollisionShape2D"
		_collision.shape = shape
		_collision.position = Vector2(0.0, 2.0)
		add_child(_collision)
	else:
		shape.size = Vector2(56.0, door_size.y * 0.96)
		_collision = CollisionShape2D.new()
		_collision.name = "CollisionShape2D"
		_collision.shape = shape
		_collision.position = Vector2(0.0, 0.0)
		add_child(_collision)
	_sprite = Sprite2D.new()
	_sprite.texture = DOOR_TEXTURE
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.centered = true
	_sprite.flip_h = false
	_sprite.flip_v = false
	_sprite.scale = Vector2(door_size.x / float(DOOR_TEXTURE.get_width()), door_size.y / float(DOOR_TEXTURE.get_height()))
	if is_default_door:
		_sprite.position = Vector2(
			0.0,
			_collision.position.y
			+ shape.size.y * 0.5
			- door_size.y * 0.5
			- 2.0
		)
	else:
		_sprite.position = Vector2(
			0.0,
			_collision.position.y
			+ shape.size.y * 0.5
			- door_size.y * 0.5
		)
	add_child(_sprite)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if completed or not (body is Player):
		return
	_panda = body as Player
	if _panda.is_dead:
		return
	completed = true
	set_deferred("monitoring", false)
	_panda.set_physics_process(false)
	_panda.velocity = Vector2.ZERO
	_panda.facing = 1 if _panda.global_position.x <= global_position.x else -1
	_panda.sprite.flip_h = _panda.facing < 0
	_enter_door()


func _enter_door() -> void:
	if _panda == null or not is_instance_valid(_panda):
		return
	var enter_tween: Tween = create_tween()
	enter_tween.set_parallel(true)
	var entrance_target: Vector2 = global_position + Vector2(0.0, 2.0)
	var panda_sprite_scale: Vector2 = _panda.sprite.scale
	enter_tween.tween_property(_panda, "global_position", entrance_target, ENTER_TIME)
	enter_tween.tween_property(_panda.sprite, "scale", Vector2(panda_sprite_scale.x * 0.08, panda_sprite_scale.y), ENTER_TIME)
	await enter_tween.finished
	if is_instance_valid(_panda):
		_panda.visible = false
	animation_finished.emit()
