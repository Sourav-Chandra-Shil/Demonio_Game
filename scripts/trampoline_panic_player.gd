class_name TrampolinePanicPlayer
extends Player
## Level 10 movement feel, while retaining the project's panda sprite and death behavior.

const PANIC_SPEED: float = 315.0
const PANIC_ACCELERATION: float = 1950.0
const PANIC_FRICTION: float = 2300.0
const PANIC_JUMP_VELOCITY: float = -520.0
const PANIC_GRAVITY: float = 1450.0
const PANIC_MAX_FALL_SPEED: float = 980.0
const COYOTE_TIME: float = 0.11
const JUMP_BUFFER_TIME: float = 0.12

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + PANIC_GRAVITY * delta, PANIC_MAX_FALL_SPEED)
	else:
		_coyote_timer = COYOTE_TIME
	if not is_on_floor():
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = PANIC_JUMP_VELOCITY
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.55
	var direction: float = Input.get_axis("move_left", "move_right")
	if absf(direction) > 0.01:
		velocity.x = move_toward(velocity.x, direction * PANIC_SPEED, PANIC_ACCELERATION * delta)
		facing = 1 if direction > 0.0 else -1
	else:
		velocity.x = move_toward(velocity.x, 0.0, PANIC_FRICTION * delta)
	_update_animation(direction)
	move_and_slide()
	if global_position.y > 850.0:
		die()
