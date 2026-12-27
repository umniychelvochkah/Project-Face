extends Control

# Координаты хранятся в масштабе фоторобота, а не окна.
var face: FaceRenderer
var active := ""
var _grab := Vector2.ZERO
var _start := Vector2.ZERO
var _bounds := Rect2()


func setup(renderer: FaceRenderer) -> void:
	face = renderer
	face.pickable = true
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	get_window().focus_exited.connect(stop_drag)
	resized.connect(stop_drag)


func stop_drag() -> void:
	active = ""
	mouse_default_cursor_shape = Control.CURSOR_ARROW


func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouse or not can_process():
		return
	var point: Vector2 = face.transform.affine_inverse() * event.position
	if event is InputEventMouseButton:
		if event.button_index != MOUSE_BUTTON_LEFT:
			return
		if not event.pressed:
			stop_drag()
			return
		var part := face.part_at(point, event.alt_pressed)
		if part.is_empty():
			return
		accept_event()
		if event.double_click:
			stop_drag()
			face.move_part(part, Vector2.ZERO)
			return
		active = part
		_grab = point
		_start = face.offset_for(active)
		_bounds = face.transform.affine_inverse() * Rect2(Vector2.ZERO, size)
		mouse_default_cursor_shape = Control.CURSOR_DRAG
	elif event is InputEventMouseMotion:
		if not active.is_empty() and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			stop_drag()
		if active.is_empty():
			mouse_default_cursor_shape = Control.CURSOR_ARROW if face.part_at(point, event.alt_pressed).is_empty() else Control.CURSOR_MOVE
			return
		# Оставляем точку захвата внутри портрета даже при выходе курсора за рамку.
		var clamped := point.clamp(_bounds.position + Vector2.ONE * 2, _bounds.end - Vector2.ONE * 2)
		face.move_part(active, _start + clamped - _grab)
		accept_event()
