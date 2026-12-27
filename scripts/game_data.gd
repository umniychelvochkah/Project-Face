extends Node

# Уровни-знаменитости. Данные лежат в data/celebrities.json,
# лицо цели задаётся теми же параметрами, что и у игрока.

const ROUND_SECONDS := 300
const LEVELS_PATH := "res://data/celebrities.json"

var levels: Array = []
var session_mode := "campaign"
var session_index := 0
var session_active := false
var return_to_level: int = -1


func _ready() -> void:
	load_levels()


func load_levels() -> void:
	levels.clear()
	if FileAccess.file_exists(LEVELS_PATH):
		var parser := JSON.new()
		var err := parser.parse(FileAccess.get_file_as_string(LEVELS_PATH))
		if err == OK and parser.data is Dictionary and parser.data.get("levels") is Array:
			for raw in parser.data["levels"]:
				if raw is Dictionary:
					levels.append(_normalize_level(raw))
		else:
			push_warning("Project Face: levels file is broken, using fallback")
	if levels.is_empty():
		levels = _fallback_levels()

	for i in range(levels.size()):
		levels[i]["index"] = i


func _normalize_level(raw: Dictionary) -> Dictionary:
	var face := FaceDefs.defaults()
	if raw.get("face") is Dictionary:
		for spec in FaceDefs.all_defs():
			var key: String = spec["key"]
			var value = raw["face"].get(key)
			if not (value is float or value is int):
				continue
			if spec.has("options"):
				face[key] = clampi(int(value), 0, spec["options"].size() - 1)
			else:
				face[key] = clampf(float(value), spec["min"], spec["max"])
	return {
		"id": String(raw.get("id", "level")),
		"name": String(raw.get("name", "Unknown")),
		"category": String(raw.get("category", "actor")),
		"difficulty": clampi(int(raw.get("difficulty", 2)), 1, 5),
		"time": clampi(int(raw.get("time", ROUND_SECONDS)), 60, 300),
		"portrait": String(raw.get("portrait", "")),
		"face": face,
	}


func count() -> int:
	return levels.size()


func get_level(index: int) -> Dictionary:
	if levels.is_empty():
		return {}
	return levels[clampi(index, 0, levels.size() - 1)]


func start_level(index: int) -> bool:
	var current := int(Save.data["current_level"])
	if index < 0 or index >= count() or index > current:
		return false
	session_mode = "campaign" if index == current else "replay"
	session_index = index
	session_active = true
	return_to_level = -1
	return true


func start_campaign() -> void:
	# После завершения кампании последний уровень доступен только как повтор.
	start_level(mini(int(Save.data["current_level"]), count() - 1))


func start_daily() -> void:
	session_mode = "daily"
	session_index = get_daily_index()
	session_active = true
	return_to_level = -1


func get_daily_index() -> int:
	if levels.is_empty():
		return 0
	var today := Save.today_string()
	var h := absi(hash(today + ":project_face_daily"))
	return h % levels.size()


func _fallback_levels() -> Array:
	var a := _normalize_level({
		"id": "adele", "name": "Adele", "category": "singer", "difficulty": 1, "time": ROUND_SECONDS,
		"face": {"skin": 0, "hair_style": 5, "hair_color": 3, "eye_size": 1.2, "lip_thickness": 1.25},
	})
	var b := _normalize_level({
		"id": "rowan_atkinson", "name": "Rowan Atkinson", "category": "actor", "difficulty": 1, "time": ROUND_SECONDS,
		"face": {"skin": 1, "hair_style": 2, "hair_color": 1, "eye_size": 1.3, "brow_thickness": 1.3, "nose_length": 1.3},
	})
	var c := _normalize_level({
		"id": "dwayne_johnson", "name": "Dwayne Johnson", "category": "actor", "difficulty": 1, "time": ROUND_SECONDS,
		"face": {"skin": 6, "hair_style": 0, "jaw_width": 1.0, "head_width": 1.12, "nose_width": 1.2},
	})
	return [a, b, c]
