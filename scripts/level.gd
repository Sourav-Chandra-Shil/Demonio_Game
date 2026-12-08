class_name Level
extends Node2D
## Troll-platformer level. Fires each trap once, when the panda passes its
## trigger_x, and advances to the next level (or wins) at the exit door.

@export_file("*.tscn") var next_scene: String = ""

@onready var player: Player = $Player
@onready var door: ExitDoor = $Door

var _pending: Array = []


func _ready() -> void:
	door.reached.connect(_on_door_reached)
	for node in $Traps.get_children():
		if node.has_method("spring"):
			_pending.append([float(node.get("trigger_x")), node])


func _physics_process(_delta: float) -> void:
	if player.is_dead:
		return
	var px: float = player.global_position.x
	for i in range(_pending.size() - 1, -1, -1):
		if px > float(_pending[i][0]):
			var trap: Node = _pending[i][1]
			_pending.remove_at(i)
			trap.call("spring")


func _on_door_reached() -> void:
	# Deferred: the signal fires from a physics callback, where changing the
	# scene (which frees the door's Area2D) is not allowed.
	call_deferred("_advance")


func _advance() -> void:
	if next_scene != "":
		get_tree().change_scene_to_file(next_scene)
	else:
		var label: Node = get_node_or_null("HUD/WinLabel")
		if label != null:
			label.visible = true
