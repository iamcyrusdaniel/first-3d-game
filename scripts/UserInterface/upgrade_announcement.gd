extends Control

@onready var template = $Template
@onready var container = $UpgradeContainer

var threats_upgraded = []

func _ready() -> void:
	visible = false
	GameManager.on_upgrade_announced.connect(func():
		await get_tree().create_timer(0.6).timeout
		visible = true
		offset_transform_position = Vector2(0,600)
		var tween = create_tween().set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self,"offset_transform_position", Vector2(0,0), 0.3)
		tween.play()
		for i in range(threats_upgraded.size()):
			var new_temp = template.duplicate()
			new_temp.get_node("Texture").texture = threats_upgraded[i].icon
			new_temp.get_node("name").text = threats_upgraded[i].name
			new_temp.get_node("Description").text = threats_upgraded[i].upgrade_description
			new_temp.visible = true
			container.add_child(new_temp)
			await get_tree().create_timer(1).timeout
		GameManager.upgrade_chosen = []
		
		await get_tree().create_timer(3).timeout
		GameManager.round_number += 1
		GameManager.on_round_started.emit())
	GameManager.upgrade_message.connect(func(threat):
		threats_upgraded.append(threat))
	GameManager.on_round_started.connect(func():
		visible = false
		threats_upgraded = []
		for child in container.get_children():
			child.queue_free())
