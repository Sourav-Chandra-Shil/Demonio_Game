class_name LevelRoomArt
extends Node2D
## Visual-only minimalist room frame for Level 1.

@export var canvas_size: Vector2 = Vector2(1280, 720)
@export var outer_color: Color = Color("#71899E")
@export var inner_color: Color = Color("#DCEAF4")
@export var room_rect: Rect2 = Rect2(130, 280, 1020, 200)

var gap_rect: Rect2 = Rect2()
var gap_open: bool = false


func _ready() -> void:
	z_index = -100
	queue_redraw()


func setup(new_room: Rect2, new_gap: Rect2) -> void:
	room_rect = new_room
	gap_rect = new_gap
	gap_open = false
	queue_redraw()


func set_gap_open(value: bool) -> void:
	gap_open = value
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, canvas_size), outer_color, true)
	draw_rect(room_rect, inner_color, true)

	if gap_open and gap_rect.size.x > 0.0:
		var shaft_height: float = maxf(0.0, canvas_size.y - room_rect.end.y)
		var shaft: Rect2 = Rect2(
			Vector2(gap_rect.position.x, room_rect.end.y),
			Vector2(gap_rect.size.x, shaft_height)
		)
		draw_rect(shaft, inner_color, true)
