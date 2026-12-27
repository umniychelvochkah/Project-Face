extends Node

# Прогресс, монеты, серия дней и заморозки.
# Формат — обычный JSON в user://, чтобы его было легко чинить руками.

const SAVE_PATH := "user://project_face_save.json"
const MAX_FREEZES := 2
const STREAK_LOSS_DAYS := 7

var data := {
	"version": 1,
	"coins": 0,
	"current_level": 0,
	"best_scores": {},
	"language": "ru",
	"streak": 0,
	"freezes": 2,
	"last_play_date": "",
	"last_freeze_streak": 0,
	"daily_date": "",
	"daily_done": false,
	"daily_score": 0,
}


func _ready() -> void:
	load_game()
	check_daily_reset()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var text := FileAccess.get_file_as_string(SAVE_PATH)
	if text.is_empty():
		return
	var parsed = JSON.parse_string(text)
	if parsed is not Dictionary:
		push_warning("Project Face: could not parse save file")
		return
	for key in data.keys():
		if not parsed.has(key):
			continue
		var value = parsed[key]
		if data[key] is int and (value is float or value is int):
			data[key] = maxi(0, int(value))
		elif typeof(value) == typeof(data[key]):
			data[key] = value
	data["freezes"] = mini(data["freezes"], MAX_FREEZES)
	data["daily_score"] = mini(data["daily_score"], 100)
	for id in data["best_scores"].keys():
		var score = data["best_scores"][id]
		data["best_scores"][id] = clampi(int(score), 0, 100) if score is float or score is int else 0


func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Project Face: cannot write save file")
		return
	file.store_string(JSON.stringify(data, "\t"))


func today_string() -> String:
	var d := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(d["year"]), int(d["month"]), int(d["day"])]


func days_since(date_string: String) -> int:
	if date_string.is_empty():
		return 0
	var parts := date_string.split("-")
	if parts.size() != 3:
		return 0
	var past := Time.get_unix_time_from_datetime_dict({
		"year": int(parts[0]), "month": int(parts[1]), "day": int(parts[2]),
		"hour": 12, "minute": 0, "second": 0,
	})
	var now := Time.get_unix_time_from_datetime_dict({
		"year": int(Time.get_date_dict_from_system()["year"]),
		"month": int(Time.get_date_dict_from_system()["month"]),
		"day": int(Time.get_date_dict_from_system()["day"]),
		"hour": 12, "minute": 0, "second": 0,
	})
	return int(round(float(now - past) / 86400.0))


func refresh_streak() -> void:
	var last := String(data["last_play_date"])
	if last.is_empty():
		return
	var gap := days_since(last)
	if gap > STREAK_LOSS_DAYS:
		data["streak"] = 0
		data["freezes"] = 0
		save_game()
	elif gap > 1:
		var missed := gap - 1
		if missed > int(data["freezes"]):
			data["streak"] = 0
			data["freezes"] = 0
			save_game()


func register_play() -> Dictionary:
	var today := today_string()
	var last := String(data["last_play_date"])
	if last == today:
		return {"freeze_used": false, "started": false}

	var gap := 999
	if not last.is_empty():
		gap = days_since(last)

	var freeze_used := false
	var streak := int(data["streak"])
	if last.is_empty():
		streak = 1
	elif gap == 1:
		streak += 1
	elif gap <= STREAK_LOSS_DAYS:
		var missed := gap - 1
		if missed > 0 and int(data["freezes"]) >= missed:
			data["freezes"] = int(data["freezes"]) - missed
			freeze_used = true
			streak += 1
		else:
			streak = 1
			data["freezes"] = 0
	else:
		streak = 1
		data["freezes"] = 0

	if streak == 1:
		data["last_freeze_streak"] = 0
	data["streak"] = streak
	data["last_play_date"] = today

	# одна заморозка за каждые 7 дней серии
	if streak > 0 and streak % 7 == 0 and int(data["freezes"]) < MAX_FREEZES \
			and int(data["last_freeze_streak"]) != streak:
		data["freezes"] = int(data["freezes"]) + 1
		data["last_freeze_streak"] = streak

	save_game()
	return {"freeze_used": freeze_used, "started": streak == 1}


func check_daily_reset() -> void:
	var today := today_string()
	if String(data["daily_date"]) == today:
		return
	data["daily_date"] = today
	data["daily_done"] = false
	data["daily_score"] = 0
	save_game()


func get_best(level_id: String) -> int:
	var best: Dictionary = data["best_scores"]
	return int(best.get(level_id, 0))


func complete_level(level: Dictionary, score: int, mode: String, index: int, total: int) -> Dictionary:
	var s := clampi(score, 0, 100)
	var level_id := String(level.get("id", "level_%d" % index))
	var prev_best := get_best(level_id)
	var new_record := s > prev_best
	if new_record:
		data["best_scores"][level_id] = s

	var outcome := {
		"coins": 0,
		"new_record": new_record,
		"prev_best": prev_best,
		"daily": false,
		"daily_bonus": false,
		"freeze_used": false,
	}
	# Повтор и повторно присланный результат кампании могут улучшить только рекорд.
	var current_campaign := mode == "campaign" and index >= 0 and index < total \
			and index == int(data["current_level"])
	if not current_campaign and mode != "daily":
		if new_record:
			save_game()
		return outcome

	var earned := 20 + int(round(float(s) * float(s) / 100.0))
	if current_campaign:
		data["current_level"] = index + 1
	else:
		check_daily_reset()
		if not bool(data["daily_done"]):
			earned *= 2
			outcome["daily_bonus"] = true
			outcome["daily"] = true
			data["daily_done"] = true
			data["daily_score"] = s
		else:
			earned = 0

	data["coins"] = int(data["coins"]) + earned
	outcome["coins"] = earned
	outcome["freeze_used"] = bool(register_play().get("freeze_used", false))
	save_game()
	return outcome


func reset_progress() -> void:
	var language := String(data["language"])
	data = {
		"version": 1,
		"coins": 0,
		"current_level": 0,
		"best_scores": {},
		"language": language,
		"streak": 0,
		"freezes": 2,
		"last_play_date": "",
		"last_freeze_streak": 0,
		"daily_date": today_string(),
		"daily_done": false,
		"daily_score": 0,
	}
	save_game()
