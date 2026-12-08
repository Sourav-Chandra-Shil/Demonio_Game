class_name MovingPlatform
extends AnimatableBody2D
## A floating platform that drifts gently back and forth (or up and down).
## AnimatableBody2D + sync_to_physics carries the panda that stands on it.

var amplitude: float = 10.0
var speed: float = 1.3
var axis: Vector2 = Vector2(0, 1)
var phase: float = 0.0

var _origin: Vector2
var _t: float = 0.0


func _ready() -> void:
	_origin = position
	sync_to_physics = true


func setup(amp: float, spd: float, ax: Vector2, ph: float) -> void:
	amplitude = amp
	speed = spd
	axis = ax
	phase = ph


func _physics_process(delta: float) -> void:
	_t += delta * speed
	position = _origin + axis * (sin(_t + phase) * amplitude)
