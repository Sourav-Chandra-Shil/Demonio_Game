class_name ExplosiveChaseController
extends Node2D
## Level 6 static explosive balls and delayed chasing balls.

const BALL_RADIUS: float = 15.0
const CHASE_SPEED: float = 300.0
const BALL_COLOR: Color = Color(0.30, 0.42, 0.49)
const BALL_OUTLINE: Color = Color(0.17, 0.25, 0.30)
const BALL_HIGHLIGHT: Color = Color(0.65, 0.82, 0.90)
const BALL_DANGER: Color = Color(0.40, 0.75, 0.92)
const BALL_SURFACE_CLEARANCE: float = 46.0
const BALL_VERTICAL_JUMP_GAP: float = 86.0
const STAIR_BALL_RAISE: float = 145.0
const CHASE_TRIGGER_X: float = 1110.0
const PLAYER_LAYER_MASK: int = 1
const CHASE_WARN_DISTANCE: float = 170.0
const CHASE_START_DISTANCE: float = 35.0
const CHASER_LEFT_START_X: float = 90.0

var player: Player
var chase_started: bool = false
var chase_armed: bool = false
var chase_trigger_seen: bool = false
var hazards: Array[Dictionary] = []
var message_label: Label
var platform_surface_y: float = 495.0


func _ready() -> void:
	_add_ball(Vector2(155.0, 545.0 - STAIR_BALL_RAISE), false, 0.0)
	_add_ball(Vector2(335.0, platform_surface_y - BALL_SURFACE_CLEARANCE - BALL_VERTICAL_JUMP_GAP - STAIR_BALL_RAISE), false, 0.0)
	_add_ball(Vector2(455.0, 545.0 - STAIR_BALL_RAISE), false, 0.0)
	_add_ball(Vector2(575.0, platform_surface_y - BALL_SURFACE_CLEARANCE - BALL_VERTICAL_JUMP_GAP - STAIR_BALL_RAISE), false, 0.0)
	_add_ball(Vector2(690.0, 545.0 - STAIR_BALL_RAISE), false, 0.0)
	_add_ball(Vector2(820.0, platform_surface_y - BALL_SURFACE_CLEARANCE - BALL_VERTICAL_JUMP_GAP - STAIR_BALL_RAISE), false, 0.0)
	_add_ball(Vector2(CHASER_LEFT_START_X, 530.0), true, 0.0)
	_add_chase_trigger()


func _add_ball(pos: Vector2, is_chaser: bool, delay: float) -> void:
	var ball: Area2D = Area2D.new()
	ball.name = "ChasingBall" if is_chaser else "ExplosiveBall"
	ball.position = pos
	ball.collision_layer = 0
	ball.collision_mask = PLAYER_LAYER_MASK if not is_chaser else 0
	ball.monitoring = not is_chaser
	ball.visible = not is_chaser
	ball.body_entered.connect(_on_ball_body_entered)
	var visual: Polygon2D = Polygon2D.new()
	visual.name = "BallVisual"
	var points: PackedVector2Array = PackedVector2Array()
	for point_index: int in range(28):
		var angle: float = TAU * float(point_index) / 28.0
		points.append(Vector2(cos(angle), sin(angle)) * BALL_RADIUS)
	visual.polygon = points
	visual.color = BALL_COLOR
	ball.add_child(visual)
	var highlight: Polygon2D = Polygon2D.new()
	highlight.polygon = PackedVector2Array([Vector2(-8.0, -8.0), Vector2(-3.0, -11.0), Vector2(2.0, -5.0), Vector2(-5.0, -3.0)])
	highlight.color = BALL_HIGHLIGHT
	ball.add_child(highlight)
	var collision: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = BALL_RADIUS
	collision.shape = circle
	ball.add_child(collision)
	add_child(ball)
	hazards.append({"node": ball, "chaser": is_chaser, "delay": delay, "elapsed": 0.0})


func _add_chase_trigger() -> void:
	var trigger: Area2D = Area2D.new()
	trigger.name = "ChaseTrigger"
	trigger.position = Vector2(CHASE_TRIGGER_X, 470.0)
	trigger.collision_layer = 0
	trigger.collision_mask = PLAYER_LAYER_MASK
	trigger.monitoring = true
	var collision: CollisionShape2D = CollisionShape2D.new()
	var rectangle: RectangleShape2D = RectangleShape2D.new()
	rectangle.size = Vector2(65.0, 260.0)
	collision.shape = rectangle
	trigger.add_child(collision)
	trigger.body_entered.connect(_on_chase_trigger_entered)
	add_child(trigger)


func _on_chase_trigger_entered(body: Node2D) -> void:
	if body != player or chase_armed:
		return
	chase_trigger_seen = true


func _on_ball_body_entered(body: Node2D) -> void:
	if body == player and is_instance_valid(player) and not player.is_dead:
		player.die()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or player.is_dead:
		return
	if player.global_position.x >= CHASE_TRIGGER_X:
		chase_armed = true
	if chase_armed and not chase_started and player.global_position.x >= CHASE_TRIGGER_X + CHASE_START_DISTANCE:
		chase_started = true
		for data: Dictionary in hazards:
			if not bool(data["chaser"]):
				continue
			var chaser: Area2D = data["node"] as Area2D
			if is_instance_valid(chaser):
				chaser.global_position = Vector2(CHASER_LEFT_START_X, 540.0)
				data["elapsed"] = 0.0
				chaser.visible = true
				chaser.monitoring = false
				chaser.collision_mask = 0
	if not chase_started:
		return
	for data: Dictionary in hazards:
		if not bool(data["chaser"]):
			continue
		var ball: Area2D = data["node"] as Area2D
		if not is_instance_valid(ball):
			continue
		data["elapsed"] = float(data["elapsed"]) + delta
		if float(data["elapsed"]) < float(data["delay"]):
			continue
		ball.global_position.x = minf(ball.global_position.x + CHASE_SPEED * delta, player.global_position.x - 35.0)


func _draw() -> void:
	for data: Dictionary in hazards:
		var ball: Area2D = data["node"] as Area2D
		if not is_instance_valid(ball):
			continue
		var is_active_chaser: bool = bool(data["chaser"]) and chase_started
		var visual: Polygon2D = ball.get_node_or_null("BallVisual") as Polygon2D
		if visual != null:
			visual.color = BALL_DANGER if is_active_chaser else BALL_COLOR
