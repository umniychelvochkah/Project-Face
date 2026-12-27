extends Node


func _ready() -> void:
	if OS.get_environment("PROJECT_FACE_TEST") != "isolated":
		get_tree().quit(2)
		return
	for language in ["ru", "en"]:
		Loc.lang = language
		var menu = preload("res://scenes/main_menu.tscn").instantiate()
		add_child(menu)
		await settle()
		assert(menu.theme.default_font.get_font_name().contains("Onest"))
		assert(menu.theme.default_font.has_char(0x042F))
		check_layout(menu)
		menu._open_settings()
		await settle()
		check_layout(menu)
		menu.queue_free()
		await get_tree().process_frame
		GameData.start_campaign()
		var game = preload("res://scenes/game.tscn").instantiate()
		add_child(game)
		game.set_process(false)
		await settle()
		var initial: Transform2D = game.player_face.global_transform
		var outfit: OptionButton = game.controls._options.outfit
		var color_picker: OptionButton = game.controls._options.outfit_color
		var swatch: PanelContainer = game.controls._swatches.outfit_color
		var row := color_picker.get_parent()
		assert(row.get_parent() == outfit.get_parent().get_parent())
		assert(row.get_index() == outfit.get_parent().get_index() + 1)
		assert(row.get_child(0).text == ("Цвет одежды" if language == "ru" else "Outfit color"))
		assert(color_picker.item_count == 16 and color_picker.selected == 0)
		assert(color_picker.text == ("00   Исходный" if language == "ru" else "00   Original"))
		for i in range(game.controls._panes.size()):
			game.controls._select_tab(i)
			await settle()
			var style_tab: bool = FaceControls.TABS[i][0] == "style"
			assert(color_picker.is_visible_in_tree() == style_tab)
			assert(swatch.is_visible_in_tree() == style_tab)
			check_layout(game)
			for option: OptionButton in game.controls._options.values():
				if not option.is_visible_in_tree():
					continue
				for index in range(option.item_count):
					option.select(index)
					option.item_selected.emit(index)
					await get_tree().process_frame
					assert(game.player_face.global_transform == initial)
					if option == color_picker:
						assert(game.player_face.params.outfit_color == index)
						assert(option.get_selected_id() == index and option.text.begins_with("%02d   " % index))
						assert((option.icon != null) == (index != 0))
						var expected := UIKit.SURFACE3 if index == 0 else FaceDefs.option_color("outfit_color", index)
						var panel := swatch.get_theme_stylebox("panel") as StyleBoxFlat
						assert(panel.bg_color.is_equal_approx(expected))
					var font := option.get_theme_font("font")
					var width := font.get_string_size(option.text, HORIZONTAL_ALIGNMENT_LEFT, -1, option.get_theme_font_size("font_size")).x
					assert(width + 48 + (22 if option.icon else 0) <= option.size.x, option.text)
		print("LAYOUT OK ", language, " ", game.size)
		game.queue_free()
		await get_tree().process_frame
	get_tree().quit()


func settle() -> void:
	for i in range(4):
		await get_tree().process_frame


func check_layout(scene: Control) -> void:
	for node in scene.find_children("*", "Control", true, false):
		if node is Label or node is Button:
			assert(node.get_theme_font("font").get_font_name().contains("Onest"), str(node))
		if node is OptionButton:
			assert(node.get_popup().get_theme_font("font").get_font_name().contains("Onest"))
	assert(scene.get_theme_font("font", "TooltipLabel").get_font_name().contains("Onest"))
	for node in scene.find_children("*", "Button", true, false):
		if node.is_visible_in_tree():
			var rect: Rect2 = node.get_global_rect()
			assert(rect.end.x <= scene.size.x + 1, str(node.text, " ", rect))
			if node is not OptionButton:
				assert(rect.end.y <= scene.size.y + 1, str(node.text, " ", rect))
