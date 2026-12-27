extends Node


func _ready() -> void:
	if OS.get_environment("PROJECT_FACE_TEST") != "isolated" or not OS.get_environment("APPDATA").ends_with("profile"):
		get_tree().quit(2)
		return
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.size = Vector2(1280, 720)
	add_child(bg)
	var faces: Array[FaceRenderer] = []
	for i in 16:
		var cell := Control.new()
		cell.clip_contents = true
		cell.position = Vector2(320 * (i % 4), 180 * floori(i / 4.0))
		cell.size = Vector2(320, 180)
		add_child(cell)
		var face := FaceRenderer.new()
		face.position = Vector2(160, -71)
		face.pickable = true
		cell.add_child(face)
		face.set_param("outfit", i)
		face.move_part("head", Vector2(-2000, 0))
		faces.append(face)
	for width in [0.6, 1.0, 1.4]:
		for face in faces:
			face.set_param("neck_width", width)
		var original := await capture()
		for i in faces.size():
			var face := faces[i]
			var start: int = ceili(90 + FaceRenderer.COLLARS[i].x)
			# Между краем кожи и горловиной не должно быть просвета.
			for y in range(start + 3, start + 12):
				for x in range(-int(width * 39), int(width * 39)):
					var pixel := original.get_pixelv(Vector2i(face.global_position) + Vector2i(x, y))
					assert(pixel.v > 0.035, str(i, " gap: ", x, ",", y, " at ", width))
			if i == 0:
				for side in [-1, 1]:
					assert(face.part_at(Vector2(side * 38 * width, 141)) == "neck")
					assert(face.part_at(Vector2(side * 42 * width, 141)).is_empty())
		if width == 1.0:
			original.save_png("user://collars.png")
			if not OS.get_cmdline_user_args().has("--collars-only"):
				await check_colors(faces, original)
	print("COLLARS PASS: 16 outfits, 3 widths")
	if not OS.get_cmdline_user_args().has("--collars-only"):
		print("WARDROBE PASS: collars, fabric, original color and picking")
	get_tree().quit()


func capture() -> Image:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func check_colors(faces: Array[FaceRenderer], original: Image) -> void:
	for face in faces:
		face.set_param("outfit_color", 3)
	var red := await capture()
	red.save_png("user://fabric_red.png")
	for face in faces:
		face.set_param("outfit_color", 4)
	var blue := await capture()
	blue.save_png("user://fabric_blue.png")
	for face in faces:
		var colored := 0
		for y in range(92, 231, 4):
			for x in range(-130, 131, 4):
				var point := Vector2i(face.global_position) + Vector2i(x, y)
				var a := red.get_pixelv(point)
				var b := blue.get_pixelv(point)
				if a.r - b.r > 0.2 and b.b - a.b > 0.2:
					colored += 1
					# Фильтрация уменьшенной текстуры смешивает пиксели по обе стороны контура.
					var center := Vector2(x + 0.5, y + 0.5)
					var on_cloth := face.part_at(center) == "outfit"
					if not on_cloth:
						for step in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
							if face.part_at(center + step) == "outfit":
								on_cloth = true
								break
					assert(on_cloth, str(face.params.outfit, " outside fabric: ", center))
		assert(colored > 80, str(face.params.outfit, " insufficient color change: ", colored))
		face.set_param("outfit_color", 0)
	var restored := await capture()
	assert(restored.get_data() == original.get_data())
