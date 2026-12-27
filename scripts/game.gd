extends Control

const PortraitStage = preload("res://scripts/portrait_stage.gd")
const UIKit = preload("res://scripts/ui_kit.gd")

var level: Dictionary = {}
var level_index := 0
var time_left := float(GameData.ROUND_SECONDS)
var time_limit := float(GameData.ROUND_SECONDS)
var timer_strip: ColorRect
var timer_strip_track: Control
var content_area: Control
var running := false
var paused := false
var finished := false

var target_face: FaceRenderer
var player_face: FaceRenderer
var target_portrait: TextureRect
var target_stage: Control
var controls: FaceControls

var timer_label: Label
var level_label: Label
var coins_label: Label
var target_name_label: Label
var target_category_label: Label
var difficulty_stars: HBoxContainer
var player_stage: PortraitStage
var finish_button: Button
var pause_button: Button

var result_layer: Control
var pause_layer: Control
var confirm_layer: Control


func _ready() -> void:
	theme = UIKit.make_theme()
	_build_background()
	_build_topbar()
	_build_content()

	if not GameData.session_active:
		GameData.start_campaign()
	_load_level(GameData.session_index)


func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = UIKit.radial_texture(Color("#161b28"), Color("#0a0c12"))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(bg)
	add_child(bg)


func _build_topbar() -> void:
	var bar_margin := MarginContainer.new()
	bar_margin.anchor_right = 1.0
	bar_margin.offset_bottom = 70.0
	bar_margin.add_theme_constant_override("margin_left", 20)
	bar_margin.add_theme_constant_override("margin_right", 20)
	bar_margin.add_theme_constant_override("margin_top", 12)
	bar_margin.add_theme_constant_override("margin_bottom", 8)
	add_child(bar_margin)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	bar_margin.add_child(bar)

	var brand := HBoxContainer.new()
	brand.add_theme_constant_override("separation", 5)
	brand.add_child(UIKit.label("PROJECT", 18, UIKit.TEXT))
	brand.add_child(UIKit.label("FACE", 18, UIKit.ACCENT))
	bar.add_child(brand)

	level_label = UIKit.label("", 12, UIKit.MUTED)
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(level_label)
	bar.add_child(UIKit.spacer())

	timer_label = UIKit.label("05:00", 22, UIKit.TEXT)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var timer_panel := PanelContainer.new()
	timer_panel.custom_minimum_size = Vector2(124, 44)
	timer_panel.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE2, 10, UIKit.SURFACE3, 1))
	var clock := UIKit.vbox(2)
	var clock_row := UIKit.hbox(7)
	clock_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var dial := TextureRect.new()
	dial.texture = UIKit.icon("timer")
	dial.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	clock_row.add_child(dial)
	clock_row.add_child(timer_label)
	clock.add_child(clock_row)
	timer_strip_track = Control.new()
	timer_strip_track.custom_minimum_size = Vector2(0, 3)
	timer_strip_track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	timer_strip_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timer_strip_track.clip_contents = true
	timer_strip = ColorRect.new()
	timer_strip.color = Color.WHITE
	timer_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timer_strip.anchor_left = 0.0
	timer_strip.anchor_top = 0.0
	timer_strip.anchor_right = 1.0
	timer_strip.anchor_bottom = 1.0
	timer_strip_track.add_child(timer_strip)
	clock.add_child(timer_strip_track)
	timer_panel.add_child(UIKit.margins(clock, 11, 3, 11, 5))
	bar.add_child(timer_panel)

	bar.add_child(UIKit.spacer())

	coins_label = UIKit.label("", 13, UIKit.MUTED)
	coins_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(coins_label)

	pause_button = Button.new()
	pause_button.text = ""
	pause_button.tooltip_text = Loc.t("game_pause")
	pause_button.custom_minimum_size = Vector2(46, 44)
	UIKit.apply_button(pause_button, "ghost", 44, "pause")
	pause_button.pressed.connect(_on_pause_pressed)
	bar.add_child(pause_button)


func _build_content() -> void:
	var content := MarginContainer.new()
	content.anchor_right = 1.0
	content.anchor_bottom = 1.0
	content.offset_left = 20.0
	content.offset_right = -20.0
	content.offset_top = 78.0
	content.offset_bottom = -18.0
	add_child(content)
	content_area = content

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	content.add_child(row)

	var target_card := _make_card(300.0, 3.0)
	row.add_child(target_card)
	_build_target_card(target_card)

	var player_card := _make_card(340.0, 3.3)
	row.add_child(player_card)
	_build_player_card(player_card)

	var controls_card := _make_card(510.0, 4.7)
	row.add_child(controls_card)
	_build_controls_card(controls_card)


func _make_card(min_width: float, ratio: float) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = min_width
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = ratio
	panel.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE, 18, Color("#252b3b"), 1))
	return panel


func _build_target_card(panel: PanelContainer) -> void:
	var box := UIKit.vbox(10)
	var margin := UIKit.margins(box, 16, 14, 16, 14)
	panel.add_child(margin)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.add_child(UIKit.label(Loc.t("game_target"), 12, UIKit.MUTED))
	head.add_child(UIKit.spacer())
	difficulty_stars = UIKit.stars(5, 14)
	head.add_child(difficulty_stars)
	box.add_child(head)

	var stage_data := _make_stage(Color("#252c3e"), Color("#12151e"), 320.0)
	target_stage = stage_data[0]
	target_face = stage_data[1]
	target_portrait = stage_data[2]
	box.add_child(target_stage)

	target_name_label = UIKit.label(Loc.t("game_hidden_name"), 15, UIKit.MUTED)
	target_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(target_name_label)

	target_category_label = UIKit.label("", 11, UIKit.SURFACE3.lightened(0.25))
	target_category_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(target_category_label)


func _build_player_card(panel: PanelContainer) -> void:
	var box := UIKit.vbox(8)
	var margin := UIKit.margins(box, 16, 14, 16, 12)
	panel.add_child(margin)

	var head := HBoxContainer.new()
	head.add_child(UIKit.label(Loc.t("game_your_face"), 12, UIKit.MUTED))
	head.add_child(UIKit.spacer())
	var align := Button.new()
	align.text = Loc.t("game_align")
	UIKit.apply_button(align, "plain", 30, "scan-face")
	align.add_theme_font_size_override("font_size", 12)
	align.pressed.connect(_reset_positions)
	head.add_child(align)
	box.add_child(head)

	var stage_data := _make_stage(Color("#2c3246"), Color("#151822"), 405.0, true)
	var stage: Control = stage_data[0]
	player_face = stage_data[1]
	player_stage = stage
	player_stage.setup(player_face)
	player_face.set_params(FaceDefs.defaults())
	box.add_child(stage)

	var hint := UIKit.label(Loc.t("game_tip"), 13, UIKit.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(hint)


func _build_controls_card(panel: PanelContainer) -> void:
	var box := UIKit.vbox(10)
	var margin := UIKit.margins(box, 14, 12, 14, 14)
	panel.add_child(margin)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.add_child(UIKit.label(Loc.t("game_controls"), 12, UIKit.MUTED))
	head.add_child(UIKit.spacer())
	var reset_button := Button.new()
	reset_button.text = ""
	reset_button.tooltip_text = Loc.t("game_reset")
	reset_button.custom_minimum_size = Vector2(34, 30)
	UIKit.apply_button(reset_button, "plain", 30, "rotate-ccw")
	reset_button.add_theme_font_size_override("font_size", 18)
	reset_button.pressed.connect(_reset_face)
	head.add_child(reset_button)
	box.add_child(head)

	controls = FaceControls.new()
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.size_flags_vertical = Control.SIZE_EXPAND_FILL
	controls.custom_minimum_size.y = 300
	box.add_child(controls)
	controls.setup(player_face)

	finish_button = Button.new()
	finish_button.text = Loc.t("game_finish")
	finish_button.custom_minimum_size.y = 54
	UIKit.apply_button(finish_button, "accent", 54, "check")
	finish_button.add_theme_font_size_override("font_size", 17)
	finish_button.pressed.connect(_on_finish_pressed)
	box.add_child(finish_button)


func _make_stage(inner: Color, outer: Color, min_height: float, editable := false) -> Array:
	var stage := PortraitStage.new() if editable else Control.new()
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.custom_minimum_size.y = min_height
	stage.clip_contents = true
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var tex := TextureRect.new()
	tex.texture = UIKit.radial_texture(inner, outer)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_SCALE
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(tex)
	stage.add_child(tex)

	var portrait := TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.visible = false
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	UIKit.full_rect(portrait)
	stage.add_child(portrait)

	var face := FaceRenderer.new()
	stage.add_child(face)

	var update := func() -> void:
		var s := minf(stage.size.x / 300.0, stage.size.y / 440.0)
		face.scale = Vector2(s, s)
		face.position = Vector2(stage.size.x * 0.5, stage.size.y * 0.46)

	stage.resized.connect(update)
	update.call()
	return [stage, face, portrait]


func _show_target(photo: TextureRect, fallback: FaceRenderer) -> void:
	var path := String(level.get("portrait", ""))
	photo.texture = null
	if not path.is_empty() and ResourceLoader.exists(path, "Texture2D"):
		photo.texture = load(path) as Texture2D
	photo.visible = photo.texture != null
	fallback.visible = not photo.visible
	if fallback.visible:
		fallback.set_params(level["face"])


func _set_running(value: bool) -> void:
	running = value
	content_area.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED
	if not value:
		player_stage.stop_drag()
		var focus := get_viewport().gui_get_focus_owner()
		if focus:
			focus.release_focus()
		controls.close_popups()


func _load_level(index: int) -> void:
	level_index = index
	level = GameData.get_level(index)
	time_limit = float(level.get("time", GameData.ROUND_SECONDS))
	time_left = time_limit
	finished = false
	paused = false

	for layer in [result_layer, pause_layer, confirm_layer]:
		if is_instance_valid(layer):
			layer.queue_free()
	result_layer = null
	pause_layer = null
	confirm_layer = null

	_show_target(target_portrait, target_face)
	controls.apply_params(FaceDefs.defaults())

	target_name_label.text = Loc.t("game_hidden_name")
	target_category_label.text = Loc.t("cat_" + String(level.get("category", "actor")))
	var diff := int(level.get("difficulty", 2))
	UIKit.fill_stars(difficulty_stars, diff)

	if GameData.session_mode == "daily":
		level_label.text = Loc.t("game_daily") + "  ·  ×2"
	else:
		level_label.text = Loc.t("game_level") % [index + 1, GameData.count()]
		if GameData.session_mode == "replay":
			level_label.text += "  ·  " + Loc.t("game_replay")

	_update_coins()
	_update_timer_label()
	pause_button.disabled = false
	finish_button.disabled = false
	_set_running(true)


func _reset_positions() -> void:
	if running:
		player_stage.stop_drag()
		player_face.reset_positions()


func _reset_face() -> void:
	if not running:
		return
	controls.apply_params(FaceDefs.defaults())


func _update_coins() -> void:
	coins_label.text = "%s: %d" % [Loc.t("menu_coins"), int(Save.data["coins"])]


func _update_timer_fill() -> void:
	var ratio := clampf(time_left / time_limit, 0.0, 1.0) if time_limit > 0.0 else 0.0
	timer_strip.modulate.a = 1.0
	timer_strip.anchor_left = 0.0
	timer_strip.anchor_right = ratio


func _update_timer_label() -> void:
	var seconds := ceili(time_left)
	timer_label.text = "%02d:%02d" % [seconds / 60, seconds % 60]
	timer_label.add_theme_color_override("font_color", UIKit.DANGER if seconds <= 20 else UIKit.TEXT)
	_update_timer_fill()


func _process(delta: float) -> void:
	if not running:
		return
	var previous := ceili(time_left)
	time_left = maxf(time_left - delta, 0.0)
	if ceili(time_left) != previous:
		_update_timer_label()
	else:
		_update_timer_fill()
	if time_left <= 0.0:
		_finish_round(true)


func _on_finish_pressed() -> void:
	if not running:
		return
	_show_confirm()


func _on_pause_pressed() -> void:
	if finished or is_instance_valid(confirm_layer):
		return
	if paused:
		_resume_game()
	else:
		_pause_game()


func _pause_game() -> void:
	if not running:
		return
	paused = true
	_set_running(false)
	_show_pause()


func _resume_game() -> void:
	if not paused:
		return
	paused = false
	if is_instance_valid(pause_layer):
		pause_layer.queue_free()
	pause_layer = null
	if not finished and time_left > 0:
		_set_running(true)


func _show_confirm() -> void:
	if is_instance_valid(confirm_layer):
		return
	_set_running(false)

	confirm_layer = _make_overlay()
	var center := CenterContainer.new()
	UIKit.full_rect(center)
	confirm_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(460, 230)
	card.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE, 18, Color("#2d3447"), 1))
	center.add_child(card)

	var box := UIKit.vbox(16)
	card.add_child(UIKit.margins(box, 24, 22, 24, 22))

	var title := UIKit.label(Loc.t("game_confirm"), 18, UIKit.TEXT)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(UIKit.spacer())

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)

	var no_button := Button.new()
	no_button.text = Loc.t("game_no")
	no_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIKit.apply_button(no_button, "ghost", 48, "x")
	no_button.pressed.connect(_close_confirm.bind(false))
	buttons.add_child(no_button)

	var yes_button := Button.new()
	yes_button.text = Loc.t("game_yes")
	yes_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIKit.apply_button(yes_button, "accent", 48, "check")
	yes_button.pressed.connect(_close_confirm.bind(true))
	buttons.add_child(yes_button)

	add_child(confirm_layer)


func _close_confirm(confirm: bool) -> void:
	if not is_instance_valid(confirm_layer) or finished:
		return
	confirm_layer.queue_free()
	confirm_layer = null
	if confirm:
		_finish_round(false)
	else:
		if not finished and time_left > 0:
			_set_running(true)


func _show_pause() -> void:
	if is_instance_valid(pause_layer):
		return
	pause_layer = _make_overlay()
	var center := CenterContainer.new()
	UIKit.full_rect(center)
	pause_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(420, 280)
	card.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE, 18, Color("#2d3447"), 1))
	center.add_child(card)

	var box := UIKit.vbox(14)
	card.add_child(UIKit.margins(box, 26, 24, 26, 24))

	var title := UIKit.label(Loc.t("game_paused"), 24, UIKit.TEXT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var hint := UIKit.label(Loc.t("game_pause_hint"), 12, UIKit.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(hint)
	box.add_child(UIKit.spacer())

	var resume_button := Button.new()
	resume_button.text = Loc.t("game_resume")
	UIKit.apply_button(resume_button, "accent", 50, "play")
	resume_button.pressed.connect(_resume_game)
	box.add_child(resume_button)

	var menu_button := Button.new()
	menu_button.text = Loc.t("game_levels") if GameData.session_mode == "replay" else Loc.t("game_to_menu")
	UIKit.apply_button(menu_button, "ghost", 46, "grid" if GameData.session_mode == "replay" else "house")
	menu_button.pressed.connect(_go_menu)
	box.add_child(menu_button)

	add_child(pause_layer)


func _make_overlay() -> Control:
	var layer := Control.new()
	UIKit.full_rect(layer)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP

	var scrim := ColorRect.new()
	scrim.color = Color(0.02, 0.03, 0.05, 0.78)
	UIKit.full_rect(scrim)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(scrim)

	layer.modulate.a = 0.0
	var tween := create_tween().bind_node(layer)
	tween.tween_property(layer, "modulate:a", 1.0, 0.14)
	return layer


func _finish_round(out_of_time: bool) -> void:
	if finished:
		return
	finished = true
	_set_running(false)
	pause_button.disabled = true
	finish_button.disabled = true

	for layer in [pause_layer, confirm_layer]:
		if is_instance_valid(layer):
			layer.queue_free()
	pause_layer = null
	confirm_layer = null

	var score_data := FaceScoring.compare(level["face"], player_face.scoring_params())
	var outcome := Save.complete_level(
		level, int(score_data["score"]), GameData.session_mode, level_index, GameData.count()
	)
	_update_coins()
	_show_result(score_data, outcome, out_of_time)


func _show_result(score_data: Dictionary, outcome: Dictionary, out_of_time: bool) -> void:
	if is_instance_valid(result_layer):
		result_layer.queue_free()
	result_layer = _make_overlay()

	var center := CenterContainer.new()
	UIKit.full_rect(center)
	result_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(900, 610)
	card.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE, 20, Color("#30384c"), 1))
	center.add_child(card)

	var box := UIKit.vbox(12)
	var margin := UIKit.margins(box, 24, 20, 24, 20)
	card.add_child(margin)

	# header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	box.add_child(header)
	header.add_child(UIKit.label(Loc.t("game_result"), 22, UIKit.TEXT))
	var replay := GameData.session_mode == "replay"
	if GameData.session_mode == "daily":
		header.add_child(UIKit.label(Loc.t("game_daily_done"), 11, UIKit.SUCCESS))
	elif replay:
		header.add_child(UIKit.label(Loc.t("game_replay"), 11, UIKit.TEAL))
	header.add_child(UIKit.spacer())
	if out_of_time:
		header.add_child(UIKit.label(Loc.t("game_out_of_time"), 12, UIKit.DANGER))

	# portraits + score
	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 22)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(content)

	var left := _result_portrait_column(
		Loc.t("game_original"), level["face"], true
	)
	content.add_child(left)

	var middle := _result_score_column(score_data, outcome)
	content.add_child(middle)

	var right := _result_portrait_column(
		Loc.t("game_your_result"), player_face.params, false
	)
	content.add_child(right)

	# what to improve
	var mismatches: Array = score_data["mismatches"]
	if not mismatches.is_empty():
		var parts: Array = []
		for m in mismatches:
			parts.append("%s %d%%" % [Loc.t("group_" + String(m["key"])), int(m["pct"])])
		var improve := UIKit.label(Loc.t("game_improve") + ":  " + "   ·   ".join(PackedStringArray(parts)), 12, UIKit.MUTED)
		improve.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		improve.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(improve)

	# footer
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	box.add_child(footer)

	var coins_chip := PanelContainer.new()
	coins_chip.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE2, 10))
	var reward_text := Loc.t("game_replay_note") if replay else Loc.t("game_coins") % int(outcome["coins"])
	var coins_label2 := UIKit.label(reward_text, 15, UIKit.MUTED if replay else UIKit.ACCENT)
	coins_chip.add_child(UIKit.margins(coins_label2, 14, 8, 14, 8))
	footer.add_child(coins_chip)

	if bool(outcome.get("daily_bonus", false)):
		var bonus := PanelContainer.new()
		bonus.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.ACCENT.darkened(0.55), 10))
		bonus.add_child(UIKit.margins(UIKit.label("×2", 14, UIKit.ACCENT), 12, 8, 12, 8))
		footer.add_child(bonus)

	if bool(outcome.get("freeze_used", false)):
		footer.add_child(UIKit.label(Loc.t("game_freeze_used"), 11, UIKit.TEAL))

	footer.add_child(UIKit.spacer())

	var menu_button := Button.new()
	menu_button.text = Loc.t("game_levels") if replay else Loc.t("game_menu")
	menu_button.custom_minimum_size = Vector2(160, 50)
	UIKit.apply_button(menu_button, "ghost", 50, "grid" if replay else "house")
	menu_button.pressed.connect(_go_menu)
	footer.add_child(menu_button)

	var can_continue := GameData.session_mode == "campaign" and level_index + 1 < GameData.count()
	if replay:
		var retry_button := Button.new()
		retry_button.text = Loc.t("game_retry")
		retry_button.custom_minimum_size = Vector2(190, 50)
		UIKit.apply_button(retry_button, "accent", 50, "rotate-ccw")
		retry_button.pressed.connect(_on_retry_pressed)
		footer.add_child(retry_button)
	elif can_continue:
		var next_button := Button.new()
		next_button.text = Loc.t("game_next")
		next_button.custom_minimum_size = Vector2(190, 50)
		UIKit.apply_button(next_button, "accent", 50, "arrow-right")
		next_button.pressed.connect(_on_next_pressed)
		footer.add_child(next_button)
	elif GameData.session_mode == "campaign":
		var done := UIKit.label(Loc.t("game_campaign_complete"), 12, UIKit.SUCCESS)
		done.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		footer.add_child(done)
		UIKit.apply_button(menu_button, "accent", 50, "house")
	else:
		UIKit.apply_button(menu_button, "accent", 50, "house")

	add_child(result_layer)


func _result_portrait_column(caption: String, face_params: Dictionary, is_target: bool) -> VBoxContainer:
	var column := UIKit.vbox(4)
	column.custom_minimum_size.x = 250
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var stage_data := _make_stage(
		Color("#2a3144") if is_target else Color("#2c3246"),
		Color("#12151e") if is_target else Color("#151822"),
		260.0
	)
	var stage: Control = stage_data[0]
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var face: FaceRenderer = stage_data[1]
	var portrait: TextureRect = stage_data[2]
	if is_target:
		_show_target(portrait, face)
	else:
		face.set_params(face_params)
		face.offsets = player_face.offsets.duplicate()

	column.add_child(stage)

	var cap := UIKit.label(caption, 10, UIKit.MUTED)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(cap)

	if is_target:
		var name_label := UIKit.label(String(level.get("name", "")), 17, UIKit.TEXT)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(name_label)
		var cat := UIKit.label(Loc.t("cat_" + String(level.get("category", "actor"))), 11, UIKit.MUTED)
		cat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(cat)
	else:
		var best := Save.get_best(String(level.get("id", "")))
		var best_label := UIKit.label(Loc.t("game_best") % best, 11, UIKit.MUTED)
		best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(best_label)
	return column


func _result_score_column(score_data: Dictionary, outcome: Dictionary) -> VBoxContainer:
	var column := UIKit.vbox(2)
	column.custom_minimum_size.x = 210
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.alignment = BoxContainer.ALIGNMENT_CENTER

	var score := int(score_data["score"])
	var score_label := UIKit.label("0%", 54, UIKit.ACCENT)
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(score_label)

	var cap := UIKit.label(Loc.t("game_similarity"), 10, UIKit.MUTED)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(cap)

	var stars := FaceScoring.stars(score)
	var rating := UIKit.stars(3, 24)
	UIKit.fill_stars(rating, stars)
	column.add_child(rating)

	var grade := UIKit.label(Loc.t(FaceScoring.grade_key(score)), 13, UIKit.TEXT)
	grade.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	grade.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(grade)

	if bool(outcome["new_record"]):
		var record := UIKit.label(Loc.t("game_new_record"), 11, UIKit.SUCCESS)
		record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(record)

	var tween := create_tween().bind_node(score_label)
	tween.tween_method(
		func(v: float) -> void: score_label.text = "%d%%" % int(round(v)),
		0.0, float(score), 0.75
	)
	return column


func _on_next_pressed() -> void:
	if not finished or not is_instance_valid(result_layer):
		return
	if GameData.session_mode != "campaign":
		_go_menu()
		return
	var next_index := level_index + 1
	if not GameData.start_level(next_index):
		_go_menu()
		return
	_load_level(next_index)


func _on_retry_pressed() -> void:
	if not finished or not is_instance_valid(result_layer) or GameData.session_mode != "replay":
		return
	_load_level(level_index)


func _go_menu() -> void:
	GameData.return_to_level = level_index if GameData.session_mode == "replay" else -1
	GameData.session_active = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if not running:
			return
		if is_inside_tree() and not finished and not paused \
				and not is_instance_valid(result_layer) and not is_instance_valid(confirm_layer):
			_pause_game()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if is_instance_valid(result_layer):
		return
	if is_instance_valid(confirm_layer):
		_close_confirm(false)
		get_viewport().set_input_as_handled()
		return
	if paused:
		_resume_game()
		get_viewport().set_input_as_handled()
		return
	if not finished:
		_pause_game()
		get_viewport().set_input_as_handled()
