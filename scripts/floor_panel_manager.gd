extends Node3D

signal on_event_started

@onready var floorPanels = $FloorPanels.get_children()
var tileCount = 40

func _on_timer_timeout() -> void:
	#var chosenTiles = []
	on_event_started.emit()
	var targets = []
	var tempFloorPanels = floorPanels.duplicate()
	tempFloorPanels.shuffle()
	targets = tempFloorPanels.slice(0, tileCount)
	for floorPanel in targets:
		floorPanel.destroy()
