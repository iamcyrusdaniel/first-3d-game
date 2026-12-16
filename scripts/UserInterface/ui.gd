extends Control

@onready var floor_panel_manager = %FloorPanelManager
@onready var announcement_panel = $Announcement
@onready var announcement = $Announcement/Label
@onready var game_timer = $GameTimer/Label

@onready var health_bar = $HealthBar

@onready var dashLabel = $GameTimer2/Label
@onready var dashTimer = %Player.get_node("AbilityTimer")
@onready var round_timer = floor_panel_manager.get_node("RoundTimer")


var count_down = 3
var lives = 3

# Cyrus: "ssdfgghjjjkkkkkklpl,,..//[[[[ooiiuuuuyytttrrewwqqROAST BEEST"

# Btw Cyrus, do not add new hearts, the system works with the health property of the player. DO NOT ADD NEW HEARTS.

func _ready() -> void:
	lives = %Player.health
	for index in %Player.health-1:
		var newHeart = $HealthBar/Heart.duplicate()
		health_bar.add_child(newHeart)
	%Player.on_died.connect(func():
		health_bar.get_child(lives-1).texture = load("res://assets/ui/MissingHeart.png")
		lives -= 1
		if lives == 0: 
			Engine.time_scale = 0.0
			$LoseScreen.visible = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			return)
	floor_panel_manager.on_event_started.connect(func():
		count_down = 3
		announcement_panel.visible = true
		while count_down > 0:
			announcement.text = str(count_down)
			await get_tree().create_timer(0.68).timeout
			count_down -= 1
		announcement.text = "!!!"
		await get_tree().create_timer(1).timeout
		announcement_panel.visible = false)

func _process(_delta: float) -> void:
	if dashTimer.time_left == 0.0:
		dashLabel.text = "Dash Ready!"
	else:
		dashLabel.text = str(floor(dashTimer.time_left * 10) / 10)
	game_timer.text = str(int(round_timer.time_left))

func _on_try_again_pressed() -> void:
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file(get_tree().current_scene.scene_file_path)
