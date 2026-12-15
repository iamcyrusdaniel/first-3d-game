@tool
extends SubViewport

@export_tool_button("Generate Picture") var save_trans_action = _save_trans

func _save_trans() -> void:
	await RenderingServer.frame_post_draw

	var img := get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.save_png("res://assets/ui/Enemies/ghost.png")
