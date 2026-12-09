extends MeshInstance3D

@onready var DropTimer = $DropTimer
@onready var ReturnTimer = $ReturnTimer
@onready var warningColor = $MeshInstance3D
@onready var hitbox = $StaticBody3D
@onready var originalPosition = global_position

var fall = false

func _ready() -> void:
	GameManager.on_round_ended.connect(func():
		fall = false
		warningColor.visible = false)

func _process(_delta: float) -> void:
	if fall:
		global_position = global_position.move_toward(originalPosition - Vector3(0, 10, 0), 1 * 1)
	else:
		global_position = global_position.move_toward(originalPosition, 1 * 1)

func destroy():
	warningColor.visible = true
	DropTimer.start()

func _on_drop_timer_timeout() -> void:
	warningColor.visible = false
	if GameManager.round_in_progress:
		fall = true
		ReturnTimer.start()

func _on_return_timer_timeout() -> void:
	self.visible = true
	fall = false
