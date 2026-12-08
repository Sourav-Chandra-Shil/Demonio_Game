class_name BrokenStairwayPlayer
extends Player
## Level 8 movement tuning with buffered/coyote jumps for the stair climb.

const STAIR_MOVE_SPEED: float = 285.0
const STAIR_ACCELERATION: float = 2000.0
const STAIR_FRICTION: float = 2400.0
const STAIR_JUMP_FORCE: float = -600.0
const STAIR_GRAVITY: float = 1500.0
const STAIR_MAX_FALL_SPEED: float = 980.0
const STAIR_COYOTE_TIME: float = 0.12
const STAIR_JUMP_BUFFER: float = 0.12

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + STAIR_GRAVITY * delta, STAIR_MAX_FALL_SPEED)
	if is_on_floor():
		_coyote_timer = STAIR_COYOTE_TIME
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = STAIR_JUMP_BUFFER
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)
	var direction: float = Input.get_axis("move_left", "move_right")
	if absf(direction) > 0.01:
		velocity.x = move_toward(velocity.x, direction * STAIR_MOVE_SPEED, STAIR_ACCELERATION * delta)
		facing = 1 if direction > 0.0 else -1
	else:
		velocity.x = move_toward(velocity.x, 0.0, STAIR_FRICTION * delta)
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = STAIR_JUMP_FORCE
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.55
	_update_animation(direction)
	move_and_slide()
