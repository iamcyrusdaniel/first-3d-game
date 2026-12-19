extends HSlider

@export var text:Label

var init:String

func _ready() -> void:
	init = text.text

func _on_value_changed(stu_value: float) -> void:
	text.text = init + ": " + str(stu_value)
	Engine.time_scale = stu_value
