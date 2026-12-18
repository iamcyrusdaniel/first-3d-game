extends Node3D

signal on_event_started

@onready var floorPanels = $FloorPanels.get_children()

@onready var timer = $Timer
@onready var round_timer = $RoundTimer

@export var tileCount = 40

func _ready() -> void:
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
