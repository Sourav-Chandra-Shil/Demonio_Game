class_name Hazard
extends Area2D
## Any Area2D that kills the panda on contact (spikes, kill zone, etc.).


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player and not (body as Player).is_dead:
		(body as Player).die()
