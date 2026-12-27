extends Control

# Визуальная проверка всех фотографических слоёв. Запускать только с изолированным APPDATA.
func _ready() -> void:
	if OS.get_environment("PROJECT_FACE_TEST") != "isolated":
		get_tree().quit(2)
		return
	theme = UIKit.make_theme()
	for spec in FaceDefs.discrete():
		var items := []
		for i in range(spec.options.size()):
			var settings := {spec.key: i}
			if spec.key == "head_shape":
				settings.hair_style = 0
			items.append([FaceDefs.option_label(spec.options[i]), settings])
		await page(spec.key, items, 4)
	print("SHOWCASE OK")
	get_tree().quit()


func page(label: String, items: Array, cols: int) -> void:
	for child in get_children():
		child.queue_free()
	await get_tree().process_frame
	var bg := ColorRect.new()
	bg.color = Color("#131722")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var grid := GridContainer.new()
	grid.columns = cols
	grid.position = Vector2(14, 14)
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	add_child(grid)
	var rows := ceili(items.size() / float(cols))
	var cw := (1280.0 - 28.0 - 8.0 * (cols - 1)) / cols
	var ch := (720.0 - 28.0 - 8.0 * (rows - 1)) / rows
	for item in items:
		var cell := Control.new()
		cell.custom_minimum_size = Vector2(cw, ch)
		cell.clip_contents = true
		var panel := ColorRect.new()
		panel.color = Color("#202638")
		panel.size = Vector2(cw, ch)
		cell.add_child(panel)
		var name_label := Label.new()
		name_label.text = String(item[0])
		name_label.position = Vector2(8, 4)
		name_label.add_theme_font_size_override("font_size", 14)
		cell.add_child(name_label)
		var face := FaceRenderer.new()
		var p := FaceDefs.defaults()
		var overrides: Dictionary = item[1]
		for key in overrides.keys():
			p[key] = overrides[key]
		var sc := minf(cw / 310.0, (ch - 26.0) / 470.0)
		face.scale = Vector2(sc, sc)
		face.position = Vector2(cw * 0.5, 26.0 + 165.0 * sc)
		cell.add_child(face)
		face.set_params(p)
		grid.add_child(cell)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://showcase_" + label + ".png")
