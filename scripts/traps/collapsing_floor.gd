class_name CollapsingFloor
extends StaticBody2D
## Floor that looks solid, then drops away when the player gets close.

@export var trigger_x: float = 0.0
@export var fall_distance: float = 520.0
@export var fall_duration: float = 0.5
@export var horizontal_activation: bool = false
@export var activation_distance: float = 25.0
@export var trap_left_x: float = -INF
@export var trap_right_x: float = INF
@export var trap_gap_index: int = -1

var activated: bool = false
var _sprung: bool = false


func spring() -> void:
	if _sprung:
		return
	_sprung = true
	var level2_art: Node = get_parent().get_node_or_null("Level02RoomArt")
	if level2_art != null and horizontal_activation:
		level2_art.call("set_trap_gap_open", trap_gap_index, true)
	else:
		var room_art: Node = get_parent().get_node_or_null("LevelRoomArt")
		if room_art != null:
			room_art.call("set_gap_open", true)
	for child in get_children():
		if child is CollisionShape2D:
			if horizontal_activation:
				(child as CollisionShape2D).disabled = true
			else:
				(child as CollisionShape2D).set_deferred("disabled", true)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position:y", position.y + fall_distance, fall_duration) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "modulate:a", 0.0, fall_duration)


func _physics_process(_delta: float) -> void:
	if activated or not horizontal_activation:
		return
	var player: Node = get_parent().get_node_or_null("Player")
	if not is_instance_valid(player):
		return
	var player_x: float = player.global_position.x
	if player_x >= trap_left_x - activation_distance:
		activated = true
		spring()