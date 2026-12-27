extends Node

# Запускать только с изолированным APPDATA: тесты проходят уровни и пишут прогресс.
func _ready() -> void:
	if OS.get_environment("PROJECT_FACE_TEST") != "isolated" or FileAccess.file_exists("user://project_face_save.json") and not OS.get_environment("APPDATA").ends_with("profile"):
		get_tree().quit(2)
		return
	check_outfit_scoring()
	Save.reset_progress()
	GameData.start_campaign()
	var game = preload("res://scenes/game.tscn").instantiate()
	add_child(game)
	game.set_process(false)
	await get_tree().process_frame
	var photos := 0
	var ids := {}
	for level in GameData.levels:
		assert(level.time == 300)
		assert(not ids.has(level.id))
		ids[level.id] = true
		assert(FaceScoring.compare(level.face, level.face).score == 100)
		if not level.portrait.is_empty():
			assert(load(level.portrait) is Texture2D)
			photos += 1
	print("LEVELS ", ids.size(), " PHOTOS ", photos)
	assert(ids.size() == 202)
	assert(game.target_portrait.visible and not game.target_face.visible)
	assert(game.timer_strip.modulate.a == 1.0 and game.timer_strip.anchor_right == 1.0)
	assert(game.timer_strip.color == Color.WHITE and game.timer_label.text == "05:00")
	var full_strip_width: float = game.timer_strip_track.size.x
	assert(full_strip_width > 0.0 and is_equal_approx(game.timer_strip.size.x, full_strip_width))
	await capture("game")
	game._process(150.25)
	assert(is_equal_approx(game.timer_strip.anchor_right, 149.75/300.0))
	assert(game.timer_strip.modulate.a == 1.0)
	assert(game.timer_label.text == "02:30")
	await get_tree().process_frame
	assert(is_equal_approx(game.timer_strip_track.size.x, full_strip_width))
	assert(is_equal_approx(game.timer_strip.size.x, full_strip_width * 149.75 / 300.0))
	await capture("timer_half")
	game._pause_game()
	game._process(12.4)
	assert(game.paused and is_equal_approx(game.time_left,149.75))
	game._resume_game()
	game._on_finish_pressed()
	game._process(10.2)
	game._on_pause_pressed()
	assert(not game.paused and not game.running and is_equal_approx(game.time_left,149.75))
	assert(is_equal_approx(game.timer_strip.anchor_right, 149.75/300.0) and game.timer_strip.modulate.a == 1.0)
	game._close_confirm(false)
	assert(game.running)
	game._process(0.76)
	assert(game.timer_label.text == "02:29")
	for extreme in ["min", "max"]:
		var settings := FaceDefs.defaults()
		for spec in FaceDefs.continuous():
			settings[spec.key] = spec[extreme]
		for spec in FaceDefs.discrete():
			settings[spec.key] = 0 if extreme == "min" else spec.options.size()-1
		game.controls.apply_params(settings)
		await get_tree().process_frame
	for spec in FaceDefs.discrete():
		assert(spec.options.size() >= 15)
	for i in range(16):
		var params := FaceDefs.defaults()
		for spec in FaceDefs.discrete():
			params[spec.key] = i
		game.controls.apply_params(params)
		await get_tree().process_frame
	assert(game.player_face.params.outfit_color == 15)
	game._reset_face()
	var color_picker: OptionButton = game.controls._options.outfit_color
	assert(color_picker.selected == 0 and game.controls.get_params().outfit_color == 0)
	assert(game.player_face.params.outfit_color == 0)
	game.controls._select_tab(1)
	var picker: OptionButton = game.controls._options.eye_type
	var base: Dictionary = game.controls.get_params()
	var fixed_head: Variant
	for i in range(picker.item_count):
		picker.select(i)
		picker.item_selected.emit(i)
		base.eye_type = i
		assert(game.controls.get_params() == base and game.player_face.params == base)
		await get_tree().process_frame
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var vertices = head_points(game.player_face)
			if i == 0:
				fixed_head = vertices
			assert(vertices == fixed_head)
	game.controls._sliders.eye_height.value = 0.8
	assert(game.controls.get_params().head_height == base.head_height)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		assert(head_points(game.player_face) == fixed_head)
	game.controls._select_tab(0)
	game._reset_face()
	assert(game.player_face.params == FaceDefs.defaults())
	game.controls.apply_params(game.level.face)
	color_picker.select(3)
	color_picker.item_selected.emit(3)
	assert(game.player_face.params.outfit_color == 3)
	game._process(150.0)
	assert(game.finished and game.timer_strip.anchor_right == 0.0 and game.timer_strip.modulate.a == 1.0 and game.timer_label.text == "00:00")
	assert(Save.data.coins == 120 and Save.data.current_level == 1)
	game._finish_round(true)
	assert(Save.data.coins == 120)
	await get_tree().create_timer(0.9).timeout
	await capture("result")
	game._on_next_pressed()
	game._on_next_pressed()
	assert(game.level_index == 1 and game.timer_strip.anchor_right == 1.0 and game.timer_strip.modulate.a == 1.0)
	assert(color_picker.selected == 0 and game.controls.get_params().outfit_color == 0)
	assert(game.player_face.params.outfit_color == 0)
	await capture("level_putin")
	game._on_finish_pressed()
	game._close_confirm(true)
	game._on_next_pressed()
	assert(game.level_index == 2 and game.running)
	await capture("level_trump")
	game.level = {"portrait":"res://assets/missing.jpg", "face": FaceDefs.defaults()}
	game._show_target(game.target_portrait, game.target_face)
	assert(game.target_portrait.texture == null and game.target_face.visible)
	GameData.start_daily()
	game._load_level(GameData.session_index)
	game.controls.apply_params(game.level.face)
	color_picker.select(4)
	color_picker.item_selected.emit(4)
	assert(game.player_face.params.outfit_color == 4)
	var before := int(Save.data.coins)
	game._finish_round(false)
	assert(Save.data.daily_done and Save.data.daily_score == 100 and Save.data.coins == before + 240)
	var repeat := Save.complete_level(game.level,100,"daily",game.level_index,GameData.count())
	assert(repeat.coins == 0 and not repeat.daily_bonus)
	Save.data.coins = 0
	Save.load_game()
	assert(Save.data.coins == before + 240 and Save.data.current_level == 2)
	Save.data.last_freeze_streak = 7
	Save.data.last_play_date = "2020-01-01"
	Save.register_play()
	assert(Save.data.streak == 1 and Save.data.last_freeze_streak == 0)
	print("PASS: timer, dialogs, portraits, sliders, scoring, progression, daily rewards, saves")
	get_tree().quit()


func check_outfit_scoring() -> void:
	var spec := FaceDefs.def_of("outfit_color")
	assert(spec.weight == 0.0 and spec.default == 0 and spec.options.size() == 16)
	assert(spec.options[0].color == "")
	var target := FaceDefs.defaults()
	target.erase("outfit_color")
	var player := FaceDefs.defaults()
	var perfect := FaceScoring.compare(target, player)
	player.outfit = 1
	var mismatch := FaceScoring.compare(target, player)
	assert(mismatch.groups.style < 100 and not mismatch.mismatches.is_empty())
	var colors := {}
	for i in range(1, spec.options.size()):
		assert(Color.html_is_valid(spec.options[i].color))
		var color := FaceDefs.option_color("outfit_color", i)
		assert(not colors.has(color))
		colors[color] = true
		player.outfit_color = i
		player.outfit = 0
		assert(FaceScoring.compare(target, player) == perfect)
		player.outfit = 1
		assert(FaceScoring.compare(target, player) == mismatch)


func head_points(face: FaceRenderer) -> PackedVector2Array:
	for layer in face._picker.layers:
		if layer.part == "head" and layer.has("points"):
			return layer.points.duplicate()
	assert(false, "Missing head mesh in picker")
	return PackedVector2Array()


func capture(label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://" + label + ".png")
