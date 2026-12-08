class_name FallingFromAboveController
extends Node2D
## Level 9 trampoline platforms with blocks falling from above near the door.

const PLAYER_MASK: int = 1
const BLOCK_SPEED: float = 590.0
const TRAMPOLINE_FORCE: float = -760.0
const TRAMPOLINE_POSITIONS: Array[Vector2] = [Vector2(145.0, 405.0), Vector2(350.0, 482.0), Vector2(575.0, 402.0), Vector2(800.0, 382.0), Vector2(1010.0, 382.0)]
const PLATFORM_COLOR: Color = Color("#607B89")
const PLATFORM_TOP: Color = Color("#CAD7DD")
const PLATFORM_DARK: Color = Color("#3B515D")
const TRAMPOLINE_BASE: Color = Color("#3D5662")
const TRAMPOLINE_PAD: Color = Color("#65C7EF")
const TRAMPOLINE_LIGHT: Color = Color("#D7EFF8")
const BLOCK_COLOR: Color = Color("#526D79")
const BLOCK_TOP: Color = Color("#AFC2CB")
const BLOCK_DANGER: Color = Color("#62C7F0")
const FALLING_BLOCK_SIZE: Vector2 = Vector2(58.0, 58.0)
const BLOCK_SPAWNS: Array[Vector2] = [Vector2(875.0, -70.0), Vector2(940.0, -105.0), Vector2(1005.0, -80.0), Vector2(1070.0, -115.0), Vector2(1135.0, -90.0), Vector2(850.0, -120.0), Vector2(915.0, -150.0), Vector2(1080.0, -165.0), Vector2(980.0, -180.0), Vector2(1050.0, -210.0), Vector2(900.0, -240.0)]
const HAZARD_COLOR: Color = Color("#425966")
const HAZARD_LIGHT: Color = Color("#AFC1CA")
const HAZARD_BLUE: Color = Color("#65C7F0")

var player: Player
var door: ExitDoor
var hint_label: Label
var platforms: Array[StaticBody2D] = []
var platform_sizes: Array[Vector2] = []
var trampolines: Array[Area2D] = []
var trampoline_compression: Array[float] = []
var trigger_started: bool = false
var attack_started: bool = false
var level_complete: bool = false
var falling_obstacles: Array[Area2D] = []


func _ready() -> void:
	_create_platform(Vector2(105.0, 125.0), Vector2(150.0, 42.0))
	_create_platform(Vector2(145.0, 530.0), Vector2(90.0, 220.0))
	_create_platform(Vector2(335.0, 510.0), Vector2(310.0, 42.0))
	_create_platform(Vector2(560.0, 430.0), Vector2(280.0, 42.0))
	# Raised landing ledge carries Panda directly to the door from the final trampoline.
	_create_platform(Vector2(1110.0, 388.0), Vector2(340.0, 42.0))
	# Added final bounce pad extends the climb from the middle platform to the door landing.
	for trampoline_pos: Vector2 in TRAMPOLINE_POSITIONS:
		_create_trampoline(trampoline_pos)
	_create_trigger()
	queue_redraw()


func _create_platform(pos: Vector2, size: Vector2) -> void:
	var platform: StaticBody2D = StaticBody2D.new()
	platform.position = pos
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	platform.add_child(collision)
	add_child(platform)
	platforms.append(platform)
	platform_sizes.append(size)


func _create_trampoline(pos: Vector2) -> void:
	var trampoline: Area2D = Area2D.new()
	trampoline.position = pos
	trampoline.collision_layer = 0
	trampoline.collision_mask = PLAYER_MASK
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(54.0, 20.0)
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	trampoline.add_child(collision)
	trampoline.body_entered.connect(_on_trampoline_body_entered)
	add_child(trampoline)
	trampolines.append(trampoline)
	trampoline_compression.append(0.0)


func _on_trampoline_body_entered(body: Node2D) -> void:
	if body != player or player == null or player.is_dead or level_complete:
		return
	if player.velocity.y < -30.0:
		return
	player.velocity.y = TRAMPOLINE_FORCE
	var pad_index: int = -1
	for candidate_index: int in range(trampolines.size()):
		if trampolines[candidate_index].overlaps_body(player):
			pad_index = candidate_index
			break
	if pad_index >= 0:
		trampoline_compression[pad_index] = 1.0
	if hint_label != null:
		hint_label.text = "BOING! Keep climbing!"


func _create_trigger() -> void:
	var trigger: Area2D = Area2D.new()
	trigger.name = "ObstacleFallTrigger"
	trigger.position = Vector2(1060.0, 330.0)
	trigger.collision_layer = 0
	trigger.collision_mask = PLAYER_MASK
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(130.0, 300.0)
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	trigger.add_child(collision)
	trigger.body_entered.connect(_on_trigger_body_entered)
	add_child(trigger)


func _on_trigger_body_entered(body: Node2D) -> void:
	if body != player or trigger_started:
		return
	trigger_started = true
	if hint_label != null:
		hint_label.text = "BLOCKS FALLING! MOVE!"
	_start_falling_wave()


func _start_falling_wave() -> void:
	if attack_started:
		return
	attack_started = true
	for block_position: Vector2 in BLOCK_SPAWNS:
		if _attack_interrupted():
			return
		_spawn_block(block_position)
		await get_tree().create_timer(0.42, false).timeout
		if _attack_interrupted():
			return


func _attack_interrupted() -> bool:
	return not is_inside_tree() or player == null or player.is_dead or player.is_queued_for_deletion() or level_complete


func _spawn_block(block_position: Vector2) -> void:
	if _attack_interrupted():
		return
	var block: Area2D = Area2D.new()
	block.position = block_position
	block.set_meta("velocity_y", BLOCK_SPEED)
	block.collision_layer = 0
	block.collision_mask = PLAYER_MASK
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = FALLING_BLOCK_SIZE
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	block.add_child(collision)
	block.body_entered.connect(_on_obstacle_body_entered)
	add_child(block)
	falling_obstacles.append(block)


func _on_obstacle_body_entered(body: Node2D) -> void:
	if level_complete or body != player or player == null or player.is_dead:
		return
	# Do not punish the player in the door's immediate approach zone.
	if player.global_position.x >= 1090.0:
		return
	player.die()


func stop_for_door() -> void:
	level_complete = true
	if player != null and is_instance_valid(player):
		player.velocity = Vector2.ZERO


func _physics_process(delta: float) -> void:
	for pad_index: int in range(trampoline_compression.size()):
		trampoline_compression[pad_index] = move_toward(trampoline_compression[pad_index], 0.0, delta * 6.0)
	for obstacle: Area2D in falling_obstacles:
		if not is_instance_valid(obstacle):
			continue
		if level_complete:
			obstacle.queue_free()
			continue
		var speed: float = float(obstacle.get_meta("velocity_y", BLOCK_SPEED))
		speed += 420.0 * delta
		obstacle.set_meta("velocity_y", speed)
		obstacle.position.y += speed * delta
		if obstacle.position.y > 820.0:
			obstacle.queue_free()
		elif obstacle.position.y > 315.0 and obstacle.position.x >= 1090.0:
			# Keep the doorway and its landing spot safely clear.
			obstacle.queue_free()
	queue_redraw()


func _draw() -> void:
	for platform_index: int in range(platforms.size()):
		var size: Vector2 = platform_sizes[platform_index]
		var rect: Rect2 = Rect2(platforms[platform_index].position - size * 0.5, size)
		draw_rect(rect, PLATFORM_COLOR)
		draw_rect(Rect2(rect.position, Vector2(size.x, 6.0)), PLATFORM_TOP)
		draw_rect(Rect2(Vector2(rect.position.x, rect.end.y - 5.0), Vector2(size.x, 5.0)), PLATFORM_DARK)
	for pad_index: int in range(trampolines.size()):
		var pad_pos: Vector2 = trampolines[pad_index].position
		var compression: float = trampoline_compression[pad_index] * 5.0
		draw_rect(Rect2(pad_pos + Vector2(-28.0, -7.0 + compression), Vector2(56.0, 14.0 - compression)), TRAMPOLINE_BASE)
		draw_rect(Rect2(pad_pos + Vector2(-23.0, -13.0 + compression), Vector2(46.0, 8.0 - compression * 0.5)), TRAMPOLINE_PAD)
		draw_rect(Rect2(pad_pos + Vector2(-15.0, -11.0 + compression), Vector2(30.0, 2.0)), TRAMPOLINE_LIGHT)
	for obstacle: Area2D in falling_obstacles:
		if not is_instance_valid(obstacle):
			continue
		var center: Vector2 = obstacle.position
		draw_set_transform(center, obstacle.rotation)
		var obstacle_size: Vector2 = FALLING_BLOCK_SIZE
		var rect: Rect2 = Rect2(-obstacle_size * 0.5, obstacle_size)
		draw_rect(Rect2(rect.position - Vector2(4.0, 4.0), rect.size + Vector2(8.0, 8.0)), Color(HAZARD_BLUE.r, HAZARD_BLUE.g, HAZARD_BLUE.b, 0.10))
		draw_rect(rect, BLOCK_COLOR)
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, 7.0)), BLOCK_TOP)
		draw_rect(Rect2(rect.position + Vector2(8.0, 17.0), Vector2(rect.size.x - 16.0, 5.0)), HAZARD_BLUE)
		draw_set_transform(Vector2.ZERO)
