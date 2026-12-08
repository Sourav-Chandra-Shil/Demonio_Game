class_name ReverseBlocksPlayer
extends Player
## Uses the game's original panda art with the supplied Level 3 movement values.

const LEVEL_SPEED: float = 230.0
const LEVEL_ACCELERATION: float = 1900.0
const LEVEL_FRICTION: float = 2300.0
const LEVEL_JUMP: float = -520.0
const LEVEL_GRAVITY: float = 1450.0
const LEVEL_MAX_FALL_SPEED: float = 950.0
const COYOTE_TIME: float = 0.11
const JUMP_BUFFER_TIME: float = 0.12

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0


func _ready() -> void:
	super._ready()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + LEVEL_GRAVITY * delta, LEVEL_MAX_FALL_SPEED)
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
		velocity.x = move_toward(velocity.x, direction * LEVEL_SPEED, LEVEL_ACCELERATION * delta)
		facing = 1 if direction > 0.0 else -1
	else:
		velocity.x = move_toward(velocity.x, 0.0, LEVEL_FRICTION * delta)
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = LEVEL_JUMP
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.55
	_update_animation(direction)
	move_and_slide()
