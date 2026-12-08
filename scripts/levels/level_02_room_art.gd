class_name Level02RoomArt
extends Node2D
## Visual-only stepped-room environment for Level 2.

const OUTER_COLOR := Color("#71899E")
const INNER_COLOR := Color("#DCEAF4")

var gap_open: bool = false
var trap_gap_open: Array[bool] = [false, false]


func _ready() -> void:
	z_index = -100
	queue_redraw()


func set_gap_open(value: bool) -> void:
	gap_open = value
	queue_redraw()


func set_trap_gap_open(index: int, value: bool) -> void:
	if index >= 0 and index < trap_gap_open.size():
		trap_gap_open[index] = value
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), OUTER_COLOR)
	draw_rect(Rect2(220.0, 235.0, 850.0, 245.0), INNER_COLOR)
	draw_rect(Rect2(220.0, 480.0, 60.0, 240.0), INNER_COLOR)
	draw_rect(Rect2(850.0, 480.0, 90.0, 240.0), INNER_COLOR)
	if gap_open or trap_gap_open[0]:
		draw_rect(Rect2(520.0, 480.0, 60.0, 240.0), INNER_COLOR)
	if gap_open or trap_gap_open[1]:
		draw_rect(Rect2(690.0, 480.0, 60.0, 240.0), INNER_COLOR)
