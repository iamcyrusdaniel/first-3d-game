extends CharacterBody3D

@onready var head = $Head
@onready var camera = $Head/Camera3D

@onready var coyote_timer = $CoyoteTimer
@onready var jump_buffer_timer = $CoyoteTimer

@export_range(0,100, 1) var speed:float = 0.0
@export_range(0,100, 1) var jump_velocity:float = 0.0

var was_on_floor := false

func _ready() -> void:
	print("Player Initialized")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * 0.002)
		camera.rotate_x(-event.relative.y * 0.002)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-89.0), deg_to_rad(89.0))

func _process(delta: float) -> void:
	if global_position.y < -10:
		global_position.y = 100
		die()
	if was_on_floor and not is_on_floor() and velocity.y >= 0:
		coyote_timer.start()
	was_on_floor = is_on_floor()
	
	movement(delta)
	
	if Input.is_action_pressed("jump"):
		jump_buffer_timer.start()
	if not jump_buffer_timer.is_stopped() and (is_on_floor() or not coyote_timer.is_stopped()):
		jump()
	
	move_and_slide()

func movement(delta):
	if not is_on_floor():
		velocity += get_gravity()*delta*4
	var direction = Input.get_vector("left", "right", "up", "down")
	var dir = (head.transform.basis * Vector3(direction.x, 0.0, direction.y)).normalized()
	velocity.x = move_toward(velocity.x,dir.x*delta*(speed*10), 5)
	velocity.z = move_toward(velocity.z,dir.z*delta*(speed*10), 5)

func jump():
	if not is_on_floor(): return
	velocity.y += jump_velocity
	
	jump_buffer_timer.stop()
	coyote_timer.stop()

func die():
	pass
