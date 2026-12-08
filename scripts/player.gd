class_name Player
extends CharacterBody2D
## Tiny panda hero for the troll platformer: run, jump, and die on hazards.

signal died

const SPEED := 180.0
const JUMP_VELOCITY := -480.0
const GRAVITY := 1100.0
const ACCEL := 1600.0
const FRICTION := 1900.0
const SPRITE_SCALE := 2.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collider: CollisionShape2D = $CollisionShape2D

var facing: int = 1
var is_dead: bool = false
var speed_override: float = SPEED
var acceleration_override: float = ACCEL
var air_friction_override: float = FRICTION
var gravity_override: float = GRAVITY
var jump_velocity_override: float = JUMP_VELOCITY
var death_explosion: bool = false
var left_limit: float = -INF
var right_limit: float = INF


func _ready() -> void:
	# The panda art sits in the middle of its 32x32 frame; scale it up a little
	# and grow the hitbox to match so it still stands on the floor properly.
	sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	# The panda art sits off-centre in its frame (its feet are ~14px below the
	# origin at scale 1), so grow the hitbox with the art and line the bottom of
	# the hitbox up with the art's feet so the panda stands flush on the floor.
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(22.0, 34.0)
	collider.shape = rect
	collider.position = Vector2(0.0, 14.0 * SPRITE_SCALE - 17.0)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if not is_on_floor():
		velocity.y += gravity_override * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity_override

	var direction: float = Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * speed_override, acceleration_override * delta)
		facing = 1 if direction > 0.0 else -1
	else:
		var active_friction: float = FRICTION if is_on_floor() else air_friction_override
		velocity.x = move_toward(velocity.x, 0.0, active_friction * delta)

	_update_animation(direction)
	move_and_slide()

	if position.x < left_limit:
		position.x = left_limit
		if velocity.x < 0.0:
			velocity.x = 0.0
	elif position.x > right_limit:
		position.x = right_limit
		if velocity.x > 0.0:
			velocity.x = 0.0


func _update_animation(direction: float) -> void:
	if not is_on_floor():
		sprite.play("jump")
	elif direction != 0.0:
		sprite.play("walk")
	else:
		sprite.play("idle")
	sprite.flip_h = facing < 0


func die() -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	collider.set_deferred("disabled", true)
	if death_explosion:
		sprite.visible = false
		_spawn_level1_death_effect()
		died.emit()
		return

	# Existing death behavior for Levels 2–12.
	died.emit()
	sprite.play("jump")
	var base: Vector2 = sprite.scale
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "rotation", -PI * 0.5, 0.28)
	tween.tween_property(sprite, "scale", base * 0.6, 0.3)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.4).set_delay(0.1)


func _spawn_level1_death_effect() -> void:
	var effect := Node2D.new()
	effect.name = "PandaDeathExplosion"
	effect.position = global_position
	get_parent().add_child(effect)

	var colors: Array[Color] = [
		Color("#263746"),
		Color("#EDF2F5"),
		Color("#4FC3F7"),
		Color("#71899E"),
	]
	for i in range(18):
		var particle := Polygon2D.new()
		var radius: float = randf_range(3.0, 7.0)
		particle.polygon = PackedVector2Array([
			Vector2(-radius, -radius * 0.55),
			Vector2(radius * 0.55, -radius),
			Vector2(radius, radius * 0.45),
			Vector2(-radius * 0.45, radius),
		])
		particle.color = colors[i % colors.size()]
		particle.position = Vector2.ZERO
		effect.add_child(particle)
		var angle: float = TAU * float(i) / 18.0 + randf_range(-0.18, 0.18)
		var distance: float = randf_range(28.0, 58.0)
		var target: Vector2 = Vector2(cos(angle), sin(angle)) * distance
		var particle_tween := create_tween()
		particle_tween.set_parallel(true)
		particle_tween.tween_property(particle, "position", target, 0.22) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		particle_tween.tween_property(particle, "modulate:a", 0.0, 0.20).set_delay(0.05)

	for i in range(5):
		var dust := Polygon2D.new()
		dust.polygon = PackedVector2Array([Vector2(-8, -4), Vector2(4, -8), Vector2(9, 2), Vector2(2, 8), Vector2(-9, 5)])
		dust.color = Color("#AABAC4")
		dust.modulate.a = 0.65
		dust.position = Vector2(randf_range(-12.0, 12.0), randf_range(4.0, 12.0))
		effect.add_child(dust)
		var dust_target: Vector2 = dust.position + Vector2(randf_range(-18.0, 18.0), randf_range(-18.0, -4.0))
		var dust_tween := create_tween()
		dust_tween.set_parallel(true)
		dust_tween.tween_property(dust, "position", dust_target, 0.24).set_trans(Tween.TRANS_SINE)
		dust_tween.tween_property(dust, "scale", Vector2(1.6, 1.2), 0.24)
		dust_tween.tween_property(dust, "modulate:a", 0.0, 0.24)

	get_tree().create_timer(0.26, false).timeout.connect(effect.queue_free)
