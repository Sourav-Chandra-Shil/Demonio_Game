class_name CustomPlatform
extends StaticBody2D

@export var platform_size: Vector2 = Vector2(600.0, 44.0)
@export var is_trap: bool = false
@export var fall_distance: float = 320.0
@export var fall_duration: float = 0.55
@export var reveal_gap_on_disable: bool = false
@export var instant_collapse: bool = false
@export var trap_gap_index: int = -1
@export var horizontal_activation: bool = false
@export var activation_distance: float = 25.0
@export var trap_left_x: float = -INF
@export var trap_right_x: float = INF

@export var body_color: Color = Color("#647887")
@export var top_color: Color = Color("#AAB8C2")
@export var edge_color: Color = Color("#314757")
var _activated: bool = false
var _collision: CollisionShape2D
var activated: bool = false


func _ready() -> void:
	_collision = CollisionShape2D.new()
	_collision.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = platform_size
	_collision.shape = shape
	add_child(_collision)
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if _activated or not is_trap or not horizontal_activation:
		return
	var player: Node = get_parent().get_node_or_null("Player")
	if not is_instance_valid(player):
		return
	var player_x: float = player.get("global_position").x
	if player_x >= trap_left_x - activation_distance:
		activated = true
		activate()


func _draw() -> void:
	var rect := Rect2(-platform_size * 0.5, platform_size)
	draw_rect(rect, body_color)
	draw_rect(Rect2(Vector2(-platform_size.x * 0.5, -platform_size.y * 0.5), Vector2(platform_size.x, 7.0)), top_color)
	draw_rect(Rect2(Vector2(-platform_size.x * 0.5, platform_size.y * 0.5 - 6.0), Vector2(platform_size.x, 6.0)), edge_color)


func activate() -> void:
	if _activated or not is_trap:
		return
	_activated = true
	activated = true
	var original_position: Vector2 = position
	if instant_collapse:
		_collision.disabled = true
	else:
		_collision.set_deferred("disabled", true)
	if reveal_gap_on_disable:
		var room_art: Node = get_parent().get_node_or_null("Level02RoomArt")
		if room_art != null:
			if trap_gap_index >= 0:
				room_art.call("set_trap_gap_open", trap_gap_index, true)
			else:
				room_art.call("set_gap_open", true)
	var drop: Tween = create_tween()
	drop.set_parallel(true)
	drop.tween_property(self, "position", original_position + Vector2(0.0, fall_distance), fall_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	drop.tween_property(self, "rotation", 0.18, fall_duration)
	drop.tween_property(self, "modulate:a", 0.0, fall_duration - 0.07)
