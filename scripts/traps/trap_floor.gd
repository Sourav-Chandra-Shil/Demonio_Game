class_name TrapFloor
extends StaticBody2D
## A camouflaged floor section that shakes, then drops when touched.

@export var platform_size: Vector2 = Vector2(170.0, 44.0)

var _activated: bool = false
var _collision: CollisionShape2D

const NORMAL_COLOR := Color("#647887")
const TOP_COLOR := Color("#AAB8C2")
const DARK_COLOR := Color("#314757")


func _ready() -> void:
	_collision = CollisionShape2D.new()
	_collision.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = platform_size
	_collision.shape = shape
	add_child(_collision)
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(-platform_size * 0.5, platform_size)
	draw_rect(rect, NORMAL_COLOR)
	draw_rect(Rect2(Vector2(-platform_size.x * 0.5, -platform_size.y * 0.5), Vector2(platform_size.x, 7.0)), TOP_COLOR)
	draw_rect(Rect2(Vector2(-platform_size.x * 0.5, platform_size.y * 0.5 - 6.0), Vector2(platform_size.x, 6.0)), DARK_COLOR)


func activate() -> void:
	if _activated:
		return
	_activated = true
	var original_position: Vector2 = position
	var shake: Tween = create_tween()
	shake.tween_property(self, "position", original_position + Vector2(-6.0, 0.0), 0.04)
	shake.tween_property(self, "position", original_position + Vector2(7.0, 0.0), 0.04)
	shake.tween_property(self, "position", original_position + Vector2(-4.0, 0.0), 0.04)
	shake.tween_property(self, "position", original_position, 0.03)
	await shake.finished
	_collision.set_deferred("disabled", true)
	var drop: Tween = create_tween()
	drop.set_parallel(true)
	drop.tween_property(self, "position", original_position + Vector2(0.0, 320.0), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	drop.tween_property(self, "rotation", 0.18, 0.55)
	drop.tween_property(self, "modulate:a", 0.0, 0.48)
