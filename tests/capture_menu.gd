extends Node

func _ready() -> void:
	if OS.get_environment("PROJECT_FACE_TEST") != "isolated":
		get_tree().quit(2)
		return
	var menu = preload("res://scenes/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://menu.png")
	get_tree().quit()
