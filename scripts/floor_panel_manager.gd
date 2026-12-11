extends Node3D

signal on_event_started

@onready var floorPanels = $FloorPanels.get_children()

@onready var timer = $Timer
@onready var round_timer = $RoundTimer

@export var tileCount = 40

func _ready() -> void:
	round_timer.wait_time = GameManager.round_time
	round_timer.start()
	GameManager.on_round_started.emit()
	await get_tree().create_timer(3).timeout
	timer.timeout.emit()
	timer.start()

func _on_timer_timeout() -> void:
	#var chosenTiles = []
	on_event_started.emit()
	GameManager.on_panels_dropped.emit()
	var targets = []
	var tempFloorPanels = floorPanels.duplicate()
	tempFloorPanels.shuffle()
	targets = tempFloorPanels.slice(0, tileCount)
	for floorPanel in targets:
		floorPanel.destroy()

func _on_round_timer_timeout() -> void:
	timer.stop()
	#for panel in floorPanels.duplicate():
		#panel.cancel_drop()
	GameManager.on_round_ended.emit()
	await get_tree().create_timer(3).timeout
	round_timer.start(GameManager.round_time)
	GameManager.on_round_started.emit()
	await get_tree().create_timer(1).timeout
	timer.timeout.emit()
	timer.start()

func increase_time(addition):
	if round_timer.time_left + addition <= 0:
		round_timer.stop()
		round_timer.timeout.emit()
		return
	round_timer.start(round_timer.time_left + addition)
