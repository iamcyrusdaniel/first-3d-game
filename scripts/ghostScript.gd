extends CharacterBody3D

@onready var collider = $Area3D
@onready var respawnTimer = $RespawnTimer
@onready var collisionDelay = $CollisionDelay
var active = true

@export var target:Node3D

@export_range(0,100, 1) var speed:float = 0.0

func _ready() -> void:
	respawn()

func _process(delta: float) -> void:
	speed = target.speed * 5
	
	movement(delta)
	move_and_slide()

func movement(delta):
	look_at(target.global_position)
	velocity = global_position.direction_to(target.global_position) * speed * delta

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == target and active:
		collider.collision_mask = 0
		collision_mask = 0
		active = false
		if !body.ragdoll and !body.invincible:
			body.velocity = Vector3(randf_range(-15, 15), randf_range(15, 35), randf_range(-15, 15))
			body.angularVelocity = Vector3(randf_range(20, 60), randf_range(20, 60), randf_range(0, 50))
			body.activateRagdoll(2)
			visible = false
			respawnTimer.start()

func _on_respawn_timer_timeout() -> void:
	respawn()

func respawn():
	visible = true
	collisionDelay.start()
	await collisionDelay.timeout
	active = true
	collider.collision_mask = 1
	collision_mask = 1
