extends Node3D

@onready var axis = $Axis
@onready var laser_body = $Axis/LaserBody

@onready var ray1 = $Axis/RayCast3D
@onready var ray2 = $Axis/RayCast3D2
@export var level = 1
var verticalThrowPowers = [10, 15, 20, 25]
var throwPowers = [10, 12, 15, 30]
var ragdollTimes = [1, 1.25, 1.5, 1.75]
var speed = [0.3, 0.4, 0.5, 0.7]
var respawnTimes = [5, 4, 3, 2]

@export var index:int
@export var type:ThreatStats

var speed_variation = 1

func _ready() -> void:
	GameManager.on_upgrade_announced.connect(func():
		if index in GameManager.upgrade_chosen and level != 3:
			GameManager.upgrade_message.emit(type)
			level += 1)
	GameManager.on_round_ended.connect(func():
		laser_body.visible = false)
	GameManager.on_round_started.connect(func():
		if level != 0:
			speed_variation = randf_range(1,1.6)*(1 if index%2 == 0 else -1)
		laser_body.visible = true
		axis.rotation.y = 0)

func _process(delta: float) -> void:
	axis.rotate_y(deg_to_rad(delta*speed[level]*10*speed_variation))
	
	if ray1.is_colliding():
		var collider = ray1.get_collider()
		throwPlayer(collider)
	if ray2.is_colliding():
		var collider = ray2.get_collider()
		throwPlayer(collider)

func throwPlayer(collider):
	if not GameManager.round_in_progress: return
	if collider.is_in_group("Player") and !collider.ragdoll and !collider.invincible:
		collider.velocity = Vector3(randf_range(-throwPowers[level], throwPowers[level]), randf_range(-verticalThrowPowers[level], verticalThrowPowers[level]), randf_range(-throwPowers[level], throwPowers[level]))
		collider.angularVelocity = Vector3(randf_range(0, 50), randf_range(0, 50), randf_range(0, 50))
		collider.activateRagdoll(ragdollTimes[level])
