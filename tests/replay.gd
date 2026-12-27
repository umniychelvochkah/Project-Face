extends Node

var _failures := 0
var _empty_save: Dictionary


func _ready() -> void:
	if OS.get_environment("PROJECT_FACE_TEST") != "isolated" \
			or not OS.get_environment("APPDATA").ends_with("profile") \
			or not OS.get_environment("LOCALAPPDATA").ends_with("profile"):
		get_tree().quit(2)
		return
	if GameData.count() < 6:
		push_error("REPLAY: нужны как минимум шесть уровней")
		get_tree().quit(1)
		return

	Save.reset_progress()
	_empty_save = Save.data.duplicate(true)
	GameData.session_active = false
	GameData.return_to_level = 0
	_reject(1)
	_start(0, "campaign")
	if not _load_v1():
		get_tree().quit(1)
		return
	_check_records()
	_check_daily_and_continue()
	_check_completed_campaign()
	if _failures == 0:
		print("REPLAY PASS")
	get_tree().quit(0 if _failures == 0 else 1)


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failures += 1
		push_error("REPLAY: " + message)


func _session() -> Array:
	return [GameData.session_active, GameData.session_mode, GameData.session_index]


func _reject(index: int) -> void:
	var before := _session()
	var return_to := GameData.return_to_level
	_check(not GameData.start_level(index), "разрешён закрытый индекс %d" % index)
	_check(_session() == before and GameData.return_to_level == return_to, "отказ изменил сессию для индекса %d" % index)


func _start(index: int, mode: String) -> void:
	var before := Save.data.duplicate(true)
	_check(GameData.start_level(index), "не удалось открыть уровень %d" % index)
	_check(_session() == [true, mode, index], "неверная сессия %s для %d" % [mode, index])
	_check(Save.data == before, "выбор уровня изменил сохранение")


func _reload(expected: Dictionary, context: String) -> void:
	# Не позволяем тесту пройти за счёт оставшихся в памяти рекордов.
	Save.data = _empty_save.duplicate(true)
	Save.load_game()
	_check(Save.data == expected, "после загрузки: " + context)


func _load_v1() -> bool:
	# Старый формат не содержит отдельного списка пройденных уровней.
	# У первого уровня 0 очков, поэтому в best_scores его вообще нет.
	var old := {
		"version": 1, "coins": 317, "current_level": 2, "language": "en",
		"best_scores": {}, "streak": 9, "freezes": 1, "last_freeze_streak": 7,
		"last_play_date": "2020-01-01", "daily_date": Save.today_string(),
		"daily_done": false, "daily_score": 0,
	}
	old.best_scores[GameData.get_level(1).id] = 44
	var file := FileAccess.open(Save.SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("REPLAY: не удалось записать сохранение v1")
		return false
	file.store_string(JSON.stringify(old))
	file.close()
	_reload(old, "сохранение v1")
	return _failures == 0


func _finish(score: int) -> Dictionary:
	var index := GameData.session_index
	return Save.complete_level(GameData.get_level(index), score, GameData.session_mode, index, GameData.count())


func _replay(index: int, score: int, previous: int, stars: int) -> void:
	var expected := Save.data.duplicate(true)
	var id: String = GameData.get_level(index).id
	var label := "уровень %d, %d -> %d" % [index, previous, score]
	if score > previous:
		expected.best_scores[id] = score
	_start(index, "replay")
	var result := _finish(score)
	_check(result.get("coins") == 0 and result.get("daily_bonus") == false and result.get("daily") == false, "награда за повтор: " + label)
	_check(result.get("prev_best") == previous and result.get("new_record") == (score > previous), "признак рекорда: " + label)
	_check(Save.data == expected, "повтор должен менять только рекорд: " + label)
	_reload(expected, label)
	_check(Save.get_best(id) == maxi(score, previous), "рекорд: " + label)
	_check(FaceScoring.stars(Save.get_best(id)) == stars, "звёзды рекорда: " + label)


func _check_records() -> void:
	_start(2, "campaign")
	_reject(-1)
	_reject(3)
	_reject(GameData.count())
	_replay(0, 0, 0, 0)
	_reject(3)
	_replay(1, 44, 44, 0)
	_replay(1, 45, 44, 1)
	_replay(1, 67, 45, 1)
	_replay(1, 68, 67, 2)
	_replay(1, 79, 68, 2)
	_replay(1, 80, 79, 3)
	_replay(1, 44, 80, 3)
	_replay(1, 80, 80, 3)


func _check_daily_and_continue() -> void:
	# Фиксируем цель ежедневки, чтобы тест не зависел от хеша сегодняшней даты.
	var future := 4
	GameData.start_daily()
	GameData.session_index = future
	_reject(future)
	var daily := _finish(90)
	_check(daily.get("daily_bonus") == true and daily.get("coins") == 202, "награда ежедневки")
	_check(Save.data.daily_done and Save.data.daily_score == 90, "результат ежедневки")
	_check(Save.data.current_level == 2 and Save.get_best(GameData.get_level(future).id) == 90, "ежедневка не открывает уровень")
	_reload(Save.data.duplicate(true), "ежедневка на будущем уровне")
	_reject(future)
	_replay(0, 100, 0, 3)
	_reject(future)
	GameData.start_campaign()
	_check(_session() == [true, "campaign", 2], "продолжение после повтора")
	var coins := int(Save.data.coins)
	var result := _finish(0)
	_check(result.get("coins") == 20 and Save.data.coins == coins + 20, "награда кампании при 0 очков")
	_check(Save.data.current_level == 3, "нулевой результат не продвинул кампанию")
	_replay(2, 45, 0, 1)
	_start(3, "campaign")
	_reject(future)


func _check_completed_campaign() -> void:
	var total := GameData.count()
	Save.data.current_level = total - 1
	_start(total - 1, "campaign")
	_finish(0)
	_check(Save.data.current_level == total, "кампания не завершена")
	_reload(Save.data.duplicate(true), "завершённая кампания")
	_reject(total)
	_reject(-1)
	for index in range(total):
		_start(index, "replay")
	_replay(total - 1, 100, 0, 3)
	_replay(0, 0, 100, 3)
	GameData.start_campaign()
	_check(_session() == [true, "replay", total - 1], "продолжение завершённой кампании должно открыть повтор")
	_check(Save.data.current_level == total, "повтор снова открыл завершённую кампанию")
