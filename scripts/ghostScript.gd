extends CharacterBody3D

@onready var collider = $Area3D
@onready var respawnTimer = $RespawnTimer
@onready var collisionDelay = $CollisionDelay
var active = true

@onready var coyote_timer = $CoyoteTimer
@onready var jump_buffer_timer = $CoyoteTimer
@onready var sprint_time = $SprintTime

@export var target:Node3D

@export_range(0,100, 1) var speed:float = 0.0
@export_range(0,100, 1) var jump_velocity:float = 0.0

var coyote_time_active := false

var mouse_sensitivity := 0.002

var init_speed := 0.0

func _ready() -> void:
	init_speed = speed
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	print("Player Initialized")
	respawn()

func _process(delta: float) -> void:
	speed = target.speed * 5
	if Input.is_action_just_pressed("jump"):
		jump()
	if coyote_time_active and not jump_buffer_timer.is_stopped():
		jump()
	if global_position.y < -10:
		global_position.y = 100
	
	movement(delta)
	move_and_slide()

func movement(delta):
	if not is_on_floor():
		velocity += get_gravity()*delta*4*(1.5 if velocity.y < 0 else 1.0)
	var direction = Input.get_vector("left", "right", "up", "down")
	var target_speed = speed * 10
	var to_target = target.global_position - global_position
	look_at(target.global_position)
	velocity = global_position.direction_to(target.global_position) * speed * delta

func jump():
	velocity.y = jump_velocity

func _on_sprint_time_timeout() -> void:
	speed = 100
	
func die() -> void:
	pass

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == target and active:
		collider.collision_mask = 0
		collision_mask = 0
		active = false
		if !body.ragdoll and !body.invicible:
			body.velocity = Vector3(randf_range(-15, 15), randf_range(15, 35), randf_range(-15, 15))
			#body.angularVelocity = Vector3(randf_range(20, 60), randf_range(20, 60), randf_range(0, 50))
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
	
