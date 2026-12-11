extends Node3D

@onready var timerScene = preload("res://scenes/timeBoost.tscn")
@onready var spawnTimer = $SpawnTimer

@onready var floor_panel_manager = %FloorPanelManager

func _ready() -> void:
	spawnTimer.start()

func _on_spawn_timer_timeout() -> void:
	if not GameManager.round_in_progress: return
	var newTimer = timerScene.instantiate()
	newTimer.position = Vector3(randi_range(-16, 16), 1.2, randi_range(-16, 16)).snapped(Vector3(4,0,4))
	get_tree().current_scene.add_child(newTimer)
	spawnTimer.start()
	await get_tree().process_frame
	newTimer.floor_panel_manager = floor_panel_manager
