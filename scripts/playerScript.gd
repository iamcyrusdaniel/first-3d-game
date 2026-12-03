extends CharacterBody3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("hello")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var direction = Input.get_vector("left", "right", "up", "down")
	velocity = Vector3(direction.x, 0, direction.y)
	move_and_slide()
