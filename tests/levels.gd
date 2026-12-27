extends Node


func _ready() -> void:
	if OS.get_environment("PROJECT_FACE_TEST") != "isolated" \
			or not OS.get_environment("APPDATA").ends_with("profile") \
			or not OS.get_environment("LOCALAPPDATA").ends_with("profile"):
		get_tree().quit(2)
		return
	assert(GameData.count() == 202)
	for language in ["ru", "en"]:
		for current in [0, 27, 151, 202]:
			Save.reset_progress()
			Loc.lang = language
			Save.data.current_level = current
			for i in GameData.count():
				if i % 4 != 0:
					Save.data.best_scores[GameData.get_level(i).id] = [0, 45, 68, 80][i % 4]
			var menu = preload("res://scenes/main_menu.tscn").instantiate()
			add_child(menu)
			await settle()
			assert(menu.levels_button.text == ("УРОВНИ" if language == "ru" else "LEVELS"))
			assert(not menu.levels_button.disabled)
			await click(menu.levels_button)
			await settle()
			assert(menu.levels_layer != null)
			var grid: GridContainer = menu.levels_layer.find_child("LevelGrid", true, false)
			var scroll := grid.get_parent() as ScrollContainer
			assert(grid.get_child_count() == 202 and scroll.clip_contents)
			assert(Rect2(Vector2.ZERO, menu.size).encloses(scroll.get_global_rect()))
			var target := grid.get_child(mini(current, 201)) as Button
			assert(scroll.get_global_rect().encloses(target.get_global_rect()), str(current, " ", target.get_global_rect(), " ", scroll.get_global_rect()))
			for i in GameData.count():
				var button := grid.get_child(i) as Button
				var number := button.find_children("*", "Label", true, false)[0] as Label
				assert(number.text == str(i + 1) and number.get_theme_font("font").get_font_name().contains("Onest"))
				assert(button.disabled == (i > current))
				assert(button.get_global_rect().end.x <= scroll.get_global_rect().end.x)
				var icons := button.find_children("*", "TextureRect", true, false)
				assert(icons.size() == (3 if i < current else 1))
				for n in icons.size():
					var icon := icons[n] as TextureRect
					assert(number.get_global_rect().end.y <= icon.global_position.y)
					assert(button.get_global_rect().encloses(icon.get_global_rect()))
					var expected := "play" if i == current else "lock"
					if i < current:
						expected = "rating-full" if n < i % 4 else "rating-empty"
					assert(icon.texture == UIKit.icon(expected))
			if current == 27:
				await get_tree().create_timer(0.2).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("user://levels_%s.png" % language)
			if current == 0:
				await click(grid.get_child(1))
				assert(not GameData.session_active and is_instance_valid(menu.levels_layer))
				var close := menu.levels_layer.find_children("*", "Button", true, false)[0] as Button
				assert(close.icon == UIKit.icon("x"))
				await click(close)
			else:
				var event := InputEventKey.new()
				event.keycode = KEY_ESCAPE
				event.pressed = true
				get_viewport().push_input(event, true)
				event.pressed = false
				get_viewport().push_input(event, true)
			await settle()
			assert(menu.levels_layer == null, str("Still open: ", current))
			assert(menu.levels_button.has_focus(), str("Focus: ", get_viewport().gui_get_focus_owner(), " mode: ", menu.levels_button.get_focus_mode_with_override(), " at ", current))
			menu.queue_free()
			await get_tree().process_frame
	print("LEVELS PASS: 202 cells, stars, locks, scrolling, close, Esc, RU/EN")
	get_tree().quit()


func settle() -> void:
	for i in 5:
		await get_tree().process_frame


func click(button: Button) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = button.get_global_rect().get_center()
	get_viewport().push_input(motion, true)
	await get_tree().process_frame
	assert(get_viewport().gui_get_hovered_control() == button, str(button, " ", motion.position, " hover: ", get_viewport().gui_get_hovered_control()))
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = button.get_global_rect().get_center()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		get_viewport().push_input(event, true)
		await get_tree().process_frame
