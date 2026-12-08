class_name BallTrapPlayer
extends Player
## Predictable movement tuned to the short stepping stones in Level 5.

const BALL_LEVEL_SPEED: float = 180.0
const BALL_LEVEL_ACCELERATION: float = 1600.0
const BALL_LEVEL_FRICTION: float = 5000.0
const STOP_SPEED_EPSILON: float = 12.0
const BALL_LEVEL_JUMP: float = -610.0
const BALL_LEVEL_GRAVITY: float = 1250.0
const BALL_LEVEL_MAX_FALL: float = 950.0
const COYOTE_TIME: float = 0.11
const JUMP_BUFFER_TIME: float = 0.12

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0


func _ready() -> void:
	super._ready()
	velocity = Vector2.ZERO
	set_physics_process(true)
	z_index = 8


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + BALL_LEVEL_GRAVITY * delta, BALL_LEVEL_MAX_FALL)
	else:
		velocity.y = 0.0
	if is_on_floor():
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)
	var direction: float = Input.get_axis("move_left", "move_right")
	if absf(direction) > 0.01:
		velocity.x = move_toward(velocity.x, direction * BALL_LEVEL_SPEED, BALL_LEVEL_ACCELERATION * delta)
		facing = 1 if direction > 0.0 else -1
	else:
		velocity.x = move_toward(velocity.x, 0.0, BALL_LEVEL_FRICTION * delta)
		if absf(velocity.x) < STOP_SPEED_EPSILON:
			velocity.x = 0.0
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = BALL_LEVEL_JUMP
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.55
	_update_animation(direction)
	move_and_slide()
