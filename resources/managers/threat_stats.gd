extends Resource
class_name ThreatStats

@export var name:String
@export var icon:Texture2D
@export_multiline("Write description here...") var description:String
@export_multiline("Write upgrade description here...") var upgrade_description:String

@export var spawning_position:Vector3
@export_file() var scene:String
