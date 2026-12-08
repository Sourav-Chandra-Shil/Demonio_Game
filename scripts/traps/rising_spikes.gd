class_name RisingSpikes
extends Hazard
## Spikes hidden in the floor that shoot up when the player is near.

@export var trigger_x: float = 0.0
@export var rise_distance: float = 40.0


func spring() -> void:
	var tween := create_tween()
	tween.tween_property(self, "position:y", position.y - rise_distance, 0.1) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)