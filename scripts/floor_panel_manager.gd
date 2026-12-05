extends Node3D

@onready var floorPanels = $FloorPanels.get_children()
var tileCount = 80

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_timer_timeout() -> void:
	var chosenTiles = []
	var targets = []
	var tempFloorPanels = floorPanels.duplicate()
	tempFloorPanels.shuffle()
	targets = tempFloorPanels.slice(0, tileCount)
	for floorPanel in targets:
		floorPanel.destroy()
