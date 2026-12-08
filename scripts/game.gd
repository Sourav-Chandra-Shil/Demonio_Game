class_name Game
extends Node2D
## Runs the 12-level troll-platformer: builds each level from Levels data,
## respawns the current level on death, advances at the exit door, and shows a
## win screen after the final level.

@onready var level_root: Node2D = $Level
@onready var level_label: Label = $HUD/LevelLabel
@onready var win_label: Label = $HUD/WinLabel
@onready var bg_texture_rect: TextureRect = $BgLayer/Background
@onready var bg_overlay: ColorRect = $BgLayer/Overlay

var _levels: Array = []
var _index: int = 0
var _current: Node2D
var _player: Player
var _door: ExitDoor
var _busy: bool = false
var _pending: Array = []

# UI-only additions. The original Levels and LevelBuilder stay unchanged.
const MENU_SCRIPT = preload("res://scripts/ui/demonio_ui.gd")
var _menu: CanvasLayer
var _playing: bool = false
var _run_serial: int = 0
var _run_deaths: int = 0
var _run_seconds: float = 0.0


func _ready() -> void:
	_levels = Levels.all()
	$HUD.hide()
	_menu = MENU_SCRIPT.new()
	_menu.name = "DemonioUI"
	add_child(_menu)
	_menu.call("configure_levels", _levels)
	_menu.connect("start_level_requested", _start_selected_level)
	_menu.connect("restart_requested", _restart_from_ui)
	_menu.connect("back_to_levels_requested", _return_to_level_select)


# LEVEL SELECT — load the original level by its original index.
func _start_selected_level(index: int) -> void:
	if index < 0 or index >= _levels.size():
		return
	if index >= int(_menu.call("get_unlocked_level")):
		return
	_playing = true
	_run_deaths = 0
	_run_seconds = 0.0
	$HUD.show()
	_menu.call("show_gameplay")
	_load_level(index)


# GAMEPLAY RESTART / PLAY AGAIN — rebuild the same original level.
func _restart_from_ui() -> void:
	if not _playing:
		return
	_run_deaths += 1
	_menu.call("show_gameplay")
	_load_level(_index)


# GAMEPLAY BACK — remove only the active level instance.
func _return_to_level_select() -> void:
	_playing = false
	_run_serial += 1
	_pending.clear()
	_busy = false
	_clear_current_level()
	$HUD.hide()
	_menu.call("show_level_select")


func _clear_current_level() -> void:
	if is_instance_valid(_current):
		level_root.remove_child(_current)
		_current.queue_free()
	_current = null
	_player = null
	_door = null
	# Existing LevelBuilder adds this HUD label on Level 6; avoid duplicates.
	var extra := $HUD.get_node_or_null("ExplosiveChaseControls")
	if extra != null:
		$HUD.remove_child(extra)
		extra.queue_free()


func _process(delta: float) -> void:
	if _playing and not _busy:
		_run_seconds += delta


func _load_level(index: int) -> void:
	_run_serial += 1
	_index = index
	_busy = false
	win_label.visible = false

	_clear_current_level()
	if index == 0:
		_current = preload("res://scenes/levels/level_01.tscn").instantiate() as Node2D
	else:
		_current = Node2D.new()
	_current.name = "CurrentLevel"
	level_root.add_child(_current)

	$HUD/HintLabel.position = Vector2(20, 58)
	$HUD/HintLabel.size = Vector2(1240, 30)
	$HUD/HintLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	$HUD/HintLabel.add_theme_font_size_override("font_size", 18)
	level_label.position = Vector2(20, 16)
	level_label.add_theme_font_size_override("font_size", 26)
	var data: Dictionary = _levels[index]
	# Level 1 supplies its own corridor colour; preserve the established colour elsewhere.
	bg_texture_rect.visible = false
	bg_overlay.visible = true
	if index == 1:
		bg_overlay.color = Color(data.get("level_background_color", Color("#71899E")))
	elif index == 0:
		var art_data: Dictionary = data.get("level_room_art", {})
		bg_overlay.color = Color(art_data.get("outer_color", data.get("level_background_color", Color("#71899E"))))
	else:
		bg_overlay.color = Color("#8499A6")
	var built: Dictionary
	if index == 0:
		built = _current.call("build_level", data)
	else:
		built = LevelBuilder.build(data, _current, index)
	_player = built.get("player") as Player
	_door = built.get("door") as ExitDoor
	if not is_instance_valid(_player):
		push_error("Level failed to initialize its Player.")
		return
	if not is_instance_valid(_door):
		push_error("Level failed to initialize its ExitDoor.")
		return
	if not _player.died.is_connected(_on_player_died):
		_player.died.connect(_on_player_died)
	if bool(data.get("level_08_spike_chase", false)):
		var spike_chase_controller: Node = _current.get_node_or_null("Level08SpikeChaseController")
		var spike_hit_callback: Callable = Callable(self, "_on_level_08_spike_hit")
		if spike_chase_controller != null and not spike_chase_controller.is_connected("spike_hit", spike_hit_callback):
			spike_chase_controller.connect("spike_hit", spike_hit_callback)
	if bool(data.get("level_09_spike_escape", false)):
		var spike_escape_controller: Node = _current.get_node_or_null("Level09SpikeEscapeController")
		var spike_hit_callback: Callable = Callable(self, "_on_level_09_spike_hit")
		if spike_escape_controller != null and not spike_escape_controller.is_connected("spike_hit", spike_hit_callback):
			spike_escape_controller.connect("spike_hit", spike_hit_callback)
	if _door is CustomExitDoor:
		var custom_door := _door as CustomExitDoor
		if not custom_door.animation_finished.is_connected(_on_door_reached):
			custom_door.animation_finished.connect(_on_door_reached)
	else:
		if not _door.reached.is_connected(_on_door_reached):
			_door.reached.connect(_on_door_reached)

	_pending.clear()
	for node in _current.get_children():
		if node.has_method("spring"):
			_pending.append([float(node.get("trigger_x")), node])

	level_label.text = String(data.get("custom_title", "Level %d / %d  -  %s" % [index + 1, _levels.size(), data.name]))
	$HUD/HintLabel.text = String(data.get("custom_hint", "A / D or arrows to move  -  Space to jump  -  R to restart level"))


func _physics_process(_delta: float) -> void:
	# Spring each trap once, as the panda's x passes its trigger.
	if not _playing or _player == null or not is_instance_valid(_player) or _player.is_dead:
		return
	var px: float = _player.global_position.x
	for i in range(_pending.size() - 1, -1, -1):
		if px > float(_pending[i][0]):
			var trap: Node = _pending[i][1]
			_pending.remove_at(i)
			if is_instance_valid(trap):
				trap.call("spring")


func _on_custom_door_reached() -> void:
	_on_door_reached()


func _on_player_died() -> void:
	if _busy or not _playing:
		return
	_busy = true
	_run_deaths += 1
	_menu.call("play_death_sound")
	var serial := _run_serial
	var restart_delay: float = 0.50
	await get_tree().create_timer(restart_delay, false).timeout
	if _playing and serial == _run_serial:
		_load_level(_index)


func _on_level_08_spike_hit(panda: CharacterBody2D) -> void:
	if not is_instance_valid(_player) or panda != _player or _player.is_dead:
		return
	_player.die()


func _on_level_09_spike_hit(panda: CharacterBody2D) -> void:
	if not is_instance_valid(_player) or panda != _player or _player.is_dead:
		return
	_player.die()


func _on_door_reached() -> void:
	if _busy or not _playing:
		return
	_busy = true
	# Record progress only after the original real-door completion signal.
	_menu.call("record_completion", _index, _run_deaths, _run_seconds)
	if bool(_levels[_index].get("end_game_on_exit", false)):
		win_label.text = "YOU ESCAPED!"
		win_label.visible = true
		return
	call_deferred("_advance")


func _advance() -> void:
	if not _playing or not _busy:
		return
	if _index + 1 < _levels.size():
		_run_deaths = 0
		_run_seconds = 0.0
		_load_level(_index + 1)
	else:
		win_label.text = "YOU WIN!"
		win_label.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if _playing and event.is_action_pressed("restart"):
		_restart_from_ui()
