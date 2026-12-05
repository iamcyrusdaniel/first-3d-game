extends CharacterBody3D

@onready var head = $Head
@onready var camera = $Head/SpringArm3D/Camera3D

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

func _process(delta: float) -> void:
	speed = target.speed*5
	print(target)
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
	
func _on_area_3d_area_entered(area: Area3D) -> void:
	print(area)
	if area == target:
		area.velocity = Vector3(5, 5, 5)
