class_name FaceControls
extends VBoxContainer

signal changed

const UIKit = preload("res://scripts/ui_kit.gd")
const TABS := [
	["shape", "tab_shape", "scan-face"],
	["eyes", "tab_eyes", "eye"],
	["nose", "tab_nose", "smile"],
	["style", "tab_style", "shirt"],
]

var _renderer: FaceRenderer
var _params: Dictionary = {}
var _sliders := {}
var _value_labels := {}
var _options := {}
var _swatches := {}
var _panes: Array = []
var _tab_buttons: Array = []


func setup(renderer: FaceRenderer) -> void:
	_sliders.clear()
	_value_labels.clear()
	_options.clear()
	_swatches.clear()
	_panes.clear()
	_tab_buttons.clear()
	_renderer = renderer
	_params = FaceDefs.defaults()
	if renderer != null:
		for k in renderer.params.keys():
			_params[k] = renderer.params[k]

	for child in get_children():
		remove_child(child)
		child.queue_free()

	add_theme_constant_override("separation", 10)
	_build_header()
	_build_panes()
	apply_params(_params)


func _build_header() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 6)
	add_child(bar)

	var group := ButtonGroup.new()
	for i in range(TABS.size()):
		var btn := Button.new()
		btn.text = Loc.t(TABS[i][1])
		btn.toggle_mode = true
		btn.button_group = group
		btn.button_pressed = i == 0
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UIKit.apply_button(btn, "tab", 38, TABS[i][2])
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(_select_tab.bind(i))
		bar.add_child(btn)
		_tab_buttons.append(btn)


func _build_panes() -> void:
	var stack := Control.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.custom_minimum_size.y = 200
	add_child(stack)

	for i in range(TABS.size()):
		var scroll := ScrollContainer.new()
		UIKit.full_rect(scroll)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.visible = i == 0
		stack.add_child(scroll)

		var list := VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation", 3)
		var margin := UIKit.margins(list, 0, 2, 8, 2)
		margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(margin)

		_panes.append(scroll)
		_fill_pane(list, TABS[i][0])


func _fill_pane(list: VBoxContainer, tab: String) -> void:
	for def in FaceDefs.discrete():
		if String(def["tab"]) == tab:
			_add_option(list, def)
	for def in FaceDefs.continuous():
		if String(def["tab"]) == tab:
			_add_slider(list, def)


func _add_slider(list: VBoxContainer, def: Dictionary) -> void:
	var key: String = def["key"]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.custom_minimum_size.y = 36

	var name_label := UIKit.label(FaceDefs.label(def), 13, UIKit.MUTED)
	name_label.custom_minimum_size.x = 150
	name_label.size_flags_horizontal = Control.SIZE_FILL
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.tooltip_text = FaceDefs.label(def)
	row.add_child(name_label)

	var slider := HSlider.new()
	slider.min_value = def["min"]
	slider.max_value = def["max"]
	slider.step = 0.01
	slider.scrollable = false
	slider.value = float(_params[key])
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size.y = 30
	slider.value_changed.connect(_on_slider_changed.bind(def))
	row.add_child(slider)

	var value_label := UIKit.label("%d%%" % int(round(float(_params[key]) * 100.0)), 12, UIKit.MUTED)
	value_label.custom_minimum_size.x = 42
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value_label)

	list.add_child(row)
	_sliders[key] = slider
	_value_labels[key] = value_label


func _add_option(list: VBoxContainer, def: Dictionary) -> void:
	var key: String = def["key"]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.custom_minimum_size.y = 40

	var name_label := UIKit.label(FaceDefs.label(def), 13, UIKit.MUTED)
	name_label.custom_minimum_size.x = 150
	name_label.size_flags_horizontal = Control.SIZE_FILL
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.tooltip_text = FaceDefs.label(def)
	row.add_child(name_label)

	var option := OptionButton.new()
	option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	option.custom_minimum_size.y = 36
	option.fit_to_longest_item = false
	option.clip_text = true
	option.get_popup().max_size.y = 380
	var opts: Array = def.get("options", [])
	var first_number := int(def.get("first_number", 1))
	for i in range(opts.size()):
		var title := "%02d   %s" % [i + first_number, FaceDefs.option_label(opts[i])]
		if opts[i].get("color", "") != "":
			var color := FaceDefs.option_color(key, i)
			option.add_icon_item(UIKit._circle_texture(16, color, color.lightened(0.12)), title, i)
		else:
			option.add_item(title, i)
	option.select(int(_params[key]))
	option.item_selected.connect(_on_option_selected.bind(def))
	row.add_child(option)

	var has_colors := false
	for o in opts:
		if String(o.get("color", "")) != "":
			has_colors = true
			break
	if has_colors:
		var swatch := UIKit.colored_panel(FaceDefs.option_color(key, int(_params[key])), 7, 24.0)
		swatch.custom_minimum_size = Vector2(24, 24)
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(swatch)
		_swatches[key] = swatch

	list.add_child(row)
	_options[key] = option


func _on_slider_changed(value: float, def: Dictionary) -> void:
	var key: String = def["key"]
	_params[key] = value
	_value_labels[key].text = "%d%%" % int(round(value * 100.0))
	if _renderer != null:
		_renderer.set_param(key, value)
	changed.emit()


func _on_option_selected(index: int, def: Dictionary) -> void:
	var key: String = def["key"]
	_params[key] = index
	if _renderer != null:
		_renderer.set_param(key, index)
	_update_swatch(key, index)
	changed.emit()


func _update_swatch(key: String, index: int) -> void:
	if not _swatches.has(key):
		return
	var def := FaceDefs.def_of(key)
	var o := FaceDefs.option(def, index)
	var hex := String(o.get("color", ""))
	if hex == "":
		UIKit.set_panel_color(_swatches[key], UIKit.SURFACE3, 7)
	else:
		UIKit.set_panel_color(_swatches[key], Color(hex), 7)


func _select_tab(index: int) -> void:
	close_popups()
	for i in range(_panes.size()):
		_panes[i].visible = i == index
	for i in range(_tab_buttons.size()):
		_tab_buttons[i].button_pressed = i == index
	if index >= 0 and index < _panes.size():
		_panes[index].scroll_vertical = 0


func apply_params(d: Dictionary) -> void:
	_params = FaceDefs.defaults()
	for key in d.keys():
		_params[key] = d[key]

	for key in _sliders.keys():
		var slider: HSlider = _sliders[key]
		slider.set_value_no_signal(float(_params[key]))
		_value_labels[key].text = "%d%%" % int(round(float(_params[key]) * 100.0))

	for key in _options.keys():
		var option: OptionButton = _options[key]
		option.select(int(_params[key]))
		_update_swatch(key, int(_params[key]))

	if _renderer != null:
		_renderer.set_params(_params)


func get_params() -> Dictionary:
	return _params.duplicate(true)


func close_popups() -> void:
	for option in _options.values():
		option.get_popup().hide()
