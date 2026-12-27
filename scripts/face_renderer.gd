class_name FaceRenderer
extends Node2D

# Все слои размечены относительно линии глаз, в одной системе координат.
const Picker = preload("res://scripts/face_picker.gd")
const SCALE := 0.19
const SKINS := ["#fff6ec", "#ffdfc8", "#f3bd9e", "#da9e79", "#bd825e", "#986343", "#73472f", "#512f21"]
# Ширина, высота, ширина лба. Контур лица: скулы, челюсть, подбородок.
const HEAD := [
	Vector3(1,1,0), Vector3(1.08,0.93,0.02), Vector3(0.94,1.1,0), Vector3(1.12,1,0),
	Vector3(0.9,1,0), Vector3(1.07,0.97,0.08), Vector3(1,1.12,0.02), Vector3(1.03,1.08,0.08),
	Vector3(1,1.05,0.11), Vector3(1,0.9,-0.02), Vector3(0.96,1.05,0.09), Vector3(1.04,1,-0.12),
	Vector3(1.1,1.06,0.06), Vector3(0.94,0.92,0), Vector3(1,1,0.13), Vector3(1,1,-0.13),
]
const CONTOUR := [
	Vector3.ZERO, Vector3(0.02,-0.07,0.01), Vector3(0.08,0.08,-0.035), Vector3(0,0.19,-0.01),
	Vector3(0.06,-0.18,0.01), Vector3(0.13,-0.13,0.02), Vector3(-0.07,0.16,0), Vector3(-0.04,0.12,-0.02),
	Vector3(-0.06,-0.05,0.06), Vector3(0.02,0.14,0.025), Vector3(0,-0.21,0.04), Vector3(0.14,0,0),
	Vector3(-0.11,0,0), Vector3(0,0.22,0.03), Vector3(0,0,-0.06), Vector3(0.1,0.12,0.01),
]
# Верх выреза от края текстуры и сужение шеи у воротника для каждой модели.
const COLLARS := [
	Vector2(52.5, 0.88), Vector2(26, 0.90), Vector2(12, 0.94), Vector2(26, 0.90),
	Vector2(33, 0.94), Vector2(24, 1.00), Vector2(26, 0.90), Vector2(20, 0.94),
	Vector2(26, 0.90), Vector2(21, 0.92), Vector2(35.5, 0.89), Vector2(26, 0.90),
	Vector2(26, 0.90), Vector2(29, 0.96), Vector2(8.5, 0.98), Vector2(26, 0.90),
]
static var _textures := {}

var params: Dictionary = {}
var offsets: Dictionary = {}
var pickable := false
var _picker := Picker.new()
# Команды CanvasItem используют RID до следующей перерисовки.
var _meshes: Array[ArrayMesh] = []


func offset_for(part: String) -> Vector2:
	return offsets.get(part, Vector2.ZERO)


func move_part(part: String, amount: Vector2) -> void:
	if amount.is_zero_approx():
		offsets.erase(part)
	else:
		offsets[part] = amount
	queue_redraw()


func reset_positions() -> void:
	offsets.clear()
	queue_redraw()


func part_at(point: Vector2, underneath := false) -> String:
	return _picker.pick(point, underneath)


func scoring_params() -> Dictionary:
	# Смещения переводим обратно в единицы регуляторов только для оценки.
	var result := params.duplicate()
	var head: Vector3 = HEAD[_i("head_shape")]
	var width := _f("head_width") * head.x
	var eye_y := (offset_for("eye_l").y + offset_for("eye_r").y) * 0.5
	var brow_y := (offset_for("brow_l").y + offset_for("brow_r").y) * 0.5
	result.eye_height += eye_y / 43.0
	result.eye_spacing += (offset_for("eye_r").x - offset_for("eye_l").x) / (76.0 * width * 0.78)
	result.brow_height += (brow_y - eye_y) / 33.0
	result.brow_spacing += (offset_for("brow_r").x - offset_for("brow_l").x) / (78.0 * width * 0.78)
	result.ear_height += (offset_for("ear_l").y + offset_for("ear_r").y) / 104.0
	result.mouth_height += offset_for("mouth").y / 58.0
	if _i("hair_style") > 0:
		result.forehead_height -= offset_for("hair").y / 42.0
	return result


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if params.is_empty():
		params = FaceDefs.defaults()


func set_params(d: Dictionary) -> void:
	offsets.clear()
	params = FaceDefs.defaults()
	for k in d.keys():
		params[k] = d[k]
	queue_redraw()


func set_param(key: String, value) -> void:
	params[key] = value
	queue_redraw()


func _f(key: String) -> float:
	return float(params.get(key, 0.0))


func _i(key: String) -> int:
	return int(params.get(key, 0))


func _skin() -> Color:
	var index := _i("skin")
	return Color(SKINS[index]) if index < SKINS.size() else FaceDefs.option_color("skin", index)


func _hair() -> Color:
	return FaceDefs.option_color("hair_color", _i("hair_color")) * 1.04


func _eye_y() -> float:
	return -10.0 + (_f("eye_height") - 0.5) * 43.0


func _texture(key: String) -> Texture2D:
	if not _textures.has(key):
		_textures[key] = load("res://assets/faces/" + key + ".png")
	return _textures[key]


func _layer(part: String, key: String, center: Vector2, size: Vector2, tint: Color, angle := 0.0) -> void:
	if pickable and not part.is_empty():
		_picker.add_flat(part, _texture(key), center, size, angle)
	draw_set_transform(center, angle, size.sign())
	draw_texture_rect(_texture(key), Rect2(-size.abs() * 0.5, size.abs()), false, tint)
	draw_set_transform(Vector2.ZERO)


# Сетка деформирует текстуру целиком, без разрывов между полосами.
func _warp(part: String, key: String, pos: Vector2, size: Vector2, tint: Color, bend: Callable) -> ArrayMesh:
	const N := Picker.GRID
	var verts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for row in range(N + 1):
		for col in range(N + 1):
			var uv := Vector2(col, row) / float(N)
			uvs.append(uv)
			verts.append(pos + size * Vector2(bend.call(uv)))
			if row and col:
				var i := row * (N + 1) + col
				indices.append_array(PackedInt32Array([i-N-2, i-N-1, i, i-N-2, i, i-1]))
	if pickable and not part.is_empty():
		_picker.add_mesh(part, _texture(key), verts)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_meshes.append(mesh)
	draw_mesh(mesh, _texture(key), Transform2D.IDENTITY, tint)
	return mesh


func _draw_clothes(w: float, h: float, skin: Color) -> void:
	var model := _i("outfit")
	var fit: Vector2 = COLLARS[model]
	var neck := _f("neck_width") * sqrt(w)
	var shoulders := clampf(0.84 * sqrt(w), 0.74, 0.98)
	var outfit_top := 90.0 + (h - 1.0) * 92.0
	var neck_top := 53.0 * h
	var neck_height := outfit_top + 126.0 - neck_top
	var opening := outfit_top + fit.x - neck_top
	# Плавно сужаем шею к вырезу, оставляя под тканью небольшой запас.
	var neck_pos := Vector2(-54 * neck, neck_top) + offset_for("neck")
	_warp("neck", "neck", neck_pos, Vector2(108 * neck, neck_height), skin,
		func(uv: Vector2) -> Vector2:
			var blend := smoothstep(opening - 52, opening - 4, uv.y * neck_height)
			return Vector2(0.5 + (uv.x - 0.5) * lerpf(1.0, fit.y, blend), uv.y))

	var outfit_pos := Vector2(-250, outfit_top) + offset_for("outfit")
	var mesh := _warp("outfit", "outfit%d" % model, outfit_pos, Vector2(500, 240), Color.WHITE,
		func(uv: Vector2) -> Vector2:
			var x := uv.x - 0.5
			var collar := minf(absf(x), 0.125) * signf(x)
			var taper := 1.0 - smoothstep(0.41, 0.90, uv.y)
			return Vector2(0.5 + x * shoulders + collar * (neck * 0.96 - shoulders) * taper, uv.y))
	# Повторно используем сетку одежды: цвет не меняет силуэт и область захвата.
	var dye := _i("outfit_color")
	if dye > 0:
		var color := FaceDefs.option_color("outfit_color", dye)
		draw_mesh(mesh, _texture("fabric%d" % model), Transform2D.IDENTITY, Color(color * 1.22, 1.0))


func _draw() -> void:
	_meshes.clear()
	_picker.layers.clear()
	if params.is_empty():
		return
	var skin := _skin()
	var hair := _hair()
	hair.a = 1.0
	var head: Vector3 = HEAD[_i("head_shape")]
	var contour: Vector3 = CONTOUR[_i("face_shape")]
	var w := _f("head_width") * head.x
	var h := _f("head_height") * head.y
	# Линия глаз двигается независимо от черепа и нижней части лица.
	var shift := offset_for("head")
	var origin := shift + Vector2(0, -10)
	var eyes := shift + Vector2(0, _eye_y())
	var unit := Vector2(w, h) * SCALE
	_draw_clothes(w, h, skin)

	var jaw := _f("jaw_width") - 0.55
	var cheek := _f("cheekbones") - 0.5
	var chin := _f("chin_length") - 0.6
	var shape := func(uv: Vector2) -> Vector2:
		var lower := smoothstep(0.60, 0.88, uv.y)
		var middle := exp(-pow((uv.y - 0.63) / 0.12, 2))
		return Vector2(uv.x + (uv.x - 0.5) * (lower * (jaw * 0.49 + contour.y)
			+ middle * (cheek * 0.17 + contour.x) + head.z * (1.0 - smoothstep(0.24, 0.5, uv.y))),
			uv.y + lower * (chin * 0.095 + contour.z))
	var top := origin - Vector2(500, 700) * unit
	for side: float in [-1.0, 1.0]:
		var part := "ear_l" if side < 0 else "ear_r"
		var ear_y := 27.0 + (_f("ear_height") - 0.5) * 52.0
		var anchor := Vector2(0.5 + side * 0.455, (700.0 + ear_y / SCALE) / 1420.0)
		var ear := top + Vector2(shape.call(anchor)) * Vector2(1000, 1420) * unit
		_layer(part, "ear", ear + offset_for(part), Vector2(side * 41 * w, 66 * h) * _f("ear_size"), skin)
	_warp("head", "head", top, Vector2(1000, 1420) * unit, skin, shape)
	_warp("", "age", top, Vector2(1000, 1420) * unit, Color(skin, _f("age")), shape)
	var style := _i("hair_style")
	if style > 0:
		var key := "hair%d" % style
		var length := _texture(key).get_height() / 0.8
		var forehead := (_f("forehead_height") - 0.6) * 42.0
		var hair_pos := origin - Vector2(800, 800) * unit + offset_for("hair")
		_warp("hair", key, hair_pos, Vector2(1600, length) * unit, hair,
			func(uv: Vector2) -> Vector2:
				var y := uv.y * length
				var point := Vector2(0.5 + (uv.x - 0.5) * 1.6, (y - 100.0) / 1420.0)
				var dx := Vector2(shape.call(point)).x - point.x
				# Высота лба меняет только линию роста, не сдвигая макушку и виски.
				var fringe := smoothstep(170, 380, y) * (1.0 - smoothstep(490, 760, y))
				fringe *= 1.0 - smoothstep(0.15, 0.29, absf(uv.x - 0.5))
				return uv + Vector2(dx / 1.6 * (1.0 - smoothstep(850, 1230, y)), -forehead * fringe / (unit.y * length)))

	var eye := str(_i("eye_type"))
	var spacing := 38.0 * w * lerpf(1.0, _f("eye_spacing"), 0.78)
	var eye_scale := lerpf(1.0, _f("eye_size"), 0.8) * sqrt(w)
	var open := 1.14 - _f("eyelid") * 0.62
	var iris := FaceDefs.option_color("eye_color", _i("eye_color")).lightened(0.13)
	for side: float in [-1.0, 1.0]:
		var eye_part := "eye_l" if side < 0 else "eye_r"
		var brow_part := "brow_l" if side < 0 else "brow_r"
		var center := eyes + Vector2(side * spacing, 0) + offset_for(eye_part)
		var tilt: float = side * _f("eye_tilt") * 0.63
		var sz := Vector2(-side * 344, 218 * open) * SCALE * eye_scale
		var eye_pos := center + Vector2(0, 17 * SCALE * eye_scale * open).rotated(tilt)
		_layer(eye_part, "eye" + eye, eye_pos, sz, skin, tilt)
		_layer("", "sclera" + eye, eye_pos, sz, Color.WHITE, tilt)
		_layer("", "iris" + eye, eye_pos, sz, iris, tilt)
		var radius := 2.65 * eye_scale * _f("pupil_size")
		draw_circle(center, minf(radius, 3.6 * eye_scale * open), Color("#130f0e"), true, -1, true)
		draw_circle(center + Vector2(-1.1, -0.8) * eye_scale, 0.78 * eye_scale, Color(1, 1, 1, 0.84), true, -1, true)
		var brow := eyes + Vector2(side * 39.0 * w * lerpf(1.0, _f("brow_spacing"), 0.78), -20 + (_f("brow_height") - 0.5) * 33)
		_layer(brow_part, "brow" + str(_i("brow_type")), brow + offset_for(brow_part), Vector2(-side * 72 * w, 32 * _f("brow_thickness")), hair, side * _f("brow_angle") * 0.8)

	var tip := _f("nose_tip") - 0.5
	var nose_size := Vector2(370 * _f("nose_width"), 392 * lerpf(1.0, _f("nose_length"), 0.71)) * SCALE * Vector2(sqrt(w), h)
	_warp("nose", "nose" + str(_i("nose_type")), origin + offset_for("nose") - Vector2(nose_size.x * 0.5, 7), nose_size, skin,
		func(uv: Vector2) -> Vector2:
			var end := smoothstep(0.50, 0.83, uv.y) * tip
			return uv + Vector2((uv.x - 0.5) * 0.49, 0.105) * end)
	var mouth := origin + Vector2(0, maxf(79.0 * h + (_f("mouth_height") - 0.5) * 58.0, nose_size.y * 0.93 + 8.0))
	var lips := Vector2(522 * _f("mouth_width") * sqrt(w), 246 * _f("lip_thickness")) * SCALE
	var beard := _i("facial_hair")
	if beard in [1, 3, 4, 5, 10, 11, 12, 13, 14, 15]:
		var beard_pos := origin + Vector2(-500, 140) * unit
		_warp("beard", "beard%d" % beard, beard_pos + offset_for("beard"), Vector2(1000, 900) * unit, hair,
			func(uv: Vector2) -> Vector2:
				var point := Vector2(uv.x, (840 + uv.y * 900) / 1420.0)
				var delta := Vector2(shape.call(point)) - point
				return uv + delta * Vector2(1, 1420.0 / 900))
	var smile := _f("smile")
	_warp("mouth", "mouth" + str(_i("mouth_type")), mouth + offset_for("mouth") - lips * 0.5, lips, skin,
		func(uv: Vector2) -> Vector2:
			return uv - Vector2(0, smile * pow(uv.x - 0.5, 2) * 1.85))
	if beard in [1, 2, 3, 4, 5, 6, 7, 8, 9, 13, 14, 15]:
		var key := "stache%d" % beard
		var height := _texture(key).get_height() * SCALE
		_layer("stache", key, mouth + offset_for("stache") + Vector2(0, height * 0.5 - 150 * SCALE), Vector2(lips.x * 1.15, height), hair)
	if _i("glasses") > 0:
		_layer("glasses", "glasses%d" % _i("glasses"), eyes + offset_for("glasses"), Vector2(200 * w, 84 * sqrt(w)), Color.WHITE)
