extends Area3D

@export var floor_panel_manager = null

func _ready() -> void:
	GameManager.on_round_ended.connect(func():
		queue_free())

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		if not GameManager.round_in_progress: return
		floor_panel_manager.increase_time(-3)
		queue_free()
