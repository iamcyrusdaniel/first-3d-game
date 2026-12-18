extends Button

func _pressed() -> void:
	$"..".visible = false
	$"../../Main".visible = true
