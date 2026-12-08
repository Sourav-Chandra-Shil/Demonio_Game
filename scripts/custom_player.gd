class_name CustomLevelPlayer
extends Player
## Custom hand-drawn panda controls for Level 2, compatible with the game's respawn flow.

@export var move_speed: float = 310.0
@export var acceleration: float = 1800.0
@export var friction: float = 2200.0
@export var jump_velocity: float = -515.0
@export var gravity: float = 1450.0
@export var max_fall_speed: float = 950.0

const COYOTE_TIME: float = 0.11
const JUMP_BUFFER_TIME: float = 0.12
const PANDA_WHITE := Color("#EDF2F5")
const PANDA_BLACK := Color("#263746")
const PANDA_DARK := Color("#121C24")
const PANDA_BLUE := Color("#4FC3F7")

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var dead: bool = false
var custom_walk_phase: float = 0.0
var _custom_collision: CollisionShape2D
var _custom_initialized: bool = false


func _ready() -> void:
	super._ready()
	setup_for_custom_level()


func setup_for_custom_level() -> void:
	if _custom_initialized:
		return
	_custom_initialized = true
	if has_meta("explosive_chase_draw") and bool(get_meta("explosive_chase_draw")):
		set_physics_process(true)
		set_process(true)
		dead = false
		is_dead = false
		velocity = Vector2.ZERO
		move_speed = 310.0
		acceleration = 1800.0
		friction = 2200.0
		jump_velocity = -600.0
		gravity = 1450.0
		if has_node("AnimatedSprite2D"):
			var default_sprite: AnimatedSprite2D = get_node("AnimatedSprite2D") as AnimatedSprite2D
			default_sprite.visible = false
		if has_node("CollisionShape2D"):
			_custom_collision = get_node("CollisionShape2D") as CollisionShape2D
			_custom_collision.set_deferred("disabled", true)
		else:
			_custom_collision = CollisionShape2D.new()
			_custom_collision.name = "CollisionShape2D"
			add_child(_custom_collision)
		var panda_capsule: CapsuleShape2D = CapsuleShape2D.new()
		panda_capsule.radius = 13.0
		panda_capsule.height = 52.0
		_custom_collision.shape = panda_capsule
		_custom_collision.position = Vector2.ZERO
		_custom_collision.set_deferred("disabled", false)
		return
	set_physics_process(true)
	set_process(true)
	is_dead = false
	dead = false
	velocity = Vector2.ZERO
	if has_node("AnimatedSprite2D"):
		var default_sprite: AnimatedSprite2D = get_node("AnimatedSprite2D")
		default_sprite.visible = false
	if has_node("CollisionShape2D"):
		_custom_collision = get_node("CollisionShape2D")
		_custom_collision.set_deferred("disabled", true)
	else:
		_custom_collision = CollisionShape2D.new()
		_custom_collision.name = "CollisionShape2D"
		add_child(_custom_collision)
	var capsule := CapsuleShape2D.new()
	capsule.radius = 13.0
	capsule.height = 52.0
	_custom_collision.shape = capsule
	_custom_collision.position = Vector2.ZERO
	_custom_collision.set_deferred("disabled", false)


func _physics_process(delta: float) -> void:
	if dead:
		velocity.y += gravity * delta
		rotation += delta * 4.0
		move_and_slide()
		queue_redraw()
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer = maxf(coyote_timer - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)
	var direction: float = Input.get_axis("move_left", "move_right")
	if absf(direction) > 0.01:
		facing = 1 if direction > 0.0 else -1
		velocity.x = move_toward(velocity.x, direction * move_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.55
	move_and_slide()
	if is_on_floor() and absf(velocity.x) > 30.0:
		custom_walk_phase += absf(velocity.x) * delta * 0.035
	if global_position.y > 850.0:
		die()
	queue_redraw()


func die() -> void:
	if is_dead:
		return
	is_dead = true
	dead = true
	velocity = Vector2(velocity.x * 0.3, -260.0)
	set_physics_process(false)
	if _custom_collision != null:
		_custom_collision.set_deferred("disabled", true)
	died.emit()
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "rotation", -PI * 0.5, 0.28)
	tween.tween_property(self, "scale", Vector2.ONE * 0.6, 0.3)
	tween.tween_property(self, "modulate:a", 0.0, 0.4).set_delay(0.1)


func _draw() -> void:
	_draw_custom_panda()


func _draw_custom_panda() -> void:
	var bob: float = sin(custom_walk_phase) * 1.4 if is_on_floor() and absf(velocity.x) > 20.0 else 0.0
	if not dead:
		draw_circle(Vector2(0.0, 27.0), 10.0, Color(0.0, 0.0, 0.0, 0.15))
	var leg_motion: float = sin(custom_walk_phase) * 3.0
	draw_circle(Vector2(-8.0 + leg_motion, 22.0 + bob), 6.0, PANDA_BLACK)
	draw_circle(Vector2(8.0 - leg_motion, 22.0 + bob), 6.0, PANDA_BLACK)
	draw_circle(Vector2(0.0, 10.0 + bob), 15.0, PANDA_WHITE)
	draw_circle(Vector2(-12.0, 8.0 + bob), 6.0, PANDA_BLACK)
	draw_circle(Vector2(12.0, 8.0 + bob), 6.0, PANDA_BLACK)
	draw_circle(Vector2(-11.0, -17.0 + bob), 7.0, PANDA_BLACK)
	draw_circle(Vector2(11.0, -17.0 + bob), 7.0, PANDA_BLACK)
	draw_circle(Vector2(0.0, -7.0 + bob), 17.0, PANDA_WHITE)
	draw_circle(Vector2(-7.0, -9.0 + bob), 5.2, PANDA_BLACK)
	draw_circle(Vector2(7.0, -9.0 + bob), 5.2, PANDA_BLACK)
	if not dead:
		var look: float = float(facing) * 1.5
		draw_circle(Vector2(-7.0 + look, -9.0 + bob), 2.0, Color.WHITE)
		draw_circle(Vector2(7.0 + look, -9.0 + bob), 2.0, Color.WHITE)
		draw_circle(Vector2(-7.0 + look, -9.0 + bob), 0.9, PANDA_DARK)
		draw_circle(Vector2(7.0 + look, -9.0 + bob), 0.9, PANDA_DARK)
	else:
		for eye_x: float in [-7.0, 7.0]:
			draw_line(Vector2(eye_x - 2.5, -12.0 + bob), Vector2(eye_x + 2.5, -7.0 + bob), PANDA_DARK, 1.8)
			draw_line(Vector2(eye_x + 2.5, -12.0 + bob), Vector2(eye_x - 2.5, -7.0 + bob), PANDA_DARK, 1.8)
	draw_circle(Vector2(0.0, -3.0 + bob), 2.5, PANDA_DARK)
	if not dead:
		draw_arc(Vector2(0.0, -1.0 + bob), 4.0, 0.25, 2.9, 12, PANDA_DARK, 1.3)
	draw_rect(Rect2(Vector2(-10.0, 2.0 + bob), Vector2(20.0, 4.0)), PANDA_BLUE)
