class_name BallTrapController
extends Node2D
## Creates the stepping-ball gap. Landing on the sixth ball makes it disappear
## and drops the panda; jumping over it keeps the route to the far platform open.

const BALL_COUNT: int = 11
const TRIGGER_INDEX: int = 5
const DISAPPEAR_INDEX: int = 5
const BALL_RADIUS: float = 8.0
const VISUAL_RADIUS: float = 8.0
const START_X: float = 320.0
const SPACING: float = 34.0
const BALL_Y: float = 332.0
const SIXTH_BALL_TRIGGER_X: float = 490.0
const PLATFORM_LAYER: int = 1
const BALL_COLOR := Color("#86A0AE")
const BALL_GLOW := Color("#A9D4EA")
const BALL_OUTLINE := Color("#59717E")
const BALL_HIGHLIGHT := Color("#DCE7ED")
const HATCH_COLOR := Color("#5F7888")
const HATCH_TOP := Color("#C7D3DB")
const HATCH_GAP := Color("#394F5C")
const HATCH_Y: float = 420.0

var balls: Array[StaticBody2D] = []
var trap_floor: StaticBody2D
var ball_positions: Array[Vector2] = []
var ball_alpha: Array[float] = []
var hatch_open: float = 0.0
var hint_label: Label
var _triggered: bool = false


func _ready() -> void:
	z_index = 5
	var owning_level: Node = get_parent()
	if owning_level == null:
		return
	for i: int in range(BALL_COUNT):
		var ball_position: Vector2 = Vector2(START_X + SPACING * float(i), BALL_Y)
		ball_positions.append(ball_position)
		ball_alpha.append(1.0)
		var ball: StaticBody2D = StaticBody2D.new()
		ball.name = "Ball_%02d" % (i + 1)
		ball.position = ball_position
		ball.collision_layer = PLATFORM_LAYER
		ball.collision_mask = 0
		ball.z_index = 1
		var ball_visual: Polygon2D = Polygon2D.new()
		var visual_points: PackedVector2Array = PackedVector2Array()
		for point_index: int in range(24):
			var angle: float = TAU * float(point_index) / 24.0
			visual_points.append(Vector2(cos(angle), sin(angle)) * VISUAL_RADIUS)
		ball_visual.polygon = visual_points
		ball_visual.color = BALL_COLOR
		ball_visual.z_index = 1
		ball.add_child(ball_visual)
		var ball_highlight: Polygon2D = Polygon2D.new()
		ball_highlight.polygon = PackedVector2Array([Vector2(-5.0, -6.0), Vector2(-2.0, -8.0), Vector2(1.0, -4.0), Vector2(-4.0, -3.0)])
		ball_highlight.color = BALL_HIGHLIGHT
		ball_highlight.z_index = 2
		ball.add_child(ball_highlight)
		var collision: CollisionShape2D = CollisionShape2D.new()
		collision.name = "CollisionShape2D"
		var circle: CircleShape2D = CircleShape2D.new()
		circle.radius = VISUAL_RADIUS
		collision.shape = circle
		ball.add_child(collision)
		add_child(ball)
		balls.append(ball)
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if _triggered:
		return
	var panda: Player = get_parent().get_node_or_null("Player") as Player
	if not is_instance_valid(panda) or panda.is_dead:
		return
	if not panda.is_on_floor() or panda.velocity.y < 0.0:
		return
	var sixth_ball: StaticBody2D = balls[TRIGGER_INDEX]
	if absf(panda.global_position.x - sixth_ball.global_position.x) <= VISUAL_RADIUS + 10.0:
		_trigger_sixth_ball_trap()


func _process(delta: float) -> void:
	if _triggered:
		hatch_open = move_toward(hatch_open, 1.0, delta * 2.8)
		ball_alpha[DISAPPEAR_INDEX] = move_toward(ball_alpha[DISAPPEAR_INDEX], 0.0, delta * 3.0)
	queue_redraw()




func _trigger_sixth_ball_trap() -> void:
	if _triggered:
		return
	_triggered = true
	var sixth_ball_collision: CollisionShape2D = balls[DISAPPEAR_INDEX].get_node("CollisionShape2D")
	sixth_ball_collision.set_deferred("disabled", true)
	var trap_floor_node: StaticBody2D = get_parent().get_node_or_null("BallTrapFloor") as StaticBody2D
	if trap_floor_node is CustomPlatform:
		trap_floor_node.call_deferred("activate")
	if hint_label != null:
		hint_label.text = "THE SIXTH BALL WAS A TRAP!"
	queue_redraw()


func _draw() -> void:
	_draw_hatch()
	for i: int in range(ball_positions.size()):
		var alpha: float = ball_alpha[i]
		if alpha <= 0.01:
			continue
		draw_set_transform(ball_positions[i])
		var ball_glow: Color = Color(BALL_GLOW, 0.10 * alpha)
		var main_color: Color = Color(BALL_COLOR, alpha)
		var outline: Color = Color(BALL_OUTLINE, alpha)
		var highlight: Color = Color(BALL_HIGHLIGHT, alpha)
		draw_circle(Vector2.ZERO, VISUAL_RADIUS + 4.0, ball_glow)
		draw_circle(Vector2.ZERO, VISUAL_RADIUS, main_color)
		draw_arc(Vector2.ZERO, VISUAL_RADIUS, 0.0, TAU, 24, outline, 2.0)
		draw_circle(Vector2(-5.0, -5.0), 4.0, highlight)
		draw_set_transform(Vector2.ZERO)


func _draw_hatch() -> void:
	var hatch_center: Vector2 = Vector2(490.0, HATCH_Y)
	var hatch_width: float = 150.0
	var hatch_height: float = 22.0
	var half_width: float = hatch_width * 0.5
	var panel_shift: float = 40.0 * hatch_open
	draw_set_transform(hatch_center)
	draw_rect(Rect2(Vector2(-half_width, -hatch_height * 0.5), Vector2(hatch_width, hatch_height + 40.0 * hatch_open)), HATCH_GAP)
	var left_panel: Rect2 = Rect2(Vector2(-half_width - panel_shift, -hatch_height * 0.5 + hatch_open * 10.0), Vector2(half_width - 4.0, hatch_height))
	var right_panel: Rect2 = Rect2(Vector2(4.0 + panel_shift, -hatch_height * 0.5 + hatch_open * 10.0), Vector2(half_width - 4.0, hatch_height))
	draw_rect(left_panel, HATCH_COLOR)
	draw_rect(Rect2(left_panel.position, Vector2(left_panel.size.x, 4.0)), HATCH_TOP)
	draw_rect(right_panel, HATCH_COLOR)
	draw_rect(Rect2(right_panel.position, Vector2(right_panel.size.x, 4.0)), HATCH_TOP)
	draw_set_transform(Vector2.ZERO)
