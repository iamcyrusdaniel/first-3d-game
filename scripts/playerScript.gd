extends CharacterBody3D

signal on_died

var ragdoll = false
@onready var ragdollTimer = $RagdollTimer
@export var angularVelocity = Vector3.ZERO
var rotationThreshold = 0.5

@onready var head = $Head
@onready var spring_arm = $Head/SpringArm3D
@onready var camera = $Head/SpringArm3D/Camera3D
@onready var self_body = $Body
@onready var emitting = false
var emitAllowed = true
@onready var sprintParticle = $SprintParticle
@onready var particleTimer = $ParticleTimer
@export var particleTarget:Node3D

@onready var abilityTimer = $AbilityTimer

var dashAllowed = true

@onready var coyote_timer = $CoyoteTimer
@onready var jump_buffer_timer = $JumpBuffer

@onready var invincible_timer = $InvincibleTimer

@onready var sprint_time = $SprintTime
@onready var sprint_period = $SprintPeriod

@export var invincible := false

@export_range(0,100, 1) var speed:float = 0.0
@export_range(0,100, 1) var sprinting_speed:float = 0.0
@export_range(0,100, 1) var jump_velocity:float = 0.0
var originalSpeed:float
var original_jump_velocity:float

@export_range(1,10,1, "prefer_slider") var health:int

var was_on_floor := false

var mouse_sensitivity := 0.002

var init_speed := 0.0

var can_die = true

func _ready() -> void:
	init_speed = speed
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	originalSpeed = speed
	original_jump_velocity = jump_velocity
	
	GameManager.on_round_started.connect(func():
		invincible_timer.start()
		invincible = true)
	print("Player Initialized")

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(-event.relative.x * mouse_sensitivity * Engine.time_scale)
		spring_arm.rotation.x = clamp(spring_arm.rotation.x-event.relative.y * mouse_sensitivity * Engine.time_scale, deg_to_rad(-89.0), deg_to_rad(89.0))
	if event is InputEventMouseButton and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if Engine.time_scale == 0.0: return
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("escape"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event.is_action_pressed("dash"):
		dash()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += get_gravity().y*delta*4*(1.5 if velocity.y < 0 else 1.0)
		velocity.y = max(velocity.y, -200)
	else:
		can_die = true
	if emitting and emitAllowed:
		var particle = sprintParticle.duplicate()
		particleTarget.add_child(particle)
		particle.global_position = global_position
		particle.global_position.y += 0.5
		particle.start_despawning()
		emitAllowed = false
		particleTimer.start()

	if Input.is_action_pressed("jump"):
		jump_buffer_timer.start()
	if not jump_buffer_timer.is_stopped() and (is_on_floor() or not coyote_timer.is_stopped()):
		jump()
	if global_position.y < -8:
		global_position.y = 100
		die()
	if ragdoll:
		rotation += angularVelocity * delta
		angularVelocity = angularVelocity.lerp(Vector3.ZERO, 2.0 * delta)
	else:
		rotation = Vector3.ZERO
		angularVelocity = Vector3.ZERO
	
	if speed > init_speed:
		camera.fov = move_toward(camera.fov, 105, 3)
	else:
		camera.fov = move_toward(camera.fov, 80, 3)
	
	was_on_floor = is_on_floor()
	movement(delta)
	move_and_slide()
	if was_on_floor and not is_on_floor() and velocity.y >= 0:
		coyote_timer.start()

func movement(delta):
	var direction = Input.get_vector("left", "right", "up", "down")
	var dir = (Vector3(direction.x, 0.0, direction.y).rotated(Vector3.UP, head.global_rotation.y))
	var target_speed = speed*10*(0.0 if ragdoll else 1.0)
	var target_acc = 0.12 if ragdoll else 1.0
	velocity.x = move_toward(velocity.x, dir.x*delta*target_speed, target_acc*50*delta)
	velocity.z = move_toward(velocity.z,dir.z*delta*target_speed, target_acc*50*delta)
	
	if direction != Vector2.ZERO and not ragdoll:
		$Body.look_at(global_position+Vector3(direction.x, 0, direction.y))
		$Body.rotation.y += head.rotation.y
		if sprint_time.is_stopped() and speed == init_speed:
			sprint_time.start()
		sprint_period.stop()
	else:
		if sprint_period.is_stopped() and speed != init_speed:
			sprint_period.start()
		sprint_time.stop()

func jump():
	if ragdoll: return
	velocity.y = jump_velocity
	
	jump_buffer_timer.stop()
	coyote_timer.stop()

func _on_sprint_time_timeout() -> void:
	speed = sprinting_speed
	emitting = true
func _on_sprint_period_timeout() -> void:
	speed = init_speed
	emitting = false

func die() -> void:
	if can_die:
		on_died.emit()
		can_die = false

func activateRagdoll(time):
	ragdoll = true
	ragdollTimer.wait_time = time
	ragdollTimer.start()
	await ragdollTimer.timeout
	ragdollTimer.stop()
	ragdoll = false
	invincible_timer.start()
	invincible = true
	position.y += 1

func _on_invincible_timer_timeout() -> void:
	invincible = false

func _on_particle_timer_timeout() -> void:
	emitAllowed = true

func dash():
	if dashAllowed:
		var direction = Input.get_vector("left", "right", "up", "down")
		var dir = (Vector3(direction.x, 0.0, direction.y).rotated(Vector3.UP, head.global_rotation.y))
		velocity = 50 * dir
		velocity.y = 20
		if dir == Vector3.ZERO:
			velocity.y = 35
		dashAllowed = false
		abilityTimer.start()

func _on_ability_timer_timeout() -> void:
	dashAllowed = true
