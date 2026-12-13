extends Node3D

@onready var axis = $Axis
@onready var ray1 = $Axis/RayCast3D
@onready var ray2 = $Axis/RayCast3D2

@export_range(-100,100, 1) var speed:float = 1

func _ready() -> void:
	speed = floor(randf_range(-2,2)*10)/10
	while speed == 0:
		speed = floor(randf_range(-2,2)*10)/10
	GameManager.on_round_ended.connect(func():
		axis.visible = false)
	GameManager.on_round_started.connect(func():
		axis.visible = true
		speed = 2
		axis.rotation.y = 0)

func _process(delta: float) -> void:
	axis.rotate_y(deg_to_rad(delta*speed*10))
	speed *= 1.000002
	
	if ray1.is_colliding():
		var collider = ray1.get_collider()
		throwPlayer(collider)
	if ray2.is_colliding():
		var collider = ray2.get_collider()
		throwPlayer(collider)

func throwPlayer(collider):
	if not GameManager.round_in_progress: return
	if collider.is_in_group("Player") and !collider.ragdoll and !collider.invincible:
		collider.velocity = Vector3(randf_range(-20, 20), randf_range(10, 20), randf_range(-20, 20))
		collider.angularVelocity = Vector3(randf_range(0, 50), randf_range(0, 50), randf_range(0, 50))
		collider.activateRagdoll(2)
