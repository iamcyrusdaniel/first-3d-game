extends MeshInstance3D

@onready var DropTimer = $DropTimer
@onready var ReturnTimer = $ReturnTimer
@onready var warningColor = $MeshInstance3D
@onready var hitbox = $StaticBody3D
var fall = false
@onready var originalPosition = global_position

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if fall:
		global_position = global_position.move_toward(originalPosition - Vector3(0, 10, 0), 1 * 1)
	else:
		global_position = global_position.move_toward(originalPosition, 1 * 1)
func destroy():
	warningColor.visible = true
	DropTimer.start()

func _on_drop_timer_timeout() -> void:
	warningColor.visible = false
	fall = true
	ReturnTimer.start()

func _on_return_timer_timeout() -> void:
	self.visible = true
	fall = false
