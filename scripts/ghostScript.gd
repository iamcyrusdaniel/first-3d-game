extends CharacterBody3D

@onready var collider = $Area3D
@onready var respawnTimer = $RespawnTimer
@onready var collisionDelay = $CollisionDelay
var active = true
var level = 1
var verticalThrowPowers = [10, 15, 20, 25]
var throwPowers = [10, 12, 15, 30]
var ragdollTimes = [1, 1.25, 1.5, 1.75]
var speed = [0.3, 0.4, 0.5, 0.7]
var respawnTimes = [5, 4, 3, 2]
@export var target:Node3D

@export var index:int
@export var type:ThreatStats

var move_speed = 0

func _ready() -> void:
	GameManager.on_upgrade_announced.connect(func():
		if index in GameManager.upgrade_chosen and level != 3:
			GameManager.upgrade_message.emit(type)
			level += 1)
	respawn()

func _physics_process(delta: float) -> void:
	move_speed = target.speed * 5 * (speed[level] if GameManager.round_in_progress else 0.0)
	
	movement(delta)
	move_and_slide()

func movement(delta):
	look_at(target.global_position)
	velocity = global_position.direction_to(target.global_position) * move_speed * delta

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == target:
		if !body.ragdoll and !body.invincible:
			body.velocity = Vector3(randf_range(-throwPowers[level], throwPowers[level]), randf_range(-verticalThrowPowers[level], verticalThrowPowers[level]), randf_range(-throwPowers[level], throwPowers[level]))
			body.angularVelocity = Vector3(randf_range(20, 60), randf_range(20, 60), randf_range(0, 50))
			body.activateRagdoll(ragdollTimes[level])
			visible = false
			collider.collision_mask = 0
			collision_mask = 0
			respawnTimer.wait_time = respawnTimes[level]
			respawnTimer.start()

func _on_respawn_timer_timeout() -> void:
	respawn()

func respawn():
	visible = true
	collisionDelay.start()
	await collisionDelay.timeout
	collider.collision_mask = 1
	collision_mask = 1
