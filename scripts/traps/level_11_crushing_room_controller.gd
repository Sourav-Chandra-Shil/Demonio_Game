class_name Level11CrushingRoomController
extends Node2D
## Level-local room geometry and deterministic traps. The final room extends
## this controller; no player, audio or controller from levels 1-10 is changed.

const ROOM_LEFT: float = 80.0
const ROOM_RIGHT: float = 1200.0
const CEILING_Y: float = 165.0
const FLOOR_Y: float = 510.0
const BOTTOM_Y: float = 720.0
const OUTER_COLOR: Color = Color("#71899E")
const INNER_COLOR: Color = Color("#DCEAF4")
const SPIKE_COLOR: Color = Color("#344D63")

var player: Player
var gaps: Array[Dictionary] = []
var crushers: Array[Dictionary] = []
var spikes: Array[Dictionary] = []


func _configure() -> void:
	_add_gap(590.0, 690.0, 535.0)
	_add_crusher(300.0, 86.0, 185.0, 1050.0, 0.42, 0.62)
	_add_crusher(490.0, 80.0, 370.0, 920.0, 0.45, 0.63, true)
	_add_crusher(785.0, 94.0, 675.0, 1120.0, 0.43, 0.66)
	_add_crusher(1025.0, 90.0, 910.0, 1210.0, 0.48, 0.65)


func _add_gap(left: float, right: float, trigger: float) -> void:
	gaps.append({"left": left, "right": right, "trigger": trigger, "open": false})


func _add_crusher(x: float, width: float, trigger: float, speed: float,
		closed_hold: float, open_hold: float, jump_trigger: bool = false) -> void:
	crushers.append({"x": x, "width": width, "trigger": trigger,
		"speed": speed, "closed_hold": closed_hold, "open_hold": open_hold,
		"jump_trigger": jump_trigger, "active": false, "elapsed": 0.0,
		"height": 0.0})


func _add_spikes(left: float, right: float, trigger: float, height: float,
		up_hold: float, down_hold: float) -> void:
	spikes.append({"left": left, "right": right, "trigger": trigger,
		"max_height": height, "up_hold": up_hold, "down_hold": down_hold,
		"active": false, "elapsed": 0.0, "height": 0.0})


func setup(panda: Player, floor_layer: int) -> void:
	player = panda
	z_index = -10
	_configure()
	var cursor: float = ROOM_LEFT
	for gap: Dictionary in gaps:
		var left: float = float(gap["left"])
		var right: float = float(gap["right"])
		_create_floor(cursor, left, floor_layer)
		gap["body"] = _create_floor(left, right, floor_layer)
		cursor = right
	_create_floor(cursor, ROOM_RIGHT, floor_layer)
	queue_redraw()


func _create_floor(left: float, right: float, floor_layer: int) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = Vector2((left + right) * 0.5, (FLOOR_Y + BOTTOM_Y) * 0.5)
	body.collision_layer = floor_layer
	body.collision_mask = 0
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(right - left, BOTTOM_Y - FLOOR_Y)
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
	return body


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or player.is_dead or not player.is_physics_processing():
		return
	var px: float = to_local(player.global_position).x
	for gap: Dictionary in gaps:
		if not bool(gap["open"]) and px >= float(gap["trigger"]):
			gap["open"] = true
			var body: StaticBody2D = gap["body"] as StaticBody2D
			# No animation or delay: the shaft is visible and non-solid together.
			body.collision_layer = 0
			body.queue_free()

	# The player's real RectangleShape2D (not the sprite bounds) is used for
	# contact tests. These lethal shapes are not solid moving platforms.
	var hitbox: Rect2 = _player_hitbox()
	for crusher: Dictionary in crushers:
		if not bool(crusher["active"]):
			var trigger: float = float(crusher["trigger"])
			var can_activate: bool = px >= trigger
			if bool(crusher["jump_trigger"]):
				can_activate = can_activate and px <= float(crusher["x"]) + 45.0 and not player.is_on_floor()
			if can_activate:
				crusher["active"] = true
		if bool(crusher["active"]):
			crusher["elapsed"] = float(crusher["elapsed"]) + delta
			crusher["height"] = _crusher_height(crusher)
			var rect: Rect2 = _crusher_rect(crusher)
			if rect.size.y > 0.0 and rect.intersects(hitbox):
				queue_redraw()
				player.die()
				return

	for spike: Dictionary in spikes:
		if not bool(spike["active"]) and px >= float(spike["trigger"]):
			spike["active"] = true
		if bool(spike["active"]):
			spike["elapsed"] = float(spike["elapsed"]) + delta
			spike["height"] = _spike_height(spike)
			if _spike_hits(spike, hitbox):
				queue_redraw()
				player.die()
				return
	queue_redraw()


func _player_hitbox() -> Rect2:
	var collider: CollisionShape2D = player.collider
	var shape: RectangleShape2D = collider.shape as RectangleShape2D
	var size: Vector2 = shape.size
	var center: Vector2 = to_local(collider.global_position)
	return Rect2(center - size * 0.5, size)


func _crusher_height(c: Dictionary) -> float:
	var travel: float = FLOOR_Y - CEILING_Y
	var down: float = travel / float(c["speed"])
	var up: float = down * 1.12
	var hold: float = float(c["closed_hold"])
	var cycle: float = down + hold + up + float(c["open_hold"])
	var t: float = fposmod(float(c["elapsed"]), cycle)
	if t < down:
		return travel * t / down
	if t < down + hold:
		return travel
	if t < down + hold + up:
		return travel * (1.0 - (t - down - hold) / up)
	return 0.0


func _crusher_rect(c: Dictionary) -> Rect2:
	var width: float = float(c["width"])
	return Rect2(float(c["x"]) - width * 0.5, CEILING_Y, width, float(c["height"]))


func _spike_height(s: Dictionary) -> float:
	var rise: float = 0.09
	var hold: float = float(s["up_hold"])
	var t: float = fposmod(float(s["elapsed"]), rise * 2.0 + hold + float(s["down_hold"]))
	var h: float = float(s["max_height"])
	if t < rise:
		return h * t / rise
	if t < rise + hold:
		return h
	if t < rise * 2.0 + hold:
		return h * (1.0 - (t - rise - hold) / rise)
	return 0.0


func _spike_triangles(s: Dictionary) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	var left: float = float(s["left"])
	var right: float = float(s["right"])
	var h: float = float(s["height"])
	if h <= 0.0:
		return result
	var count: int = maxi(1, ceili((right - left) / 12.0))
	var w: float = (right - left) / float(count)
	for i in range(count):
		var x: float = left + float(i) * w
		result.append(PackedVector2Array([Vector2(x, FLOOR_Y),
			Vector2(x + w * 0.5, FLOOR_Y - h), Vector2(x + w, FLOOR_Y)]))
	return result


func _spike_hits(s: Dictionary, hitbox: Rect2) -> bool:
	var h: float = float(s["height"])
	if h <= 0.0:
		return false
	var bounds := Rect2(float(s["left"]), FLOOR_Y - h, float(s["right"]) - float(s["left"]), h)
	if not bounds.intersects(hitbox):
		return false
	var corners := PackedVector2Array([hitbox.position,
		Vector2(hitbox.end.x, hitbox.position.y), hitbox.end,
		Vector2(hitbox.position.x, hitbox.end.y)])
	for triangle: PackedVector2Array in _spike_triangles(s):
		if not Geometry2D.intersect_polygons(corners, triangle).is_empty():
			return true
	return false


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, BOTTOM_Y), OUTER_COLOR)
	draw_rect(Rect2(ROOM_LEFT, CEILING_Y, ROOM_RIGHT - ROOM_LEFT, BOTTOM_Y - CEILING_Y), INNER_COLOR)
	# Draw the closed floor as one unbroken surface. Open gaps use the room color.
	draw_rect(Rect2(ROOM_LEFT, FLOOR_Y, ROOM_RIGHT - ROOM_LEFT, BOTTOM_Y - FLOOR_Y), OUTER_COLOR)
	for gap: Dictionary in gaps:
		if bool(gap["open"]):
			draw_rect(Rect2(float(gap["left"]), FLOOR_Y, float(gap["right"]) - float(gap["left"]), BOTTOM_Y - FLOOR_Y), INNER_COLOR)
	for crusher: Dictionary in crushers:
		var rect: Rect2 = _crusher_rect(crusher)
		if rect.size.y > 0.0:
			draw_rect(rect, OUTER_COLOR)
	for spike: Dictionary in spikes:
		for triangle: PackedVector2Array in _spike_triangles(spike):
			draw_colored_polygon(triangle, SPIKE_COLOR)
