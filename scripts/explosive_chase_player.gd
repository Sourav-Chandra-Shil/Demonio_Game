class_name ExplosiveChasePlayer
extends Player
## Level 6 controls while keeping the project's standard panda sprite.

const CHASE_MOVE_SPEED: float = 315.0
const CHASE_ACCELERATION: float = 1900.0
const CHASE_FRICTION: float = 2300.0
const CHASE_JUMP_FORCE: float = -560.0
const CHASE_GRAVITY: float = 1350.0
const CHASE_MAX_FALL_SPEED: float = 950.0
const CHASE_COYOTE_TIME: float = 0.11
const CHASE_JUMP_BUFFER: float = 0.12

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0


func _ready() -> void:
	super._ready()
	sprite.scale = Vector2(1.7, 1.7)
	collider.shape = RectangleShape2D.new()
	(collider.shape as RectangleShape2D).size = Vector2(20.0, 30.0)
	collider.position = Vector2(0.0, 14.0 * 1.7 - 15.0)
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + CHASE_GRAVITY * delta, CHASE_MAX_FALL_SPEED)
	if is_on_floor():
		_coyote_timer = CHASE_COYOTE_TIME
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = CHASE_JUMP_BUFFER
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)
	var direction: float = Input.get_axis("move_left", "move_right")
	if absf(direction) > 0.01:
		facing = 1 if direction > 0.0 else -1
		velocity.x = move_toward(velocity.x, direction * CHASE_MOVE_SPEED, CHASE_ACCELERATION * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, CHASE_FRICTION * delta)
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = CHASE_JUMP_FORCE
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.55
	_update_animation(direction)
	move_and_slide()
