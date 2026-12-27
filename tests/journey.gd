extends Node

const UIKit = preload("res://scripts/ui_kit.gd")
const MENU := "res://scenes/main_menu.tscn"
const GAME := "res://scenes/game.tscn"
# Обе строки далеко от начала сетки и не помещаются на экране одновременно.
const REPLAY := 103
const CURRENT := 183


func _ready() -> void:
	if OS.get_environment("PROJECT_FACE_TEST") != "isolated" \
			or not OS.get_environment("APPDATA").ends_with("profile") \
			or not OS.get_environment("LOCALAPPDATA").ends_with("profile"):
		get_tree().quit(2)
		return

	var profile := OS.get_environment("APPDATA").replace("\\", "/").simplify_path().to_lower() + "/"
	var save_path := ProjectSettings.globalize_path(Save.SAVE_PATH).replace("\\", "/").simplify_path().to_lower()
	if not save_path.begins_with(profile):
		push_error("JOURNEY: сохранение находится вне изолированного профиля")
		get_tree().quit(2)
		return

	# Переносим только тест, оставляя стартовую сцену для штатной замены.
	await get_tree().process_frame
	reparent(get_tree().root, false)
	var error: String = await _journey()
	if not error.is_empty():
		push_error("JOURNEY: " + error)
		get_tree().quit(1)
		return
	print("JOURNEY PASS")
	get_tree().quit()


func _journey() -> String:
	if GameData.count() <= CURRENT:
		return "Недостаточно уровней для проверки прокрутки"
	Save.reset_progress()
	var id: String = GameData.get_level(REPLAY).id
	Save.data.current_level = CURRENT
	Save.data.coins = 317
	Save.data.best_scores[id] = 50
	Save.save_game()
	var expected := Save.data.duplicate(true)

	if get_tree().change_scene_to_file(MENU) != OK:
		return "Не удалось открыть меню"
	var menu = await _scene(MENU)
	if menu == null or not _press(menu, "menu_levels"):
		return "Не удалось открыть уровни из меню"
	await _settle()
	var cell := _replay_cell(menu)
	if cell == null or not _stars(cell, 1):
		return "До повтора у выбранного уровня должна быть одна звезда"
	# Только первый выбор делаем с ручной прокруткой. При возврате её не трогаем.
	var scroll := cell.get_parent().get_parent() as ScrollContainer
	if scroll == null:
		return "Нет прокрутки сетки"
	scroll.ensure_control_visible(cell)
	await _settle()
	if not scroll.get_global_rect().encloses(cell.get_global_rect()):
		return "Не удалось прокрутить к уровню для первого выбора"
	cell.pressed.emit()
	var game = await _scene(GAME)
	if not _playing(game, REPLAY, "replay") or Save.data != expected:
		return "Выбор пройденного уровня не запустил повтор или изменил сохранение"

	# Единственное разрешённое изменение за обе попытки — новый рекорд.
	expected.best_scores[id] = 100
	for attempt in [1, 2]:
		game.controls.apply_params(game.level.face)
		if not _press(game, "game_finish") or not _press(game.confirm_layer, "game_yes"):
			return "Не удалось подтвердить результат, попытка %d" % attempt
		await _settle()
		if not game.finished or game.running or not _stars(game.result_layer, 3):
			return "Нет результата с тремя звёздами, попытка %d" % attempt
		if Save.data != expected:
			return "Ожидался только рекорд 100 без наград и продвижения, попытка %d" % attempt
		if attempt == 1:
			if not _press(game.result_layer, "game_retry"):
				return "Нет кнопки повторной попытки"
			await _settle()
			if not _playing(game, REPLAY, "replay") or game.controls.get_params() != FaceDefs.defaults():
				return "Ещё раз не перезапустило тот же уровень с исходным лицом"

	if not _press(game.result_layer, "game_levels"):
		return "Нет возврата к уровням из результата"
	menu = await _scene(MENU)
	cell = _replay_cell(menu)
	if cell == null or not _stars(cell, 3):
		return "При возврате сетка не открылась или не обновила три звезды"
	scroll = cell.get_parent().get_parent() as ScrollContainer
	if scroll == null or scroll.scroll_vertical <= 0 or not scroll.get_global_rect().encloses(cell.get_global_rect()):
		return "Сетка не прокрутилась автоматически к выбранному уровню"

	cell.pressed.emit()
	game = await _scene(GAME)
	if not _playing(game, REPLAY, "replay"):
		return "Повторный выбор из сетки не запустил тот же уровень"
	game.pause_button.pressed.emit()
	if not _press(game.pause_layer, "game_levels"):
		return "Нет возврата к уровням из паузы повтора"
	menu = await _scene(MENU)
	if _replay_cell(menu) == null:
		return "После паузы не открылась сетка"
	menu._close_levels()
	await _settle()
	if is_instance_valid(menu.levels_layer) or not _press(menu, "menu_continue"):
		return "Не удалось продолжить кампанию из меню"
	game = await _scene(GAME)
	if not _playing(game, CURRENT, "campaign") or Save.data != expected:
		return "Продолжение должно открыть текущий уровень без изменения прогресса"
	return ""


func _settle() -> void:
	for i in 4:
		await get_tree().process_frame


func _scene(path: String):
	# При неподключённой кнопке не ждём scene_changed бесконечно.
	for i in 30:
		await get_tree().process_frame
		var scene := get_tree().current_scene
		if scene != null and scene.scene_file_path == path:
			await _settle()
			return scene
	return null


func _press(layer: Node, key: String) -> bool:
	if not is_instance_valid(layer):
		return false
	for node in layer.find_children("*", "Button", true, false):
		var button := node as Button
		if button.text == Loc.t(key) and button.is_visible_in_tree() and not button.disabled:
			button.pressed.emit()
			return true
	return false


func _playing(game, index: int, mode: String) -> bool:
	return is_instance_valid(game) and game.running and not game.finished \
			and not is_instance_valid(game.result_layer) and game.level_index == index \
			and game.level.id == GameData.get_level(index).id and GameData.session_active \
			and GameData.session_mode == mode and GameData.session_index == index


func _replay_cell(menu) -> Button:
	if not is_instance_valid(menu) or not is_instance_valid(menu.levels_layer):
		return null
	var grid := menu.levels_layer.find_child("LevelGrid", true, false) as GridContainer
	if grid == null or grid.get_child_count() <= REPLAY:
		return null
	var cell := grid.get_child(REPLAY) as Button
	return cell if cell != null and cell.is_visible_in_tree() and not cell.disabled else null


func _stars(layer: Control, count: int) -> bool:
	if not is_instance_valid(layer):
		return false
	var full := UIKit.icon("rating-full")
	var empty := UIKit.icon("rating-empty")
	var filled := 0
	var total := 0
	for node in layer.find_children("*", "TextureRect", true, false):
		var icon := node as TextureRect
		if not icon.is_visible_in_tree():
			continue
		if icon.texture == full:
			filled += 1
			total += 1
		elif icon.texture == empty:
			total += 1
	return total == 3 and filled == count
