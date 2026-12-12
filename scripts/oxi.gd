extends CharacterBody3D

@onready var collider = $Area3D
@onready var forwardTrail = $forwardTrail
@onready var targetTimer = $TargetTimer
@onready var dashTimer = $DashTimer
@onready var target
@export var player:Node3D
var speed = 200

func _physics_process(delta: float) -> void:
	velocity = lerp(velocity, Vector3.ZERO, 4.0 * delta)
	move_and_slide()

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == player:
		collider.collision_mask = 0
		collision_mask = 0
		if !body.ragdoll and !body.invincible:
			body.velocity = Vector3(randf_range(-15, 15), randf_range(15, 35), randf_range(-15, 15))
			body.angularVelocity = Vector3(randf_range(20, 60), randf_range(20, 60), randf_range(0, 50))
			body.activateRagdoll(2)

func _on_target_timer_timeout() -> void:
	target = player.global_position
	look_at(target)
	forwardTrail.visible = true
	dashTimer.start()

func _on_dash_timer_timeout() -> void:
	velocity = global_position.direction_to(target) * speed
	forwardTrail.visible = false
