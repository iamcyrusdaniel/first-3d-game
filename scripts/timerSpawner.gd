extends Node3D

@onready var timerScene = preload("res://scenes/timeBoost.tscn")
@onready var spawnTimer = $SpawnTimer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawnTimer.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_spawn_timer_timeout() -> void:
	var newTimer = timerScene.instantiate()
	newTimer.position.x += randi_range(-100, 100)
	newTimer.position.z += randi_range(-100, 100)
	get_tree().current_scene.add_child(newTimer)
	spawnTimer.start()
	
