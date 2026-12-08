class_name Level09SpikeEscapeController
extends Node2D

signal spike_hit(panda: CharacterBody2D)

const LevelData = preload("res://scripts/levels/level_09.gd")

const SCREEN_WIDTH := 1280.0
const SCREEN_HEIGHT := 720.0
const ROOM_LEFT := 80.0
const ROOM_RIGHT := 1240.0
const FLOOR_Y := 435.0
const MAIN_FLOOR_RIGHT := 1120.0
const SAFE_LEFT := 1120.0
const SAFE_RIGHT := 1210.0
const SAFE_FLOOR_Y := 535.0
const OUTER_COLOR := Color("#71899E")
const INNER_COLOR := Color("#DCEAF4")
const SPIKE_COLOR := Color("#344D63")

const WAVE_ONE_TRIGGER_X := 640.0
const WAVE_TWO_TRIGGER_X := 1040.0
const WAVE_SPEED := 210.0
const WAVE_TRAIL_WIDTH := 280.0
const WAVE_TWO_START_X := 1160.0

const SPIKE_HEIGHT := 16.0
const SPIKE_WIDTH := 10.0
const SPIKE_CLUSTER_WIDTH := 30.0
const SPIKE_SPACING := 40.0
const SPIKE_SOUND_RATE := 22050
const SPIKE_SOUND_DURATION := 0.09

const GAP_LEFT := 515.0
const GAP_RIGHT := 590.0
const GAP_TRIGGER_X := 650.0

var player: CharacterBody2D
var spikes: Array[Area2D] = []
var bridge_collision: CollisionShape2D
var spike_audio: AudioStreamPlayer

var wave_one_started: bool = false
var wave_one_finished: bool = false
var wave_two_started: bool = false
var wave_two_finished: bool = false
var gap_open: bool = false
var hit_reported: bool = false
var initialized: bool = false

var wave_head_x: float = ROOM_LEFT
var next_activate_index: int = 0
var next_deactivate_index: int = 0


func setup(panda: CharacterBody2D, _actual_run_speed: float, floor_layer: int) -> void:
	if initialized:
		return
	player = panda
	z_index = -10
	setup_spike_audio()
	_create_floor_geometry(floor_layer)
	_create_spike_wave()
	bridge_collision = _create_bridge(GAP_LEFT, GAP_RIGHT, floor_layer, "HiddenBridge")
	initialized = true
	queue_redraw()


func _exit_tree() -> void:
	if is_instance_valid(spike_audio):
		spike_audio.stop()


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


func _create_floor_geometry(floor_layer: int) -> void:
	for floor_rect: Rect2 in LevelData.FLOORS:
		var floor_body := StaticBody2D.new()
		floor_body.name = "Level09Floor_%02d" % get_child_count()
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


func _create_bridge(left_x: float, right_x: float, floor_layer: int, bridge_name: String) -> CollisionShape2D:
	var bridge := StaticBody2D.new()
	bridge.name = bridge_name
	bridge.collision_layer = floor_layer
	bridge.collision_mask = 0
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(right_x - left_x, SCREEN_HEIGHT - FLOOR_Y)
	collision.shape = shape
	collision.position = Vector2((left_x + right_x) * 0.5, (FLOOR_Y + SCREEN_HEIGHT) * 0.5)
	bridge.add_child(collision)
	add_child(bridge)
	return collision


func _create_spike_wave() -> void:
	var spike_x: float = ROOM_LEFT + 4.0
	while spike_x + SPIKE_CLUSTER_WIDTH <= MAIN_FLOOR_RIGHT:
		_create_spike_cluster(Vector2(spike_x, FLOOR_Y))
		spike_x += SPIKE_SPACING
	if spikes.is_empty():
		push_error("Level 9 spike wave contains no clusters.")


func _create_spike_cluster(spike_position: Vector2) -> void:
	var area := Area2D.new()
	area.name = "EscapeSpike_%02d" % spikes.size()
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


func _physics_process(delta: float) -> void:
	if not initialized or not is_instance_valid(player) or player.is_dead or hit_reported:
		return
	var player_x: float = to_local(player.global_position).x

	if not wave_one_started and player_x <= WAVE_ONE_TRIGGER_X:
		wave_one_started = true
		wave_head_x = ROOM_LEFT
		next_activate_index = 0
		next_deactivate_index = 0

	if wave_one_started and not wave_one_finished:
		wave_one_finished = _advance_wave(delta, 1)

	if wave_one_finished and not wave_two_started and player_x <= WAVE_TWO_TRIGGER_X:
		wave_two_started = true
		wave_head_x = WAVE_TWO_START_X
		next_activate_index = spikes.size() - 1
		next_deactivate_index = spikes.size() - 1

	if wave_two_started and not wave_two_finished:
		wave_two_finished = _advance_wave(delta, -1)

	if wave_two_started and not gap_open and player_x <= GAP_TRIGGER_X:
		_open_hidden_gap()


func _advance_wave(delta: float, direction: int) -> bool:
	wave_head_x += float(direction) * WAVE_SPEED * delta
	var wave_tail_x: float = wave_head_x - float(direction) * WAVE_TRAIL_WIDTH
	while next_activate_index >= 0 and next_activate_index < spikes.size():
		var spike: Area2D = spikes[next_activate_index]
		if (direction > 0 and spike.position.x > wave_head_x) or (direction < 0 and spike.position.x < wave_head_x):
			break
		_activate_spike(spike)
		next_activate_index += direction
	while (next_deactivate_index - next_activate_index) * direction < 0:
		var old_spike: Area2D = spikes[next_deactivate_index]
		if (direction > 0 and old_spike.position.x > wave_tail_x) or (direction < 0 and old_spike.position.x < wave_tail_x):
			break
		_deactivate_spike(old_spike)
		next_deactivate_index += direction
	return next_deactivate_index < 0 or next_deactivate_index >= spikes.size()


func _is_over_open_gap(spike: Area2D) -> bool:
	return gap_open and spike.position.x + SPIKE_CLUSTER_WIDTH > GAP_LEFT and spike.position.x < GAP_RIGHT


func _activate_spike(spike: Area2D) -> void:
	if spike.visible or _is_over_open_gap(spike):
		return
	spike.show()
	spike.set_deferred("monitoring", true)
	for child: Node in spike.get_children():
		var collision := child as CollisionPolygon2D
		if collision != null:
			collision.set_deferred("disabled", false)
	if is_instance_valid(spike_audio):
		spike_audio.play()


func _deactivate_spike(spike: Area2D) -> void:
	if not spike.visible:
		return
	spike.hide()
	spike.set_deferred("monitoring", false)
	for child: Node in spike.get_children():
		var collision := child as CollisionPolygon2D
		if collision != null:
			collision.set_deferred("disabled", true)


func _open_hidden_gap() -> void:
	gap_open = true
	if is_instance_valid(bridge_collision):
		bridge_collision.set_deferred("disabled", true)
	for spike: Area2D in spikes:
		if _is_over_open_gap(spike):
			_deactivate_spike(spike)
	queue_redraw()


func _on_spike_body_entered(body: Node2D) -> void:
	if body != player or not is_instance_valid(player) or player.is_dead or hit_reported or not player.is_physics_processing():
		return
	hit_reported = true
	spike_hit.emit(player)


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, SCREEN_WIDTH, SCREEN_HEIGHT), OUTER_COLOR)
	draw_rect(Rect2(ROOM_LEFT, 285.0, ROOM_RIGHT - ROOM_LEFT, 150.0), INNER_COLOR)
	draw_rect(Rect2(80.0, 235.0, 185.0, 200.0), INNER_COLOR)
	draw_rect(Rect2(SAFE_LEFT, FLOOR_Y, SAFE_RIGHT - SAFE_LEFT, SAFE_FLOOR_Y - FLOOR_Y), INNER_COLOR)
	for floor_rect: Rect2 in LevelData.FLOORS:
		draw_rect(floor_rect, OUTER_COLOR)
	if not gap_open:
		draw_rect(Rect2(GAP_LEFT, FLOOR_Y, GAP_RIGHT - GAP_LEFT, SCREEN_HEIGHT - FLOOR_Y), OUTER_COLOR)
	else:
		draw_rect(Rect2(GAP_LEFT, FLOOR_Y, GAP_RIGHT - GAP_LEFT, SCREEN_HEIGHT - FLOOR_Y), INNER_COLOR)
