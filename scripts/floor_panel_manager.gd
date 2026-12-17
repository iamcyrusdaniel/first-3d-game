extends Node3D

signal on_event_started

@onready var floorPanels = $FloorPanels.get_children()

@onready var timer = $Timer
@onready var round_timer = $RoundTimer

@export var tileCount = 40

func _ready() -> void:
	round_timer.start(GameManager.round_time)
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
	GameManager.on_round_ended.emit()
	
	var chosen_threat = load(GameManager.threat_resources[randi()%GameManager.threat_resources.size()])
	if (randi_range(0,1) == 1 and GameManager.round_number != 3) or GameManager.round_number < 3:
		GameManager.on_threat_announced.emit(chosen_threat)
		await GameManager.on_round_started
		round_timer.start(GameManager.round_time)
		new_threat(chosen_threat)
	else:
		for i in range(min(GameManager.threat_count, 3)):
			var num = randi_range(0, GameManager.threat_count-1)
			while num in GameManager.upgrade_chosen:
				num = randi_range(0, GameManager.threat_count-1)
			GameManager.upgrade_chosen.append(num)
		GameManager.on_upgrade_announced.emit()
		await GameManager.on_round_started
		round_timer.start(GameManager.round_time)
	
	await get_tree().create_timer(1).timeout
	
	timer.timeout.emit()
	timer.start()

func increase_time(addition):
	if round_timer.time_left + addition <= 0:
		round_timer.stop()
		round_timer.timeout.emit()
		return
	round_timer.start(round_timer.time_left + addition)

func new_threat(threat_name:ThreatStats=null):
	#var threat = load(GameManager.threat_resources[randi()%GameManager.threat_resources.size()])
	if not threat_name: return
	GameManager.threat_count += 1
	var threat_object = GameManager.threat_scenes[threat_name.resource_path].instantiate()
	threat_object.position = threat_name.spawning_position
	if "target" in threat_object:
		threat_object.target = %Player
	if "player" in threat_object:
		threat_object.player = %Player
	threat_object.index = GameManager.threat_count-1
	threat_object.type = threat_name
	get_tree().current_scene.add_child(threat_object)
