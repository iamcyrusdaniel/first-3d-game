extends CharacterBody3D

var angularVelocity:Vector3
@onready var cog = $oxi/Armature/Skeleton3D/Cog
@onready var level:int
@onready var collider = $Area3D
@onready var forwardTrail = $forwardTrail
@onready var targetTimer = $TargetTimer
@onready var dashTimer = $DashTimer
var target
@export var player:Node3D
var verticalThrowPowers = [10, 15, 20, 25]
var throwPowers = [10, 12, 15, 30]
var ragdollTimes = [2, 2, 2.5, 3]
var speed = [200, 400, 600, 600]
var lerpWeight = [4, 8, 12, 12]

@export var index:int
@export var type:ThreatStats

func _ready() -> void:
	GameManager.on_upgrade_announced.connect(func():
		if index in GameManager.upgrade_chosen and level != 3:
			GameManager.upgrade_message.emit(type)
			level += 1)

func _physics_process(delta: float) -> void:
	velocity = lerp(velocity, Vector3.ZERO, lerpWeight[level] * delta)
	cog.rotation.y += velocity.length() * delta
	angularVelocity = angularVelocity.lerp(Vector3.ZERO, 2.0 * delta)
	move_and_slide()

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == player:
		if !body.ragdoll and !body.invincible and (abs(velocity[0]) > 50 or abs(velocity[1]) > 50 or abs(velocity[2]) > 50):
			body.velocity = Vector3(randf_range(-throwPowers[level], throwPowers[level]), randf_range(verticalThrowPowers[level], verticalThrowPowers[level]), randf_range(-throwPowers[level], throwPowers[level]))
			body.angularVelocity = Vector3(randf_range(20, 40), randf_range(20, 40), randf_range(20, 40))
			body.activateRagdoll(ragdollTimes[level])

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
	velocity = global_position.direction_to(target) * speed[level]
	angularVelocity = Vector3(randf_range(20, 40), randf_range(20, 40), randf_range(20, 40))
	forwardTrail.visible = false
