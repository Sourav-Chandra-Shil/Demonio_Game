class_name Level08SpikeChaseController
extends Node2D

signal spike_hit(panda: CharacterBody2D)

const LevelData = preload("res://scripts/levels/level_08.gd")

const SCREEN_WIDTH := 1280.0
const SCREEN_HEIGHT := 720.0
const ROOM_RECT := Rect2(80.0, 180.0, 1130.0, 540.0)
const LOWER_FLOOR_Y := 510.0
const OUTER_COLOR := Color("#71899E")
const INNER_COLOR := Color("#DCEAF4")
const SPIKE_COLOR := Color("#344D63")

const CHASE_TRIGGER_X := 480.0
const LANDING_TOLERANCE := 75.0
const CHASE_SPEED_MULTIPLIER := 1.35
const SPIKE_HEIGHT := 16.0
const SPIKE_WIDTH := 10.0
const SPIKE_CLUSTER_WIDTH := 30.0
const SPIKE_SPACING := 40.0
const SPIKE_SOUND_PATH := "res://assets/audio/spike_shot.wav"
const SPIKE_SOUND_RATE := 22050
const SPIKE_SOUND_DURATION := 0.09

const GAP_LEFT := 975.0
const GAP_RIGHT := 1050.0
const GAP_FLOOR_Y := 320.0
const GAP_TRIGGER_X := 925.0

var player: CharacterBody2D
var spikes: Array[Area2D] = []
var bridge_collision: CollisionShape2D
var chase_started: bool = false
var gap_open: bool = false
var gap_requested: bool = false
var hit_reported: bool = false
var chase_x: float = 80.0
var chase_speed: float = 350.0
var next_spike: int = 0
var initialized: bool = false
var spike_audio: AudioStreamPlayer


func setup(panda: CharacterBody2D, actual_run_speed: float, floor_layer: int) -> void:
	if initialized:
		return
	player = panda
	chase_speed = actual_run_speed * CHASE_SPEED_MULTIPLIER
	z_index = -10
	setup_spike_audio()
	_create_floors(floor_layer)
	create_spike_wave()
	create_hidden_floor(floor_layer)
	initialized = true
	queue_redraw()


func _exit_tree() -> void:
	if is_instance_valid(spike_audio):
		spike_audio.stop()


func _create_floors(floor_layer: int) -> void:
	for floor_rect: Rect2 in LevelData.FLOORS:
		var floor_body := StaticBody2D.new()
		floor_body.name = "Level08Floor_%d" % get_child_count()
		floor_body.position = floor_rect.position + floor_rect.size * 0.5
		floor_body.collision_layer = floor_layer
		floor_body.collision_mask = 0
		var collision := CollisionShape2D.new()
		collision.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = floor_rect.size
		collision.shape = shape
		floor_body.add_child(collision)
		add_child(floor_body)


func create_spike_wave() -> void:
	for floor_rect: Rect2 in LevelData.FLOORS:
		if floor_rect.position.x >= GAP_RIGHT:
			continue
		var spike_x: float = floor_rect.position.x + 4.0
		while spike_x + SPIKE_CLUSTER_WIDTH <= floor_rect.end.x:
			create_spike_cluster(Vector2(spike_x, floor_rect.position.y))
			spike_x += SPIKE_SPACING
	if spikes.is_empty():
		push_error("Level 8 spike wave contains no clusters.")


func setup_spike_audio() -> void:
	var sample_count: int = int(SPIKE_SOUND_RATE * SPIKE_SOUND_DURATION)
	var pcm_data := PackedByteArray()
	pcm_data.resize(sample_count * 2)
	for sample_index in range(sample_count):
		var time: float = float(sample_index) / float(SPIKE_SOUND_RATE)
		var crack_envelope: float = exp(-time / 0.0035)
		var impact_envelope: float = exp(-time / 0.026)
		var tail_envelope: float = exp(-time / 0.052)
		var crack: float = (
			0.10 * sin(TAU * 2400.0 * time)
			+ 0.07 * sin(TAU * 3550.0 * time)
			+ 0.035 * sin(TAU * 5100.0 * time)
		) * crack_envelope
		var impact: float = 0.42 * sin(TAU * 155.0 * time) * impact_envelope
		var tail: float = 0.08 * sin(TAU * 82.0 * time) * tail_envelope
		var pcm_sample: int = int(round(clampf(crack + impact + tail, -0.88, 0.88) * 32767.0))
		pcm_data[sample_index * 2] = pcm_sample & 0xFF
		pcm_data[sample_index * 2 + 1] = (pcm_sample >> 8) & 0xFF

	var spike_stream := AudioStreamWAV.new()
	spike_stream.format = AudioStreamWAV.FORMAT_16_BITS
	spike_stream.mix_rate = SPIKE_SOUND_RATE
	spike_stream.stereo = false
	spike_stream.data = pcm_data
	spike_audio = AudioStreamPlayer.new()
	spike_audio.name = "SpikeShotAudio"
	spike_audio.bus = &"DemonioSFX"
	spike_audio.volume_db = -8.0
	spike_audio.max_polyphony = 4
	spike_audio.stream = spike_stream
	add_child(spike_audio)
	_save_spike_sound_asset(pcm_data)


func _save_spike_sound_asset(pcm_data: PackedByteArray) -> void:
	if FileAccess.file_exists(SPIKE_SOUND_PATH):
		return
	var wave_file := FileAccess.open(SPIKE_SOUND_PATH, FileAccess.WRITE)
	if wave_file == null:
		push_warning("Could not save generated Level 8 spike sound asset.")
		return
	wave_file.store_buffer(PackedByteArray([82, 73, 70, 70]))
	wave_file.store_32(36 + pcm_data.size())
	wave_file.store_buffer(PackedByteArray([87, 65, 86, 69, 102, 109, 116, 32]))
	wave_file.store_32(16)
	wave_file.store_16(1)
	wave_file.store_16(1)
	wave_file.store_32(SPIKE_SOUND_RATE)
	wave_file.store_32(SPIKE_SOUND_RATE * 2)
	wave_file.store_16(2)
	wave_file.store_16(16)
	wave_file.store_buffer(PackedByteArray([100, 97, 116, 97]))
	wave_file.store_32(pcm_data.size())
	wave_file.store_buffer(pcm_data)
	wave_file.close()


func create_spike_cluster(spike_position: Vector2) -> void:
	var area := Area2D.new()
	area.name = "ChaseSpike_%02d" % spikes.size()
	area.position = spike_position
	area.collision_layer = 0
	area.collision_mask = player.collision_layer
	area.monitoring = false
	area.monitorable = false
	area.z_as_relative = false
	area.z_index = 1
	area.hide()
	for triangle_index in range(3):
		var offset_x: float = float(triangle_index) * SPIKE_WIDTH
		var points := PackedVector2Array([
			Vector2(offset_x, 0.0),
			Vector2(offset_x + SPIKE_WIDTH * 0.5, -SPIKE_HEIGHT),
			Vector2(offset_x + SPIKE_WIDTH, 0.0),
		])
		var visual := Polygon2D.new()
		visual.polygon = points
		visual.color = SPIKE_COLOR
		area.add_child(visual)
		var collision := CollisionPolygon2D.new()
		collision.polygon = points
		collision.disabled = true
		area.add_child(collision)
	area.body_entered.connect(_on_spike_body_entered)
	add_child(area)
	spikes.append(area)


func create_hidden_floor(floor_layer: int) -> void:
	var bridge := StaticBody2D.new()
	bridge.name = "HiddenFrontFloor"
	bridge.collision_layer = floor_layer
	bridge.collision_mask = 0
	bridge_collision = CollisionShape2D.new()
	bridge_collision.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(GAP_RIGHT - GAP_LEFT, SCREEN_HEIGHT - GAP_FLOOR_Y)
	bridge_collision.shape = shape
	bridge_collision.position = Vector2(
		(GAP_LEFT + GAP_RIGHT) * 0.5,
		(GAP_FLOOR_Y + SCREEN_HEIGHT) * 0.5
	)
	bridge.add_child(bridge_collision)
	add_child(bridge)


func _physics_process(delta: float) -> void:
	if not initialized or not is_instance_valid(player) or player.is_dead or hit_reported:
		return
	var player_x: float = to_local(player.global_position).x
	update_spike_chase(delta)
	if not gap_requested and player_x >= GAP_TRIGGER_X:
		gap_requested = true
		_open_front_gap()


func update_spike_chase(delta: float) -> void:
	if not is_instance_valid(player) or hit_reported:
		return
	var player_position: Vector2 = to_local(player.global_position)
	if not chase_started:
		if player_position.x >= CHASE_TRIGGER_X \
		and player_position.y >= LOWER_FLOOR_Y - LANDING_TOLERANCE \
		and player.is_on_floor():
			chase_started = true
	if not chase_started:
		return
	chase_x += chase_speed * delta
	while next_spike < spikes.size():
		var spike: Area2D = spikes[next_spike]
		if spike.position.x > chase_x:
			break
		activate_spike(spike)
		next_spike += 1


func activate_spike(spike: Area2D) -> void:
	if spike.visible:
		return
	spike.show()
	spike.set_deferred("monitoring", true)
	for child: Node in spike.get_children():
		var collision := child as CollisionPolygon2D
		if collision != null:
			collision.set_deferred("disabled", false)
	if is_instance_valid(spike_audio):
		spike_audio.play()


func _open_front_gap() -> void:
	if is_instance_valid(bridge_collision):
		bridge_collision.set_deferred("disabled", true)
	gap_open = true
	queue_redraw()


func _on_spike_body_entered(body: Node2D) -> void:
	if body != player or not is_instance_valid(player) or player.is_dead or hit_reported:
		return
	hit_reported = true
	spike_hit.emit(player)


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, SCREEN_WIDTH, SCREEN_HEIGHT), OUTER_COLOR)
	draw_rect(ROOM_RECT, INNER_COLOR)
	for floor_rect: Rect2 in LevelData.FLOORS:
		draw_rect(floor_rect, OUTER_COLOR)
	if not gap_open:
		draw_rect(Rect2(GAP_LEFT, GAP_FLOOR_Y, GAP_RIGHT - GAP_LEFT, SCREEN_HEIGHT - GAP_FLOOR_Y), OUTER_COLOR)
	else:
		draw_rect(Rect2(GAP_LEFT, GAP_FLOOR_Y, GAP_RIGHT - GAP_LEFT, SCREEN_HEIGHT - GAP_FLOOR_Y), INNER_COLOR)