extends Control

@onready var floor_panel_manager = $"../../FloorPanelManager"
@onready var announcement_panel = $Announcement
@onready var announcement = $Announcement/Label

var count_down = 3

# Cyrus: "ssdfgghjjjkkkkkklpl,,..//[[[[ooiiuuuuyytttrrewwqqROAST BEEST"

func _ready() -> void:
	floor_panel_manager.on_event_started.connect(func():
		count_down = 3
		announcement_panel.visible = true
		while count_down > 0:
			announcement.text = str(count_down)
			await get_tree().create_timer(0.7).timeout
			count_down -= 1
		announcement.text = "!!!"
		await get_tree().create_timer(1).timeout
		announcement_panel.visible = false)
