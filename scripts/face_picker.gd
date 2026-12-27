extends RefCounted

# Список следует порядку отрисовки. Для деформированных слоёв используем
# те же треугольники и UV, что и при выводе на экран.
const GRID := 16
static var _masks := {}
var layers: Array[Dictionary] = []


func add_flat(part: String, texture: Texture2D, center: Vector2, size: Vector2, angle: float) -> void:
	var basis := Transform2D(angle, size, 0, center)
	layers.append({"part": part, "texture": texture, "inverse": basis.affine_inverse()})


func add_mesh(part: String, texture: Texture2D, points: PackedVector2Array) -> void:
	var bounds := Rect2(points[0], Vector2.ZERO)
	for p in points:
		bounds = bounds.expand(p)
	layers.append({"part": part, "texture": texture, "points": points, "bounds": bounds})


func _mesh_uv(layer: Dictionary, point: Vector2) -> Vector2:
	if not layer.bounds.has_point(point):
		return -Vector2.ONE
	var points: PackedVector2Array = layer.points
	for row in GRID:
		for col in GRID:
			var i := row * (GRID + 1) + col
			var corner := points[i]
			var diagonal := points[i + GRID + 2] - corner
			var local := point - corner
			var first := diagonal.cross(local) <= 0
			var edge := points[i + (1 if first else GRID + 1)] - corner
			var det := edge.cross(diagonal)
			if is_zero_approx(det):
				continue
			var a := local.cross(diagonal) / det
			var b := edge.cross(local) / det
			if a >= 0 and b >= 0 and a + b <= 1.00001:
				var uv := Vector2(a + b, b) if first else Vector2(b, a + b)
				return (Vector2(col, row) + uv) / GRID
	return -Vector2.ONE


func pick(point: Vector2, underneath: bool) -> String:
	var skipped := ""
	for i in range(layers.size() - 1, -1, -1):
		var layer := layers[i]
		if layer.part == skipped:
			continue
		var uv: Vector2 = layer.inverse * point + Vector2(0.5, 0.5) if layer.has("inverse") else _mesh_uv(layer, point)
		if not Rect2(Vector2.ZERO, Vector2.ONE).has_point(uv):
			continue
		var texture: Texture2D = layer.texture
		if not _masks.has(texture):
			var image := texture.get_image()
			if image == null:
				continue
			var bitmap := BitMap.new()
			bitmap.create_from_image_alpha(image, 0.34 if layer.part == "glasses" else 0.18)
			_masks[texture] = bitmap
		var mask: BitMap = _masks[texture]
		if not mask.get_bitv(Vector2i(uv * Vector2(mask.get_size()))):
			continue
		if underneath and skipped.is_empty():
			skipped = layer.part
			continue
		return layer.part
	return skipped
