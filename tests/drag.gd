extends Node

var game
var face: FaceRenderer


func click(point: Vector2, pressed: bool, twice := false, alt := false) -> void:
	var event := InputEventMouseButton.new()
	event.position = face.global_transform * point
	event.global_position = event.position
	event.button_index = MOUSE_BUTTON_LEFT
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	event.pressed = pressed
	event.double_click = twice
	event.alt_pressed = alt
	get_viewport().push_input(event, true)


func motion(point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = face.global_transform * point
	event.global_position = event.position
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(event, true)


func _ready() -> void:
	if OS.get_environment("PROJECT_FACE_TEST") != "isolated" or not OS.get_environment("APPDATA").ends_with("profile"):
		get_tree().quit(2)
		return
	GameData.start_campaign()
	game = preload("res://scenes/game.tscn").instantiate()
	add_child(game)
	game.set_process(false)
	face = game.player_face
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var places := {
		"hair": Vector2(0,-115), "head": Vector2(0,-55),
		"eye_l": Vector2(-38,-10), "eye_r": Vector2(38,-10),
		"brow_l": Vector2(-38,-30), "brow_r": Vector2(38,-30),
		"ear_l": Vector2(-95,17), "ear_r": Vector2(95,17),
		"mouth": Vector2(0,69), "nose": Vector2(0,35),
		"neck": Vector2(0,140), "outfit": Vector2(0,205),
		"beard": Vector2(0,110), "stache": Vector2(12,57), "glasses": Vector2(0,-13),
	}
	var color_picker: OptionButton = game.controls._options.outfit_color
	var delta := Vector2(13,-9)
	for part in places:
		if part == "beard":
			face.set_param("facial_hair", 4)
		if part == "glasses":
			face.set_param("glasses", 1)
		await RenderingServer.frame_post_draw
		var pos: Vector2 = places[part]
		for r in range(0, 23, 2):
			if face.part_at(pos) == part:
				break
			for angle in 12:
				pos = places[part] + Vector2(r,0).rotated(angle * TAU / 12)
				if face.part_at(pos) == part:
					break
		assert(face.part_at(pos) == part, part)
		click(pos, true)
		assert(game.player_stage.active == part, part)
		motion(pos + delta)
		click(pos + delta, false)
		assert(game.player_stage.active == "")
		assert(face.offset_for(part).is_equal_approx(delta), str(part, face.offsets))
		assert(face.offsets.size() == 1)
		if part == "outfit":
			color_picker.select(3)
			color_picker.item_selected.emit(3)
			assert(face.params.outfit_color == 3 and game.controls.get_params().outfit_color == 3)
			assert(face.offset_for("outfit").is_equal_approx(delta))
		await RenderingServer.frame_post_draw
		assert(face.part_at(pos + delta) == part or face.part_at(pos + delta, true) == part, part)
		click(pos + delta, true, true, face.part_at(pos + delta) != part)
		click(pos + delta, false)
		assert(face.offsets.is_empty(), part)
		print("DRAG OK ", part)
	assert(face.part_at(Vector2(-38,-10)) == "eye_l")
	assert(face.params.outfit_color == 3)
	game._reset_face()
	assert(face.params.outfit_color == 0)
	await RenderingServer.frame_post_draw
	click(places.mouth, true)
	motion(places.mouth + delta)
	game._pause_game()
	motion(places.mouth - delta)
	click(places.mouth - delta, false)
	assert(game.player_stage.active.is_empty() and face.offset_for("mouth").is_equal_approx(delta))
	game._resume_game()
	await RenderingServer.frame_post_draw
	game.controls._sliders.head_width.value = 1.1
	assert(face.offset_for("mouth").is_equal_approx(delta))
	assert(face.scoring_params().mouth_height < face.params.mouth_height)
	color_picker.select(4)
	color_picker.item_selected.emit(4)
	game._reset_positions()
	assert(face.offsets.is_empty() and is_equal_approx(face.params.head_width, 1.1))
	assert(face.params.outfit_color == 4 and color_picker.selected == 4)
	face.move_part("outfit", delta)
	face.move_part("hair", Vector2(11, 3))
	game._finish_round(false)
	await RenderingServer.frame_post_draw
	var found := false
	for node in game.result_layer.find_children("*", "Node2D", true, false):
		if node is FaceRenderer and node.visible:
			assert(node.offsets == face.offsets and not node.pickable)
			assert(node.params.outfit_color == 4 and node.offset_for("outfit").is_equal_approx(delta))
			found = true
	assert(found)
	game._load_level(1)
	assert(face.offsets.is_empty() and face.params.outfit_color == 0 and color_picker.selected == 0)
	print("DRAG PASS: 15 parts, double click, pause, scoring, result and new level")
	get_tree().quit()
