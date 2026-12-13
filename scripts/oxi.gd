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
		if !body.ragdoll and !body.invincible and (abs(velocity[0]) > 50 or abs(velocity[1]) > 50 or abs(velocity[2]) > 50):
			body.velocity = Vector3(randf_range(-15, 15), randf_range(25, 45), randf_range(-15, 15))
			body.angularVelocity = Vector3(randf_range(20, 40), randf_range(20, 40), randf_range(20, 40))
			body.activateRagdoll(2)

func _on_target_timer_timeout() -> void:
	if not GameManager.round_in_progress:
		forwardTrail.visible = false
		dashTimer.stop()
		return
	target = player.global_position
	look_at(target)
	forwardTrail.visible = true
	dashTimer.start()

func _on_dash_timer_timeout() -> void:
	velocity = global_position.direction_to(target) * speed
	forwardTrail.visible = false
