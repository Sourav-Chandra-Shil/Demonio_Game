class_name Level12FinalDevilController
extends "res://scripts/traps/level_11_crushing_room_controller.gd"
## The final room has a different, denser deterministic hazard layout.

func _configure() -> void:
	_add_gap(370.0, 470.0, 325.0)
	_add_gap(820.0, 920.0, 770.0)
	_add_spikes(265.0, 305.0, 200.0, 30.0, 0.90, 0.36)
	_add_crusher(540.0, 76.0, 445.0, 1160.0, 0.48, 0.58)
	_add_spikes(610.0, 650.0, 565.0, 34.0, 0.88, 0.32)
	_add_crusher(735.0, 76.0, 650.0, 1320.0, 0.48, 0.58)
	_add_spikes(990.0, 1030.0, 940.0, 36.0, 0.96, 0.30)
	_add_crusher(1080.0, 72.0, 990.0, 1450.0, 0.48, 0.58)
