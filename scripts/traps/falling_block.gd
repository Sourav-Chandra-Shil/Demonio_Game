class_name FallingBlock
extends StaticBody2D
## A block that slams down from above and lands as an obstacle to jump over.

@export var trigger_x: float = 0.0
@export var drop_distance: float = 600.0


func spring() -> void:
	var tween := create_tween()
	tween.tween_property(self, "position:y", position.y + drop_distance, 0.22) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)