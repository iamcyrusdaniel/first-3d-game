extends CharacterBody3D

@onready var head = $Head
@onready var camera = $Head/Camera3D

@onready var coyote_timer = $CoyoteTimer
@onready var jump_buffer_timer = $CoyoteTimer

@export_range(0,100, 1) var speed:float = 0.0
@export_range(0,100, 1) var jump_velocity:float = 0.0

var coyote_time_active := false

var mouse_sensitivity := 0.002

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	print("Player Initialized")

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotation.x = clamp(head.rotation.x-event.relative.y * mouse_sensitivity, deg_to_rad(-89.0), deg_to_rad(89.0))
	if event.is_action_pressed("escape"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer.start()
	
	if coyote_time_active and not jump_buffer_timer.is_stopped():
		print(coyote_time_active)
		print(jump_buffer_timer.time_left > 0)
		jump()
	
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

func jump():
	velocity.y = jump_velocity
	
	jump_buffer_timer.stop()
	coyote_timer.stop()
	coyote_time_active = false

func _on_coyote_timer_timeout() -> void:
	coyote_time_active = false
