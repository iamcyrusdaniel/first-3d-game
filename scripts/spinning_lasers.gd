extends Node3D

@onready var axis = $Axis
@onready var ray1 = $Axis/RayCast3D
@onready var ray2 = $Axis/RayCast3D2

@export_range(1,100, 1) var speed:float = 1

func _ready() -> void:
	GameManager.on_round_ended.connect(func():
		axis.visible = false)
	GameManager.on_round_started.connect(func():
		axis.visible = true
		speed = 2
		axis.rotation.y = 0)

func _process(delta: float) -> void:
	axis.rotate_y(deg_to_rad(delta*speed*10))
	speed *= 1.000002
	
	if GameManager.round_in_progress:
		if ray1.is_colliding():
			var collider = ray1.get_collider()
			if collider.is_in_group("Player") and !collider.ragdoll and !collider.invicible:
				collider.velocity = Vector3(randf_range(0, 10), 20, randf_range(0, 10))
				collider.angularVelocity = Vector3(randf_range(0, 50), randf_range(0, 50), randf_range(0, 50))
				collider.activateRagdoll(2)
		if ray2.is_colliding():
			var collider = ray2.get_collider()
			if collider.is_in_group("Player") and !collider.ragdoll and !collider.invicible:
				collider.velocity = Vector3(randf_range(0, 10), 20, randf_range(0, 10))
				collider.angularVelocity = Vector3(randf_range(0, 50), randf_range(0, 50), randf_range(0, 50))
				collider.activateRagdoll(2)
