class_name FloatingPlatform
extends AnimatableBody2D
## Gently levitating platform with cool blue-grey trim and glow.

var platform_size: Vector2 = Vector2(110.0, 28.0)
var amplitude: float = 50.0
var speed: float = 1.25
var phase: float = 0.0
var _origin: Vector2 = Vector2.ZERO
var _elapsed: float = 0.0

const BODY_COLOR := Color("#6B8596")
const TOP_COLOR := Color("#C7D3DA")
const GLOW_COLOR := Color("#8BC7EA")
const DARK_COLOR := Color("#425764")


func setup(size: Vector2, motion_amplitude: float, motion_speed: float, start_phase: float) -> void:
	platform_size = size
	amplitude = motion_amplitude
	speed = motion_speed
	phase = start_phase


func _ready() -> void:
	sync_to_physics = true
	_origin = position
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = platform_size
	collision.shape = shape
	add_child(collision)
	queue_redraw()


func _physics_process(delta: float) -> void:
	_elapsed += delta * speed
	position = _origin + Vector2(sin(_elapsed + phase) * amplitude, 0.0)


func _draw() -> void:
	var rect: Rect2 = Rect2(-platform_size * 0.5, platform_size)
	draw_rect(Rect2(rect.position - Vector2(3.0, 3.0), rect.size + Vector2(6.0, 6.0)), Color(GLOW_COLOR, 0.10))
	draw_rect(rect, BODY_COLOR)
	draw_rect(Rect2(rect.position, Vector2(platform_size.x, 6.0)), TOP_COLOR)
	draw_rect(Rect2(Vector2(rect.position.x, rect.end.y - 5.0), Vector2(platform_size.x, 5.0)), DARK_COLOR)
	draw_rect(Rect2(Vector2(rect.position.x + 12.0, rect.position.y + 11.0), Vector2(platform_size.x - 24.0, 3.0)), GLOW_COLOR)
