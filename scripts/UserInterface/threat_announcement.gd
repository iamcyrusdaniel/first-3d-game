extends Control

@onready var label = $name
@onready var descript = $Description
@onready var threats = $TextureRect/SubViewport/Threats.get_children()

func _ready() -> void:
	visible = false
	GameManager.on_threat_announced.connect(func(threat_name, threat_description):
		offset_transform_position = Vector2(0,600)
		var tween = create_tween().set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self,"offset_transform_position", Vector2(0,0), 0.3)
		tween.play()
		visible = true
		label.text = threat_name
		descript.text = threat_description
		for threat in threats:
			if threat_name == threat.name:
				threat.visible = true
				continue
			threat.visible = false
		await get_tree().create_timer(3).timeout
		GameManager.round_number += 1
		GameManager.on_round_started.emit())
	GameManager.on_round_started.connect(func():
		visible = false)
