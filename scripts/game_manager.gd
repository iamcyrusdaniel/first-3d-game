extends Node

signal on_panels_dropped

signal on_round_started
signal on_round_ended

signal on_threat_announced(threat_name:String)

static var threat_resources:Array[String] = []
static var threat_scenes:Dictionary
static var threats_spawned = []

static var round_number:int = 1
static var round_in_progress:bool = true
static var round_time:int = 30

func _init() -> void:
	# Oh yeah
	var files = DirAccess.get_files_at("res://resources/data")
	for file in files:
		var resource = "res://resources/data/"+file
		threat_resources.append(resource)
		threat_scenes[resource] = load(load(resource).scene)
func _ready() -> void:
	on_round_started.connect(func():
		round_in_progress = true)
	on_round_ended.connect(func():
		round_in_progress = false)
