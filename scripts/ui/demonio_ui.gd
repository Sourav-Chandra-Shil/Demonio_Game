extends CanvasLayer
## Menu overlay for the original Game scene; never replaces the level builder.

signal start_level_requested(index: int)
signal restart_requested
signal back_to_levels_requested

const SAVE_PATH = "user://demonio_ui_profiles_v1.cfg"
const PANDA = preload("res://assets/generated/panda_base.png")
const MUSIC = preload("res://assets/ui/demonio_music.wav")
const CLICK = preload("res://assets/ui/demonio_click.wav")
const DEATH = preload("res://assets/audio/panda_blast.wav")
const CLEAR = preload("res://assets/ui/demonio_clear.wav")
const INK = Color("#304a64")
const BLUE = Color("#527fa7")
const PALE = Color("#e8f0f7")
const BG = Color("#c5d8e7")

var profile_name: String = ""
var profiles: Dictionary = {}
var sound_enabled: bool = true
var music_enabled: bool = true
var music_volume: float = 0.65
var level_names: Array[String] = []
var _root: Control
var _page: String = "home"
var _message: Label
var _music: AudioStreamPlayer
var _sfx: AudioStreamPlayer
var _volume: HSlider
var _volume_label: Label
var _theme: Theme

# Developer access is offline only; online players follow normal progression.
const DEVELOPER_MODE: bool = false
const CLOUD_SCRIPT = preload("res://scripts/network/supabase_client.gd")
var _cloud = CLOUD_SCRIPT.new()
var _online: bool = false
var _cloud_profile: Dictionary = {}
var _auth_busy: bool = false
var _email_field: LineEdit
var _register_button: Button
var _offline_button: Button
var _connection_label: Label
var _local_profile_name: String = ""


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_data()
	_local_profile_name = profile_name
	add_child(_cloud)
	var retry := Timer.new()
	retry.wait_time = 15.0
	retry.timeout.connect(_sync_online)
	add_child(retry)
	retry.start()
	_setup_audio()
	_theme = _make_theme()
	show_loading()


func configure_levels(data: Array) -> void:
	level_names.clear()
	for entry in data:
		level_names.append(str(entry.get("name", "Level")))


func _style(fill: Color, radius: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.set_corner_radius_all(radius)
	s.set_border_width_all(2)
	s.border_color = fill.darkened(0.18)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s


func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 22
	t.set_color("font_color", "Label", INK)
	t.set_color("font_color", "Button", Color.WHITE)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_focus_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", INK)
	t.set_stylebox("normal", "Button", _style(BLUE))
	t.set_stylebox("hover", "Button", _style(Color("#739dc0")))
	t.set_stylebox("pressed", "Button", _style(INK))
	t.set_stylebox("disabled", "Button", _style(Color("#b8c7d3")))
	var focus := _style(Color.TRANSPARENT)
	focus.border_color = Color("#e6c681")
	focus.set_border_width_all(3)
	t.set_stylebox("focus", "Button", focus)
	t.set_stylebox("panel", "PanelContainer", _style(PALE, 22))
	t.set_stylebox("normal", "LineEdit", _style(Color.WHITE))
	t.set_stylebox("focus", "LineEdit", focus)
	t.set_color("font_color", "LineEdit", INK)
	t.set_color("font_placeholder_color", "LineEdit", Color("#6b8398"))
	t.set_color("caret_color", "LineEdit", INK)
	return t


func _new_page(page: String, backdrop: bool = true) -> void:
	_page = page
	if is_instance_valid(_root):
		_root.hide()
		_root.queue_free()
	_root = Control.new()
	_root.theme = _theme
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if backdrop:
		var bg := ColorRect.new()
		bg.color = BG
		bg.mouse_filter = Control.MOUSE_FILTER_STOP
		_root.add_child(bg)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _panel(width: float) -> VBoxContainer:
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = width
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	margin.add_child(box)
	return box


func _label(parent: Node, text: String, font_size: int = 22) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _button(parent: Node, title: String, action: Callable, minimum: Vector2 = Vector2(250, 48)) -> Button:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size = minimum
	b.pressed.connect(action)
	if _page == "gameplay":
		b.focus_mode = Control.FOCUS_NONE
	parent.add_child(b)
	return b


func _back_button(action: Callable) -> void:
	var b := _button(_root, "< Back", action, Vector2(115, 44))
	b.position = Vector2(20, 18)


func _panda(parent: Node) -> void:
	var icon := TextureRect.new()
	icon.texture = PANDA
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(72, 72)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(icon)


func show_loading() -> void:
	_new_page("loading")
	var box := _panel(460)
	_panda(box)
	_label(box, "DEMONIO", 46)
	_label(box, "Preparing the game...", 19)
	var progress := ProgressBar.new()
	progress.max_value = 100.0
	progress.show_percentage = false
	progress.custom_minimum_size = Vector2(380, 16)
	progress.add_theme_stylebox_override("background", _style(BG, 8))
	progress.add_theme_stylebox_override("fill", _style(BLUE, 8))
	box.add_child(progress)
	var tween := create_tween()
	tween.tween_property(progress, "value", 100.0, 0.9)
	await tween.finished
	if _page == "loading":
		show_registration()


func show_registration() -> void:
	_new_page("registration")
	var box := _panel(500)
	_panda(box)
	_label(box, "DEMONIO", 36)
	_label(box, "PLAYER REGISTRATION", 23)
	_label(box, "Enter your email to continue on this device.", 16)
	_email_field = LineEdit.new()
	_email_field.placeholder_text = "Email address"
	_email_field.max_length = 254
	_email_field.custom_minimum_size.y = 46
	box.add_child(_email_field)
	_email_field.text_submitted.connect(func(_value: String): _on_online_auth())
	_message = _label(box, "", 16)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.custom_minimum_size = Vector2(460, 38)
	_register_button = _button(box, "Register / Continue", _on_online_auth, Vector2(250, 46))
	_offline_button = _button(box, "Play Offline", _on_offline_pressed, Vector2(250, 42))
	var note := _label(box, "No password or email confirmation. Online progress is linked to this device's saved session. Your email is not shown on the leaderboard.", 14)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 460
	_email_field.call_deferred("grab_focus")


func _set_auth_busy(busy: bool) -> void:
	_auth_busy = busy
	_register_button.disabled = busy
	_offline_button.disabled = busy
	_email_field.editable = not busy


func _valid_registration_email(email: String) -> bool:
	if email.length() > 254 or email.contains(" "):
		return false
	var pattern := RegEx.new()
	if pattern.compile("^[^@\\s]+@[^@\\s.]+(?:\\.[^@\\s.]+)+$") != OK:
		return false
	return pattern.search(email) != null


func _on_online_auth() -> void:
	if _auth_busy:
		return
	var email: String = _email_field.text.strip_edges().to_lower()
	if not _valid_registration_email(email):
		_message.text = "Enter a valid email address."
		return
	_play_click()
	_set_auth_busy(true)
	_message.text = "Connecting to Supabase..."
	var result: Dictionary = await _cloud.authenticate_email(email)
	if not result.get("ok", false):
		_message.text = str(result.get("error", "Connection failed."))
		_set_auth_busy(false)
		return
	_message.text = "Loading cloud profile..."
	# A neutral display name keeps the unverified email out of public scores.
	var username: String = "Player-" + _cloud.user_id.left(8)
	result = await _cloud.call_rpc("demonio_ensure_profile", {"p_username": username})
	var state: Variant = result.get("data")
	if not result.get("ok", false) or not (state is Dictionary):
		_cloud.clear_session()
		_message.text = "Could not load profile. " + str(result.get("error", "Check the database setup."))
		_set_auth_busy(false)
		return
	_online = true
	_cloud_profile = {"unlocked": 1, "scores": {}}
	_merge_cloud_profile(state)
	for run in _cloud.pending_runs():
		if run is Dictionary:
			_apply_cloud_run(int(run.get("p_level_id", 0)), int(run.get("p_deaths", 0)), float(run.get("p_seconds", 0.0)))
	_set_auth_busy(false)
	show_home()
	_sync_online()


func _on_offline_pressed() -> void:
	if _auth_busy:
		return
	var email: String = _email_field.text.strip_edges().to_lower()
	if not email.is_empty() and not _valid_registration_email(email):
		_message.text = "Enter a valid email address or leave it blank for offline play."
		return
	var username: String = _local_profile_name
	if not email.is_empty():
		username = "Offline-" + email.sha256_text().left(8)
	elif username.is_empty():
		username = "Guest"
	_play_click()
	_cloud.clear_session()
	_online = false
	_cloud_profile = {}
	profile_name = username
	_local_profile_name = username
	if not profiles.has(username):
		profiles[username] = {"unlocked": 1, "scores": {}}
	_save_data()
	show_home()


func _merge_cloud_profile(state: Dictionary) -> void:
	profile_name = str(state.get("name", profile_name))
	_cloud_profile["unlocked"] = maxi(int(_cloud_profile.get("unlocked", 1)), clampi(int(state.get("unlocked", 1)), 1, 12))
	var scores: Dictionary = _cloud_profile.get("scores", {})
	var remote: Variant = state.get("scores", {})
	if remote is Dictionary:
		for key in remote:
			if str(key).is_valid_int() and int(key) >= 1 and int(key) <= 12:
				scores[str(key)] = maxi(int(scores.get(str(key), 0)), clampi(int(remote[key]), 0, 1000))
	_cloud_profile["scores"] = scores


func _apply_cloud_run(level_id: int, deaths: int, seconds: float) -> bool:
	if level_id < 1 or level_id > 12 or level_id > int(_cloud_profile.get("unlocked", 1)):
		return false
	var scores: Dictionary = _cloud_profile.get("scores", {})
	var key := str(level_id)
	var score := maxi(100, 1000 - deaths * 50 - floori(seconds) * 2)
	scores[key] = maxi(int(scores.get(key, 0)), score)
	_cloud_profile["scores"] = scores
	_cloud_profile["unlocked"] = maxi(int(_cloud_profile.get("unlocked", 1)), mini(level_id + 1, 12))
	return true


func _sync_status() -> String:
	if not _online:
		return "Offline profile" + (" | Testing mode" if DEVELOPER_MODE else "")
	if not _cloud.last_sync_error.is_empty():
		return "Cloud sync pending (%d). Retry automatically." % _cloud.pending_count()
	if _cloud.pending_count() > 0:
		return "Cloud sync pending: %d run(s)" % _cloud.pending_count()
	return "Online | Cloud progress synced"


func _update_sync_status() -> void:
	if is_instance_valid(_connection_label) and _page in ["home", "levels"]:
		_connection_label.text = _sync_status()


func _sync_online() -> void:
	if not _online or _cloud.syncing or _cloud.pending_count() == 0:
		return
	var result: Dictionary = await _cloud.flush()
	if _online and result.get("data") is Dictionary:
		_merge_cloud_profile(result["data"])
	_update_sync_status()


func _on_switch_profile() -> void:
	if _cloud.syncing:
		if is_instance_valid(_connection_label):
			_connection_label.text = "Cloud sync running. Try again shortly."
		return
	_play_click()
	_cloud.clear_session()
	_online = false
	_cloud_profile = {}
	profile_name = _local_profile_name
	show_registration()


func show_home() -> void:
	_new_page("home")
	var box := _panel(410)
	_panda(box)
	_label(box, "DEMONIO", 46)
	_label(box, "Welcome, " + profile_name, 19)
	_connection_label = _label(box, _sync_status(), 15)
	_button(box, "Start", _on_start_pressed)
	_button(box, "Settings", _on_settings_pressed)
	_button(box, "Leaderboard", _on_leaderboard_pressed)
	_button(box, "Exit", _on_exit_pressed)
	var switch_button := _button(_root, "Switch Profile", _on_switch_profile, Vector2(165, 44))
	switch_button.position = Vector2(20, 18)


# HOME BUTTON 1 — Start
func _on_start_pressed() -> void:
	_play_click()
	if profile_name.is_empty() or (not _online and not profiles.has(profile_name)):
		show_registration()
		return
	show_level_select()


# HOME BUTTON 2 — Settings
func _on_settings_pressed() -> void:
	_play_click()
	show_settings()


# HOME BUTTON 3 — Leaderboard
func _on_leaderboard_pressed() -> void:
	_play_click()
	show_leaderboard()


# HOME BUTTON 4 — Exit
func _on_exit_pressed() -> void:
	_play_click()
	_save_data()
	get_tree().quit()


func show_level_select() -> void:
	_new_page("levels")
	var box := _panel(800)
	_label(box, "SELECT LEVEL", 38)
	_label(box, profile_name + "  |  " + str(_completed_count()) + " / 12 completed", 19)
	_connection_label = _label(box, _sync_status(), 15)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	box.add_child(grid)
	for i in range(level_names.size()):
		var unlocked := i < get_unlocked_level()
		var title := "%02d\n%s" % [i + 1, "Play" if unlocked else "Locked"]
		var b := _button(grid, title, _on_level_pressed.bind(i), Vector2(165, 82))
		b.disabled = not unlocked
		b.tooltip_text = level_names[i]
	_back_button(_on_level_select_back_pressed)


# LEVEL SELECT BUTTONS 1–12 — each button binds its original level index.
func _on_level_pressed(index: int) -> void:
	if index < 0 or index >= level_names.size() or index >= get_unlocked_level():
		return
	_play_click()
	start_level_requested.emit(index)


# LEVEL SELECT — Back
func _on_level_select_back_pressed() -> void:
	_play_click()
	show_home()


func show_gameplay() -> void:
	_new_page("gameplay", false)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	_root.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	bar.offset_left = -340
	bar.offset_right = -18
	bar.offset_top = 12
	bar.offset_bottom = 58
	_button(bar, "Back", _on_game_back_pressed, Vector2(92, 42))
	_button(bar, "Pause", _on_pause_pressed, Vector2(98, 42))
	_button(bar, "Restart", _on_restart_pressed, Vector2(112, 42))


# GAMEPLAY BUTTON 1 — Back
func _on_game_back_pressed() -> void:
	_play_click()
	get_tree().paused = false
	back_to_levels_requested.emit()


# GAMEPLAY BUTTON 2 — Pause
func _on_pause_pressed() -> void:
	_play_click()
	get_tree().paused = true
	show_pause()


# GAMEPLAY BUTTON 3 — Restart
func _on_restart_pressed() -> void:
	_play_click()
	get_tree().paused = false
	restart_requested.emit()


func show_pause() -> void:
	_new_page("pause", false)
	var shade := ColorRect.new()
	shade.color = Color(0.12, 0.22, 0.32, 0.70)
	_root.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := _panel(390)
	_panda(box)
	_label(box, "GAME PAUSED", 34)
	_button(box, "Resume", _on_resume_pressed)
	_button(box, "Play Again", _on_play_again_pressed)
	_button(box, "Back", _on_pause_back_pressed)


# PAUSE BUTTON 1 — Resume
func _on_resume_pressed() -> void:
	_play_click()
	show_gameplay()
	get_tree().paused = false


# PAUSE BUTTON 2 — Play Again
func _on_play_again_pressed() -> void:
	_on_restart_pressed()


# PAUSE BUTTON 3 — Back
func _on_pause_back_pressed() -> void:
	_on_game_back_pressed()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if _page == "gameplay":
			_on_pause_pressed()
		elif _page == "pause":
			_on_resume_pressed()
		else:
			return
		get_viewport().set_input_as_handled()


func show_settings() -> void:
	_new_page("settings")
	var box := _panel(520)
	_label(box, "SETTINGS", 38)
	var sound := CheckButton.new()
	sound.text = "Sound Effects"
	sound.button_pressed = sound_enabled
	sound.add_theme_color_override("font_color", INK)
	sound.add_theme_color_override("font_hover_color", INK)
	sound.add_theme_color_override("font_pressed_color", INK)
	box.add_child(sound)
	sound.toggled.connect(_on_sound_toggled)
	var music := CheckButton.new()
	music.text = "Music"
	music.button_pressed = music_enabled
	music.add_theme_color_override("font_color", INK)
	music.add_theme_color_override("font_hover_color", INK)
	music.add_theme_color_override("font_pressed_color", INK)
	box.add_child(music)
	music.toggled.connect(_on_music_toggled)
	_volume_label = _label(box, "Music Volume: %d%%" % roundi(music_volume * 100), 19)
	_volume = HSlider.new()
	_volume.min_value = 0
	_volume.max_value = 100
	_volume.step = 1
	_volume.value = music_volume * 100
	_volume.editable = music_enabled
	_volume.custom_minimum_size.y = 36
	box.add_child(_volume)
	_volume.value_changed.connect(_on_music_volume_changed)
	_back_button(_on_settings_back_pressed)


# SETTINGS CONTROL 1 — Sound on/off
func _on_sound_toggled(enabled: bool) -> void:
	sound_enabled = enabled
	_apply_audio()
	_play_click()
	_save_data()


# SETTINGS CONTROL 2 — Music on/off
func _on_music_toggled(enabled: bool) -> void:
	music_enabled = enabled
	_volume.editable = enabled
	_apply_audio()
	_play_click()
	_save_data()


# SETTINGS CONTROL 3 — Music volume
func _on_music_volume_changed(value: float) -> void:
	music_volume = value / 100.0
	_volume_label.text = "Music Volume: %d%%" % roundi(value)
	_apply_audio()
	_save_data()


# SETTINGS BUTTON 4 — Back
func _on_settings_back_pressed() -> void:
	_play_click()
	_save_data()
	show_home()


func show_leaderboard() -> void:
	_new_page("leaderboard")
	var box := _panel(720)
	_label(box, "LEADERBOARD", 38)
	_label(box, "Global top 100  •  Highest total best score first" if _online else "Local players  •  Highest total best score first", 18)
	var header := HBoxContainer.new()
	box.add_child(header)
	_label(header, "Rank", 19).custom_minimum_size.x = 90
	var name_header := _label(header, "Player", 19)
	name_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label(header, "Score", 19).custom_minimum_size.x = 130
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(650, 300)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	_back_button(_on_leaderboard_back_pressed)
	var results: Array[Dictionary] = []
	if _online:
		var status := _label(rows, "Loading global leaderboard...", 19)
		var current_root: Control = _root
		var response: Dictionary = await _cloud.call_rpc("demonio_leaderboard")
		if not is_instance_valid(current_root) or _root != current_root or not is_instance_valid(rows):
			return
		var remote: Variant = response.get("data")
		if not response.get("ok", false) or not (remote is Array):
			status.text = "Leaderboard unavailable. Check connection and SQL setup."
			return
		status.queue_free()
		for item in remote:
			if item is Dictionary:
				results.append(item)
	else:
		results = _rankings()
	if results.is_empty():
		_label(rows, "No players yet.", 20)
	for i in range(results.size()):
		var entry: Dictionary = results[i]
		var row := HBoxContainer.new()
		rows.add_child(row)
		_label(row, str(i + 1), 20).custom_minimum_size.x = 90
		var name_label := _label(row, str(entry["name"]), 20)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_label(row, str(int(entry["score"])), 20).custom_minimum_size.x = 130


# LEADERBOARD — Back
func _on_leaderboard_back_pressed() -> void:
	_play_click()
	show_home()


func get_unlocked_level() -> int:
	if _online:
		return clampi(int(_cloud_profile.get("unlocked", 1)), 1, 12)
	if DEVELOPER_MODE:
		return level_names.size()
	if not profiles.has(profile_name):
		return 1
	return clampi(int(profiles[profile_name].get("unlocked", 1)), 1, 12)


func _completed_count() -> int:
	if _online:
		return _cloud_profile.get("scores", {}).size()
	if not profiles.has(profile_name):
		return 0
	return profiles[profile_name]["scores"].size()


func record_completion(index: int, deaths: int, seconds: float) -> void:
	if _online:
		if _apply_cloud_run(index + 1, deaths, seconds):
			if not _cloud.enqueue(index + 1, deaths, seconds):
				push_warning("Demonio could not persist pending cloud progress.")
			_play_sfx(CLEAR)
			_sync_online()
		return
	if not profiles.has(profile_name) or index < 0 or index >= 12:
		return
	var profile: Dictionary = profiles[profile_name]
	# Testing a locked level must not overwrite legitimate saved progress.
	if index >= int(profile.get("unlocked", 1)):
		_play_sfx(CLEAR)
		return
	var scores: Dictionary = profile["scores"]
	var key := str(index + 1)
	var score := maxi(100, 1000 - deaths * 50 - floori(seconds) * 2)
	scores[key] = maxi(int(scores.get(key, 0)), score)
	profile["scores"] = scores
	profile["unlocked"] = maxi(int(profile.get("unlocked", 1)), mini(index + 2, 12))
	profiles[profile_name] = profile
	_save_data()
	_play_sfx(CLEAR)


func play_death_sound() -> void:
	_play_sfx(DEATH)


func _rankings() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for username in profiles:
		var scores: Dictionary = profiles[username]["scores"]
		var total: int = 0
		for value in scores.values():
			total += int(value)
		result.append({"name": str(username), "score": total})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["score"]) == int(b["score"]):
			return str(a["name"]).nocasecmp_to(str(b["name"])) < 0
		return int(a["score"]) > int(b["score"])
	)
	return result


func _save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("profiles", "players", profiles)
	config.set_value("profiles", "last_player", _local_profile_name)
	config.set_value("audio", "sound", sound_enabled)
	config.set_value("audio", "music", music_enabled)
	config.set_value("audio", "volume", music_volume)
	if config.save(SAVE_PATH) != OK:
		push_warning("Demonio UI could not save player data.")


func _load_data() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var saved: Variant = config.get_value("profiles", "players", {})
	if saved is Dictionary:
		for username in saved:
			var raw: Variant = saved[username]
			if not (raw is Dictionary) or not (raw.get("scores", {}) is Dictionary):
				continue
			var valid_scores: Dictionary = {}
			for key in raw.get("scores", {}):
				if str(key).is_valid_int() and int(key) >= 1 and int(key) <= 12:
					valid_scores[str(key)] = clampi(int(raw["scores"][key]), 0, 1000)
			profiles[str(username)] = {"unlocked": clampi(int(raw.get("unlocked", 1)), 1, 12), "scores": valid_scores}
	profile_name = str(config.get_value("profiles", "last_player", ""))
	sound_enabled = bool(config.get_value("audio", "sound", true))
	music_enabled = bool(config.get_value("audio", "music", true))
	music_volume = clampf(float(config.get_value("audio", "volume", 0.65)), 0.0, 1.0)


func _setup_audio() -> void:
	for bus_name in ["DemonioMusic", "DemonioSFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
	_music = AudioStreamPlayer.new()
	_music.bus = &"DemonioMusic"
	_music.stream = MUSIC
	add_child(_music)
	_music.finished.connect(_loop_music)
	_sfx = AudioStreamPlayer.new()
	_sfx.bus = &"DemonioSFX"
	add_child(_sfx)
	_apply_audio()
	_music.play()


func _loop_music() -> void:
	_music.play()


func _apply_audio() -> void:
	var m := AudioServer.get_bus_index("DemonioMusic")
	var s := AudioServer.get_bus_index("DemonioSFX")
	AudioServer.set_bus_mute(m, not music_enabled or music_volume == 0.0)
	AudioServer.set_bus_volume_db(m, linear_to_db(maxf(music_volume, 0.0001)))
	AudioServer.set_bus_mute(s, not sound_enabled)


func _play_click() -> void:
	_play_sfx(CLICK)


func _play_sfx(stream: AudioStream) -> void:
	if sound_enabled:
		_sfx.stream = stream
		_sfx.play()
