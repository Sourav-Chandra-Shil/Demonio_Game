class_name FloorTrigger
extends Area2D
## Activates a linked trap floor when the player steps onto it.

@export var trigger_size: Vector2 = Vector2(60.0, 110.0)
@export var target_floor: Node = null

var _triggered: bool = false


func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = trigger_size
	collision.shape = shape
	add_child(collision)
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _triggered or not (body is CharacterBody2D):
		return
	var player_body: CharacterBody2D = body as CharacterBody2D
	if not player_body.is_on_floor():
		return
	_triggered = true
	if is_instance_valid(target_floor) and target_floor.has_method("activate"):
		target_floor.call("activate")


func _physics_process(_delta: float) -> void:
	if _triggered:
		return
	for body in get_overlapping_bodies():
		if body is CharacterBody2D:
			var player_body: CharacterBody2D = body as CharacterBody2D
			if player_body.is_on_floor():
				_triggered = true
				if is_instance_valid(target_floor) and target_floor.has_method("activate"):
					target_floor.call("activate")
				return
