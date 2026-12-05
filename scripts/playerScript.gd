extends CharacterBody3D

@onready var head = $Head
@onready var camera = $Head/SpringArm3D/Camera3D

@onready var coyote_timer = $CoyoteTimer
@onready var jump_buffer_timer = $CoyoteTimer
@onready var sprint_time = $SprintTime

@export_range(0,100, 1) var speed:float = 0.0
@export_range(0,100, 1) var jump_velocity:float = 0.0

var coyote_time_active := false

var mouse_sensitivity := 0.002

var init_speed := 0.0

func _ready() -> void:
	init_speed = speed
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	print("Player Initialized")

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotation.x = clamp(head.rotation.x-event.relative.y * mouse_sensitivity, deg_to_rad(-89.0), deg_to_rad(89.0))
	if event.is_action_pressed("escape"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(delta: float) -> void:
	print(jump_buffer_timer.is_stopped())
	if Input.is_action_just_pressed("jump"):
	if global_position.y < -10:
		global_position.y = 100
		die()
	if was_on_floor and not is_on_floor() and velocity.y >= 0:
		coyote_timer.start()
	was_on_floor = is_on_floor()
	
	movement(delta)
	
	if Input.is_action_pressed("jump"):
		jump_buffer_timer.start()
	if coyote_time_active and not jump_buffer_timer.is_stopped():
		jump()
	
	if speed > init_speed:
		camera.fov = move_toward(camera.fov, 100, 3)
	else:
		camera.fov = move_toward(camera.fov, 80, 3)
	
	movement(delta)
	move_and_slide()

func movement(delta):
	if not is_on_floor():
		velocity += get_gravity()*delta*4*(1.5 if velocity.y < 0 else 1.0)
		if coyote_timer.is_stopped():
			coyote_timer.start()
	else:
		coyote_time_active = true
		coyote_timer.stop()
	var direction = Input.get_vector("left", "right", "up", "down")
	var dir = (head.transform.basis * Vector3(direction.x, 0.0, direction.y)).normalized()
	var target_speed = speed*10
	velocity.x = move_toward(velocity.x, dir.x*delta*target_speed, 0.8)
	velocity.z = move_toward(velocity.z,dir.z*delta*target_speed, 0.8)
	if Vector3(velocity.x, 0.0, velocity.y) != Vector3.ZERO:
		if sprint_time.is_stopped() and speed == init_speed:
			sprint_time.start()
	else:
		speed = init_speed

func jump():
	velocity.y = jump_velocity
	
	jump_buffer_timer.stop()
	coyote_timer.stop()
	coyote_time_active = false

func _on_coyote_timer_timeout() -> void:
	coyote_time_active = false

func _on_sprint_time_timeout() -> void:
	speed = 100

func die():
	pass
