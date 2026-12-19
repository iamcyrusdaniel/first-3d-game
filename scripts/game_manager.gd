extends Node

signal on_panels_dropped

signal on_round_started
signal on_round_ended

signal on_threat_announced(threat:ThreatStats)
signal on_upgrade_announced()
signal upgrade_message(threat:ThreatStats)

static var saved_keybinds:Dictionary = {"left":"A", "right":"D", "up":"W", "down":"S", "jump":"Space", "dash":"Shift"}

static var threat_resources:Array[String] = []
static var threat_scenes:Dictionary
static var threats_spawned = []
static var threat_count:int = 0
static var upgrade_chosen:Array[int] = []

static var round_number:int = 1
static var round_in_progress:bool = true
static var round_time:int = 30

#func _init() -> void:
	## Oh yeah
	#var files = DirAccess.get_files_at("res://resources/data")
	#for file in files:
		#var resource = "res://resources/data/"+file
		#threat_resources.append(resource)
		#threat_scenes[resource] = load(load(resource).scene)
func _ready() -> void:
	var files = DirAccess.get_files_at("res://resources/data")
	for file in files:
		print(file)
		var resource = "res://resources/data/"+file
		resource = resource.replace(".remap", "")
		threat_resources.append(resource)
		threat_scenes[resource] = load(load(resource).scene)
	on_round_started.connect(func():
		round_in_progress = true)
	on_round_ended.connect(func():
		round_in_progress = false)
