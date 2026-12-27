extends Control

const UIKit = preload("res://scripts/ui_kit.gd")

var settings_layer: Control
var reset_layer: Control
var levels_layer: Control
var levels_button: Button
var menu_layout: MarginContainer


func _ready() -> void:
	theme = UIKit.make_theme()
	Save.check_daily_reset()
	Save.refresh_streak()

	_build_background()
	_build_layout()
	if GameData.return_to_level >= 0:
		var index := GameData.return_to_level
		GameData.return_to_level = -1
		_open_levels(index)


func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = UIKit.radial_texture(Color("#181d2b"), Color("#0a0c12"))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(bg)
	add_child(bg)


func _build_layout() -> void:
	menu_layout = MarginContainer.new()
	UIKit.full_rect(menu_layout)
	menu_layout.add_theme_constant_override("margin_left", 52)
	menu_layout.add_theme_constant_override("margin_right", 52)
	menu_layout.add_theme_constant_override("margin_top", 42)
	menu_layout.add_theme_constant_override("margin_bottom", 38)
	add_child(menu_layout)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 48)
	menu_layout.add_child(row)

	var left := UIKit.vbox(0)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	_build_brand(left)

	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 430
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 14)
	row.add_child(right)
	_build_campaign_card(right)
	_build_daily_card(right)


func _build_brand(parent: VBoxContainer) -> void:
	var identity := UIKit.hbox(24)
	parent.add_child(identity)
	var mark := TextureRect.new()
	mark.texture = preload("res://icon.svg")
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.custom_minimum_size = Vector2(148, 148)
	identity.add_child(mark)
	var logo := VBoxContainer.new()
	logo.add_theme_constant_override("separation", -8)
	identity.add_child(logo)

	var project := UIKit.label("PROJECT", 62, UIKit.TEXT)
	logo.add_child(project)
	var face := UIKit.label("FACE", 88, UIKit.ACCENT)
	logo.add_child(face)

	var rule := ColorRect.new()
	rule.color = UIKit.ACCENT
	rule.custom_minimum_size = Vector2(66, 4)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	parent.add_child(rule)

	var gap := Control.new()
	gap.custom_minimum_size.y = 14
	parent.add_child(gap)

	var tagline := UIKit.label(Loc.t("menu_tagline"), 17, UIKit.TEXT)
	tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(tagline)
	var sub := UIKit.label(Loc.t("menu_tagline_sub"), 12, UIKit.MUTED)
	parent.add_child(sub)

	var steps_gap := Control.new()
	steps_gap.custom_minimum_size.y = 28
	parent.add_child(steps_gap)

	var steps := VBoxContainer.new()
	steps.add_theme_constant_override("separation", 10)
	parent.add_child(steps)
	_add_step(steps, "01", Loc.t("menu_step_1"))
	_add_step(steps, "02", Loc.t("menu_step_2"))
	_add_step(steps, "03", Loc.t("menu_step_3"))

	parent.add_child(UIKit.spacer())

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 10)
	parent.add_child(stats)

	var coins := _stat_pill(Loc.t("menu_coins"), str(int(Save.data["coins"])), UIKit.ACCENT)
	stats.add_child(coins)
	var streak := _stat_pill(
		Loc.t("menu_streak"),
		Loc.t("menu_streak_days") % int(Save.data["streak"]),
		UIKit.TEXT
	)
	stats.add_child(streak)
	var freezes := _stat_pill(
		Loc.t("menu_freezes"),
		"%d / 2" % int(Save.data["freezes"]),
		UIKit.TEAL
	)
	stats.add_child(freezes)

	var gap2 := Control.new()
	gap2.custom_minimum_size.y = 16
	parent.add_child(gap2)

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 8)
	parent.add_child(bottom)

	var lang_button := Button.new()
	lang_button.text = "РУССКИЙ" if Loc.lang == "ru" else "ENGLISH"
	lang_button.tooltip_text = Loc.t("menu_language")
	lang_button.custom_minimum_size = Vector2(130, 42)
	UIKit.apply_button(lang_button, "plain", 42, "languages")
	lang_button.pressed.connect(_toggle_language)
	bottom.add_child(lang_button)

	var settings_button := Button.new()
	settings_button.text = Loc.t("menu_settings")
	settings_button.custom_minimum_size = Vector2(150, 42)
	UIKit.apply_button(settings_button, "ghost", 42, "settings")
	settings_button.pressed.connect(_open_settings)
	bottom.add_child(settings_button)

	var exit_button := Button.new()
	exit_button.text = Loc.t("menu_exit")
	exit_button.custom_minimum_size = Vector2(100, 42)
	UIKit.apply_button(exit_button, "plain", 42, "log-out")
	exit_button.pressed.connect(func() -> void: get_tree().quit())
	bottom.add_child(exit_button)


func _add_step(parent: VBoxContainer, number: String, text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)
	var num := UIKit.label(number, 14, UIKit.ACCENT)
	num.custom_minimum_size.x = 28
	row.add_child(num)
	var body := UIKit.label(text, 15, UIKit.MUTED)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(body)


func _stat_pill(caption: String, value: String, accent: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE, 12, Color("#252b3b"), 1))

	var box := UIKit.vbox(2)
	panel.add_child(UIKit.margins(box, 14, 9, 14, 9))

	var cap := UIKit.label(caption, 11, UIKit.MUTED)
	box.add_child(cap)
	var val := UIKit.label(value, 18, accent)
	box.add_child(val)
	return panel


func _build_campaign_card(parent: VBoxContainer) -> void:
	var total := GameData.count()
	var current := clampi(int(Save.data["current_level"]), 0, total)
	var complete := current >= total

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE, 18, Color("#2a3144"), 1))
	parent.add_child(card)

	var box := UIKit.vbox(10)
	card.add_child(UIKit.margins(box, 22, 18, 22, 18))

	var head := HBoxContainer.new()
	head.add_child(UIKit.label(Loc.t("menu_campaign"), 13, UIKit.MUTED))
	head.add_child(UIKit.spacer())
	var badge := UIKit.label("%d%%" % int(round(100.0 * float(current) / maxf(1.0, float(total)))), 11, UIKit.ACCENT)
	head.add_child(badge)
	box.add_child(head)

	if complete:
		var done_title := UIKit.label(Loc.t("menu_campaign_done"), 24, UIKit.TEXT)
		box.add_child(done_title)
		var done_sub := UIKit.label(Loc.t("menu_campaign_done_sub") % total, 11, UIKit.MUTED)
		box.add_child(done_sub)
	else:
		var title := UIKit.label(Loc.t("menu_level_of") % [current + 1, total], 24, UIKit.TEXT)
		box.add_child(title)

	var progress := ProgressBar.new()
	progress.max_value = maxi(total, 1)
	progress.value = current
	progress.show_percentage = false
	progress.custom_minimum_size.y = 8
	box.add_child(progress)

	var progress_label := UIKit.label(Loc.t("menu_progress") % [current, total], 10, UIKit.MUTED)
	box.add_child(progress_label)

	var actions := UIKit.hbox(10)
	box.add_child(actions)
	if not complete:
		var action := Button.new()
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		action.text = Loc.t("menu_start") if current == 0 else Loc.t("menu_continue")
		UIKit.apply_button(action, "accent", 50, "play")
		action.add_theme_font_size_override("font_size", 16)
		action.pressed.connect(_start_campaign)
		actions.add_child(action)

	levels_button = Button.new()
	levels_button.text = Loc.t("menu_levels")
	levels_button.custom_minimum_size.x = 146
	if complete:
		levels_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIKit.apply_button(levels_button, "accent" if complete else "ghost", 50, "grid")
	levels_button.pressed.connect(_open_levels)
	actions.add_child(levels_button)


func _open_levels(index: int = -1) -> void:
	if is_instance_valid(levels_layer) or is_instance_valid(settings_layer):
		return
	var total := GameData.count()
	var current := clampi(int(Save.data["current_level"]), 0, total)
	menu_layout.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	levels_layer = _make_overlay()
	var center := CenterContainer.new()
	UIKit.full_rect(center)
	levels_layer.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(964, 610)
	card.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE, 20, UIKit.SURFACE3, 1))
	center.add_child(card)
	var box := UIKit.vbox(12)
	card.add_child(UIKit.margins(box, 26, 20, 26, 22))

	var header := UIKit.hbox(18)
	box.add_child(header)
	header.add_child(UIKit.label(Loc.t("menu_levels"), 24))
	header.add_child(UIKit.spacer())
	header.add_child(UIKit.label(Loc.t("menu_progress") % [current, total], 13, UIKit.TEAL))
	var close := Button.new()
	close.tooltip_text = Loc.t("menu_close")
	close.custom_minimum_size.x = 40
	UIKit.apply_button(close, "ghost", 40, "x")
	close.pressed.connect(_close_levels)
	header.add_child(close)
	box.add_child(UIKit.label(Loc.t("menu_levels_hint"), 14, UIKit.MUTED))

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	box.add_child(scroll)
	var grid := GridContainer.new()
	grid.name = "LevelGrid"
	grid.columns = 10
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 9)
	grid.add_theme_constant_override("v_separation", 9)
	scroll.add_child(grid)
	for i in total:
		grid.add_child(_level_button(i, current))
	add_child(levels_layer)

	# Прокручиваем после расчёта размеров сетки и полосы прокрутки.
	await get_tree().process_frame
	if not is_instance_valid(scroll) or not is_instance_valid(levels_layer):
		return
	var target := clampi(current if index < 0 else index, 0, total - 1)
	var selected := grid.get_child(target) as Button
	selected.grab_focus()
	scroll.scroll_vertical = roundi(selected.position.y - (scroll.size.y - selected.size.y) * 0.5)


func _level_button(index: int, current: int) -> Button:
	var button := Button.new()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.disabled = index > current
	UIKit.apply_button(button, "accent" if index == current else "ghost", 70)
	var content := UIKit.vbox(4)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(content)
	UIKit.full_rect(content)
	var color := UIKit.ACCENT_DARK if index == current else UIKit.TEXT
	if button.disabled:
		color = UIKit.MUTED.darkened(0.18)
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_stylebox_override("disabled", UIKit.panel_style(UIKit.BG2, 12))
	else:
		button.pressed.connect(_select_level.bind(index))
	var number := UIKit.label(str(index + 1), 20, color)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(number)
	if index < current:
		var best := Save.get_best(GameData.get_level(index).id)
		var rating := UIKit.stars(3, 16)
		rating.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UIKit.fill_stars(rating, FaceScoring.stars(best))
		content.add_child(rating)
		button.tooltip_text = Loc.t("menu_best_score") % best
	else:
		var mark := TextureRect.new()
		mark.texture = UIKit.icon("lock" if button.disabled else "play")
		mark.modulate = color
		mark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(mark)
		button.tooltip_text = Loc.t("menu_locked" if button.disabled else "menu_level_of")
		if not button.disabled:
			button.tooltip_text = button.tooltip_text % [index + 1, GameData.count()]
	return button


func _select_level(index: int) -> void:
	if GameData.start_level(index):
		get_tree().change_scene_to_file("res://scenes/game.tscn")


func _close_levels() -> void:
	if is_instance_valid(levels_layer):
		levels_layer.queue_free()
		levels_layer = null
		menu_layout.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
		levels_button.grab_focus()


func _build_daily_card(parent: VBoxContainer) -> void:
	var done := bool(Save.data["daily_done"])
	var score := int(Save.data["daily_score"])

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE, 18, Color("#2a3144"), 1))
	parent.add_child(card)

	var box := UIKit.vbox(8)
	card.add_child(UIKit.margins(box, 22, 18, 22, 18))

	var head := HBoxContainer.new()
	head.add_child(UIKit.label(Loc.t("menu_daily"), 13, UIKit.MUTED))
	head.add_child(UIKit.spacer())
	var bonus := UIKit.label(Loc.t("menu_daily_bonus"), 10, UIKit.ACCENT)
	head.add_child(bonus)
	box.add_child(head)

	var status := UIKit.label(
		Loc.t("menu_daily_done") % score if done else Loc.t("menu_daily_available"),
		18,
		UIKit.SUCCESS if done else UIKit.TEXT
	)
	box.add_child(status)

	var sub := UIKit.label(Loc.t("menu_daily_sub"), 13, UIKit.MUTED)
	box.add_child(sub)

	var button := Button.new()
	button.custom_minimum_size.y = 46
	if done:
		button.text = Loc.t("menu_daily_done_btn")
		button.disabled = true
		UIKit.apply_button(button, "ghost", 46, "calendar-days")
	else:
		button.text = Loc.t("menu_daily_btn")
		UIKit.apply_button(button, "accent", 46, "calendar-days")
		button.pressed.connect(_start_daily)
	box.add_child(button)


func _start_campaign() -> void:
	GameData.start_campaign()
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _start_daily() -> void:
	GameData.start_daily()
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _toggle_language() -> void:
	var next_lang := "en" if Loc.lang == "ru" else "ru"
	Loc.set_language(next_lang)
	get_tree().reload_current_scene()


func _open_settings() -> void:
	if is_instance_valid(settings_layer):
		return
	settings_layer = _make_overlay()
	var center := CenterContainer.new()
	UIKit.full_rect(center)
	settings_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(520, 420)
	card.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE, 20, Color("#30384c"), 1))
	center.add_child(card)

	var box := UIKit.vbox(14)
	card.add_child(UIKit.margins(box, 26, 22, 26, 22))

	var title := UIKit.label(Loc.t("menu_settings"), 24, UIKit.TEXT)
	box.add_child(title)

	var lang_cap := UIKit.label(Loc.t("menu_language"), 10, UIKit.MUTED)
	box.add_child(lang_cap)

	var lang_row := HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 8)
	box.add_child(lang_row)
	lang_row.add_child(_lang_button("РУССКИЙ", "ru"))
	lang_row.add_child(_lang_button("ENGLISH", "en"))

	var rule := ColorRect.new()
	rule.color = Color("#2a3040")
	rule.custom_minimum_size.y = 1
	box.add_child(rule)

	var reset_hint := UIKit.label(Loc.t("menu_reset_question"), 11, UIKit.MUTED)
	reset_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(reset_hint)

	var reset_button := Button.new()
	reset_button.text = Loc.t("menu_reset")
	reset_button.custom_minimum_size.y = 46
	UIKit.apply_button(reset_button, "danger", 46, "trash-2")
	reset_button.pressed.connect(_open_reset_confirm)
	box.add_child(reset_button)

	var save_hint := UIKit.label(Loc.t("menu_save_hint"), 10, UIKit.MUTED)
	save_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(save_hint)

	box.add_child(UIKit.spacer())

	var close := Button.new()
	close.text = Loc.t("menu_close")
	close.custom_minimum_size.y = 46
	UIKit.apply_button(close, "ghost", 46, "x")
	close.pressed.connect(_close_settings)
	box.add_child(close)

	add_child(settings_layer)


func _lang_button(text: String, code: String) -> Button:
	var button := Button.new()
	button.text = text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 42
	UIKit.apply_button(button, "accent" if Loc.lang == code else "ghost", 42)
	if Loc.lang != code:
		button.pressed.connect(_set_language.bind(code))
	return button


func _set_language(code: String) -> void:
	Loc.set_language(code)
	get_tree().reload_current_scene()


func _open_reset_confirm() -> void:
	if is_instance_valid(reset_layer):
		return
	reset_layer = _make_overlay()
	var center := CenterContainer.new()
	UIKit.full_rect(center)
	reset_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(460, 230)
	card.add_theme_stylebox_override("panel", UIKit.panel_style(UIKit.SURFACE, 18, Color("#3a2d34"), 1))
	center.add_child(card)

	var box := UIKit.vbox(16)
	card.add_child(UIKit.margins(box, 24, 22, 24, 22))

	var question := UIKit.label(Loc.t("menu_reset_question"), 16, UIKit.TEXT)
	question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(question)
	box.add_child(UIKit.spacer())

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)

	var no := Button.new()
	no.text = Loc.t("menu_no")
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIKit.apply_button(no, "ghost", 46, "x")
	no.pressed.connect(_close_reset)
	buttons.add_child(no)

	var yes := Button.new()
	yes.text = Loc.t("menu_yes")
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIKit.apply_button(yes, "danger", 46, "check")
	yes.pressed.connect(_do_reset)
	buttons.add_child(yes)

	add_child(reset_layer)


func _do_reset() -> void:
	Save.reset_progress()
	get_tree().reload_current_scene()


func _close_reset() -> void:
	if is_instance_valid(reset_layer):
		reset_layer.queue_free()
	reset_layer = null


func _close_settings() -> void:
	if is_instance_valid(settings_layer):
		settings_layer.queue_free()
	settings_layer = null


func _make_overlay() -> Control:
	var layer := Control.new()
	UIKit.full_rect(layer)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP

	var scrim := ColorRect.new()
	scrim.color = Color(0.02, 0.03, 0.05, 0.80)
	UIKit.full_rect(scrim)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(scrim)

	layer.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(layer, "modulate:a", 1.0, 0.14)
	return layer


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if is_instance_valid(levels_layer):
		_close_levels()
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(reset_layer):
		_close_reset()
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(settings_layer):
		_close_settings()
		get_viewport().set_input_as_handled()
