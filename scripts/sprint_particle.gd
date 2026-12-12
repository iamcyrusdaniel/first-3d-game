extends MeshInstance3D

@onready var despawnTimer = $DespawnTimer
@onready var target = $"../Player/Body/MeshInstance3D"

func start_despawning():
	look_at(target.global_position)
	visible = true
	despawnTimer.start()

func _on_despawn_timer_timeout() -> void:
	queue_free()
