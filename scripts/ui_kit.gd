class_name UIKit
extends RefCounted

const BG := Color("#0b0d13")
const BG2 := Color("#11141d")
const SURFACE := Color("#171b26")
const SURFACE2 := Color("#202534")
const SURFACE3 := Color("#2c3345")
const TEXT := Color("#f3f4f8")
const MUTED := Color("#aab3c9")
const ACCENT := Color("#ffb65b")
const ACCENT_DARK := Color("#1a1306")
const TEAL := Color("#64d8c4")
const DANGER := Color("#ff6b78")
const SUCCESS := Color("#6fe3a1")


const ONEST := preload("res://assets/fonts/Onest.ttf")


static func icon(key: String) -> Texture2D:
	return load("res://assets/icons/%s.svg" % key)


static func font(weight: int) -> FontVariation:
	var variation := FontVariation.new()
	variation.base_font = ONEST
	variation.variation_opentype = {"wght": weight}
	return variation


static func panel_style(bg: Color, radius := 16, border := Color(0, 0, 0, 0), border_width := 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	if border_width > 0:
		sb.border_color = border
		sb.border_width_left = border_width
		sb.border_width_top = border_width
		sb.border_width_right = border_width
		sb.border_width_bottom = border_width
	return sb


static func flat_style(bg: Color, radius := 10) -> StyleBoxFlat:
	return panel_style(bg, radius)


static func label(text: String, size := 15, color := TEXT) -> Label:
	var l := Label.new()
	l.text = text
	if size >= 18:
		l.add_theme_font_override("font", font(780 if size > 48 else 660))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func vbox(separation := 12) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", separation)
	return box


static func hbox(separation := 12) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", separation)
	return box


static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func margins(node: Control, left := 0, top := 0, right := 0, bottom := 0) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", left)
	m.add_theme_constant_override("margin_top", top)
	m.add_theme_constant_override("margin_right", right)
	m.add_theme_constant_override("margin_bottom", bottom)
	m.add_child(node)
	return m


static func full_rect(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


static func radial_texture(inner: Color, outer: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([inner, outer])
	g.offsets = PackedFloat32Array([0.0, 1.0])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 256
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


static func apply_button(button: Button, kind := "ghost", height := 48.0, glyph := "") -> void:
	button.custom_minimum_size.y = height
	button.add_theme_font_size_override("font_size", 15)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_override("font", font(650))
	if not glyph.is_empty():
		button.icon = icon(glyph)
		button.add_theme_constant_override("h_separation", 7)
		if button.text.is_empty():
			button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var normal: StyleBoxFlat
	var hover: StyleBoxFlat
	var pressed: StyleBoxFlat
	var disabled: StyleBoxFlat
	var font_color := TEXT
	var font_hover := TEXT
	var font_pressed := TEXT
	var font_disabled := MUTED

	match kind:
		"accent":
			normal = panel_style(ACCENT, 12)
			hover = panel_style(ACCENT.lightened(0.10), 12)
			pressed = panel_style(ACCENT.darkened(0.10), 12)
			disabled = panel_style(SURFACE2, 12)
			font_color = ACCENT_DARK
			font_hover = ACCENT_DARK
			font_pressed = ACCENT_DARK
		"danger":
			normal = panel_style(Color(0.20, 0.08, 0.10, 0.5), 12, DANGER.darkened(0.25), 1)
			hover = panel_style(Color(0.28, 0.10, 0.12, 0.7), 12, DANGER, 1)
			pressed = panel_style(Color(0.16, 0.06, 0.08, 0.7), 12, DANGER.darkened(0.2), 1)
			disabled = panel_style(SURFACE2, 12)
			font_color = DANGER
			font_hover = DANGER.lightened(0.15)
			font_pressed = DANGER.darkened(0.1)
		"plain":
			normal = panel_style(Color(0, 0, 0, 0), 10)
			hover = panel_style(SURFACE2, 10)
			pressed = panel_style(SURFACE3, 10)
			disabled = panel_style(Color(0, 0, 0, 0), 10)
			font_color = MUTED
			font_hover = TEXT
			font_pressed = TEXT
		"tab":
			normal = panel_style(SURFACE2, 10)
			hover = panel_style(SURFACE3, 10)
			pressed = panel_style(ACCENT, 10)
			disabled = panel_style(SURFACE, 10)
			font_color = MUTED
			font_hover = TEXT
			font_pressed = ACCENT_DARK
		_:
			normal = panel_style(SURFACE2, 12, SURFACE3, 1)
			hover = panel_style(SURFACE3, 12, SURFACE3.lightened(0.08), 1)
			pressed = panel_style(SURFACE.darkened(0.15), 12, SURFACE3, 1)
			disabled = panel_style(SURFACE, 12)
			font_color = TEXT
			font_hover = TEXT
			font_pressed = TEXT

	var padding := 7 if kind == "tab" or button.text.is_empty() else 15
	for style in [normal, hover, pressed, disabled]:
		style.content_margin_left = padding
		style.content_margin_right = padding
		style.content_margin_top = 5
		style.content_margin_bottom = 5
	button.add_theme_color_override("icon_normal_color", font_color)
	button.add_theme_color_override("icon_focus_color", font_color)
	button.add_theme_color_override("icon_hover_color", font_hover)
	button.add_theme_color_override("icon_pressed_color", font_pressed)
	button.add_theme_color_override("icon_hover_pressed_color", font_pressed)
	button.add_theme_color_override("font_hover_pressed_color", font_pressed)
	button.add_theme_stylebox_override("hover_pressed", pressed)
	var focus := panel_style(Color(0, 0, 0, 0), 12, ACCENT, 2)

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_color", font_color)
	button.add_theme_color_override("font_hover_color", font_hover)
	button.add_theme_color_override("font_pressed_color", font_pressed)
	button.add_theme_color_override("font_focus_color", font_color)
	button.add_theme_color_override("font_disabled_color", font_disabled)


static func make_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font = ONEST
	for control in ["Label", "Button", "OptionButton", "TooltipLabel"]:
		theme.set_font("font", control, ONEST)
	theme.default_font_size = 15
	theme.set_font("font", "PopupMenu", ONEST)
	theme.set_font_size("font_size", "PopupMenu", 14)
	theme.set_constant("v_separation", "PopupMenu", 8)
	theme.set_stylebox("panel", "PopupMenu", panel_style(SURFACE2, 10, SURFACE3, 2))
	theme.set_stylebox("hover", "PopupMenu", panel_style(SURFACE3, 6))
	theme.set_icon("arrow", "OptionButton", icon("chevron-down"))
	theme.set_color("font_color", "Label", TEXT)
	theme.set_font_size("font_size", "Label", 15)
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", TEXT)
	theme.set_color("font_pressed_color", "Button", TEXT)
	theme.set_color("font_disabled_color", "Button", MUTED)
	theme.set_font_size("font_size", "Button", 15)
	theme.set_stylebox("panel", "PanelContainer", panel_style(SURFACE, 16, SURFACE3, 1))
	theme.set_stylebox("panel", "Panel", panel_style(SURFACE, 16, SURFACE3, 1))

	#OptionButton
	var ob := panel_style(SURFACE2, 10, SURFACE3, 1)
	ob.content_margin_left = 12
	ob.content_margin_right = 12
	ob.content_margin_top = 7
	ob.content_margin_bottom = 7
	var ob_hover := panel_style(SURFACE3, 10, SURFACE3.lightened(0.08), 1)
	ob_hover.content_margin_left = 12
	ob_hover.content_margin_right = 12
	ob_hover.content_margin_top = 7
	ob_hover.content_margin_bottom = 7
	theme.set_stylebox("normal", "OptionButton", ob)
	theme.set_stylebox("hover", "OptionButton", ob_hover)
	theme.set_stylebox("pressed", "OptionButton", ob)
	theme.set_stylebox("focus", "OptionButton", panel_style(Color(0, 0, 0, 0), 10, ACCENT, 2))
	theme.set_color("font_color", "OptionButton", TEXT)
	theme.set_color("font_hover_color", "OptionButton", TEXT)
	theme.set_font_size("font_size", "OptionButton", 14)

	# HSlider
	var track := panel_style(SURFACE3, 3)
	track.content_margin_top = 2
	track.content_margin_bottom = 2
	var fill_style := panel_style(ACCENT.darkened(0.15), 3)
	fill_style.content_margin_top = 2
	fill_style.content_margin_bottom = 2
	var fill_hl := panel_style(ACCENT, 3)
	fill_hl.content_margin_top = 2
	fill_hl.content_margin_bottom = 2
	theme.set_stylebox("slider", "HSlider", track)
	theme.set_stylebox("grabber_area", "HSlider", fill_style)
	theme.set_stylebox("grabber_area_highlight", "HSlider", fill_hl)
	theme.set_icon("grabber", "HSlider", _circle_texture(18, ACCENT, ACCENT.darkened(0.2)))
	theme.set_icon("grabber_highlight", "HSlider", _circle_texture(20, ACCENT.lightened(0.12), ACCENT))
	theme.set_icon("grabber_disabled", "HSlider", _circle_texture(16, MUTED, MUTED.darkened(0.2)))

	# ProgressBar
	var pb_bg := panel_style(SURFACE2, 6)
	var pb_fill := panel_style(ACCENT, 6)
	theme.set_stylebox("background", "ProgressBar", pb_bg)
	theme.set_stylebox("fill", "ProgressBar", pb_fill)

	theme.set_stylebox("scroll", "VScrollBar", panel_style(Color(0, 0, 0, 0), 4))
	theme.set_stylebox("grabber", "VScrollBar", panel_style(SURFACE3, 4))
	theme.set_stylebox("grabber_highlight", "VScrollBar", panel_style(MUTED.darkened(0.2), 4))
	theme.set_stylebox("grabber_pressed", "VScrollBar", panel_style(ACCENT.darkened(0.2), 4))
	return theme


static func _circle_texture(size: int, color: Color, border: Color) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := float(size) * 0.5
	for x in range(size):
		for y in range(size):
			var d := Vector2(float(x) - c + 0.5, float(y) - c + 0.5).length()
			if d <= c - 1.5:
				img.set_pixel(x, y, color)
			elif d <= c - 0.2:
				img.set_pixel(x, y, border)
	return ImageTexture.create_from_image(img)


static func colored_panel(color: Color, radius := 8, min_size := 24.0) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(min_size, min_size)
	p.add_theme_stylebox_override("panel", panel_style(color, radius, color.darkened(0.25), 1))
	return p


static func set_panel_color(panel: PanelContainer, color: Color, radius := 8) -> void:
	panel.add_theme_stylebox_override("panel", panel_style(color, radius, color.darkened(0.25), 1))


static func stars(count: int, diameter: int) -> HBoxContainer:
	var row := hbox(3)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in count:
		var star := TextureRect.new()
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.custom_minimum_size = Vector2(diameter, diameter)
		star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(star)
	return row


static func fill_stars(row: HBoxContainer, count: int) -> void:
	for star in row.get_children():
		star.texture = icon("rating-full" if star.get_index() < count else "rating-empty")
		star.modulate = ACCENT
