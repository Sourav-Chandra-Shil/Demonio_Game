class_name ExitDoor
extends Area2D
## The level goal. Emits reached when the panda touches it.

signal reached


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player and not (body as Player).is_dead:
		set_deferred("monitoring", false)
		reached.emit()