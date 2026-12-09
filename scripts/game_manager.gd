extends Node

signal on_panels_dropped

signal on_round_started
signal on_round_ended

static var round_in_progress:bool = true

func _ready() -> void:
	on_round_started.connect(func():
		round_in_progress = true)
	on_round_ended.connect(func():
		round_in_progress = false)
