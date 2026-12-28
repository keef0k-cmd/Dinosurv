extends Node
## EpochManager — эпохи цивилизации PROJECT: ORIGIN.
##
## Читает res://data/epochs/epochs_data.gd. Текущая эпоха вычисляется по навыкам
## игрока: берётся самая старшая эпоха, все требования которой выполнены.
## Когда эпоха меняется, EpochManager шлёт сигнал Events.epoch_changed.
##
## Что даёт другим системам:
##   get_current_id() / get_current_name() / get_current_epoch() — какая эпоха сейчас;
##   get_craft_difficulty() — множитель сложности крафта (его читает RecipeDB);
##   is_epoch_reached(era_id) — открыта ли эпоха (проверяет RecipeDB у рецептов);
##   get_trade_buy_multiplier() / get_trade_sell_rate() — курс торговли (читает Economy);
##   get_epoch_npcs() / get_epoch_animals() — кого можно встретить в эту эпоху;
##   get_progress_text(skills) — строка «До “Племя”: Выживание ур. 2 (есть 1)» для HUD.

const DATA_PATH: String = "res://data/epochs/epochs_data.gd"

var _epochs: Array = []
var _current_index: int = 0
var _loaded_from_save: bool = false
var _saved_floor: int = -1


func _ready() -> void:
	_load_epochs()
	Events.skill_level_changed.connect(_on_skill_level_changed)
	Events.game_loaded.connect(_on_game_loaded)
	Events.quest_completed.connect(_on_quest_completed)


func _load_epochs() -> void:
	_epochs.clear()
	_current_index = 0
	if not ResourceLoader.exists(DATA_PATH):
		push_error("EpochManager: не найден файл данных: " + DATA_PATH)
		return
	var scr = load(DATA_PATH)
	if scr == null:
		push_error("EpochManager: не удалось загрузить: " + DATA_PATH)
		return
	var data_obj = scr.new()
	if data_obj == null or not data_obj.has_method("get_epochs"):
		push_error("EpochManager: в файле данных нет метода get_epochs()")
		return
	var loaded: Array = data_obj.call("get_epochs")
	for raw in loaded:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var epoch: Dictionary = (raw as Dictionary).duplicate(true)
		if String(epoch.get("id", "")) == "":
			push_warning("EpochManager: эпоха без id пропущена")
			continue
		_epochs.append(epoch)
	print("EpochManager: загружено эпох: %d (текущая: %s)" % [_epochs.size(), get_current_name()])


# ---------------------------------------------------------------- Вопросы об эпохах

func get_epochs() -> Array:
	return _epochs


func get_epoch_count() -> int:
	return _epochs.size()


func get_epoch_index(epoch_id: String) -> int:
	for i in range(_epochs.size()):
		if String(_epochs[i].get("id", "")) == epoch_id:
			return i
	return -1


func has_epoch(epoch_id: String) -> bool:
	return get_epoch_index(epoch_id) >= 0


func get_epoch(epoch_id: String) -> Dictionary:
	var index: int = get_epoch_index(epoch_id)
	if index < 0:
		return {}
	return _epochs[index]


func get_epoch_name_by_id(epoch_id: String) -> String:
	var epoch: Dictionary = get_epoch(epoch_id)
	return String(epoch.get("name", epoch_id))


func get_current_index() -> int:
	return _current_index


func get_current_epoch() -> Dictionary:
	if _epochs.is_empty():
		return {}
	return _epochs[clampi(_current_index, 0, _epochs.size() - 1)]


func get_current_id() -> String:
	return String(get_current_epoch().get("id", ""))


func get_current_name() -> String:
	return String(get_current_epoch().get("name", "—"))


func get_current_desc() -> String:
	return String(get_current_epoch().get("desc", ""))


func get_next_epoch() -> Dictionary:
	var next_index: int = _current_index + 1
	if next_index >= 0 and next_index < _epochs.size():
		return _epochs[next_index]
	return {}


func is_last_epoch() -> bool:
	return _current_index >= _epochs.size() - 1


## Открыта ли эпоха (уже наступила или была раньше). Неизвестную эпоху считаем открытой,
## чтобы опечатка в данных не блокировала рецепт навсегда.
func is_epoch_reached(epoch_id: String) -> bool:
	var index: int = get_epoch_index(epoch_id)
	if index < 0:
		return true
	return index <= _current_index


# ---------------------------------------------------------------- Множители эпохи

func get_craft_difficulty() -> float:
	return maxf(0.1, float(get_current_epoch().get("craft_difficulty", 1.0)))


func get_craft_difficulty_for(epoch_id: String) -> float:
	var epoch: Dictionary = get_epoch(epoch_id)
	if epoch.is_empty():
		return 1.0
	return maxf(0.1, float(epoch.get("craft_difficulty", 1.0)))


## Множитель цен покупки у торговца: чем позже эпоха, тем выгоднее обмен.
func get_trade_buy_multiplier() -> float:
	return clampf(float(get_current_epoch().get("trade_buy_mult", 1.0)), 0.2, 1.5)


## Доля базовой цены, которую платят игроку при продаже (курс эпохи).
func get_trade_sell_rate() -> float:
	return clampf(float(get_current_epoch().get("trade_sell_rate", 0.5)), 0.1, 1.0)


func get_epoch_npcs() -> Array:
	return get_current_epoch().get("npcs", [])


func get_epoch_animals() -> Array:
	return get_current_epoch().get("animals", [])


func get_epoch_unlocks() -> String:
	return String(get_current_epoch().get("unlocks", ""))


# ---------------------------------------------------------------- Вычисление эпохи

## Самая старшая эпоха, все требования которой выполнены при данных навыках.
func compute_index(skills) -> int:
	if skills == null or _epochs.is_empty():
		return 0
	var best: int = 0
	for i in range(_epochs.size()):
		if _requirements_met(_epochs[i], skills):
			best = i
	return best


func _requirements_met(epoch: Dictionary, skills) -> bool:
	var req: Dictionary = epoch.get("requires", {})
	for key in req.keys():
		var need: int = int(req[key])
		var have: int = 0
		if skills != null:
			have = int(skills.get_level(StringName(String(key))))
		if have < need:
			return false
	var rq: String = str(epoch.get("requires_quest", ""))
	if rq != "" and not _quest_done(epoch):
		return false
	return true


## Название задания для подсказки; если QuestManager не готов — сам id.
func _quest_label(quest_id: String) -> String:
	var qm = get_node_or_null("/root/QuestManager")
	if qm != null:
		var q: Dictionary = qm.get_quest(quest_id)
		var qname: String = String(q.get("name", ""))
		if qname != "":
			return qname
	return quest_id


## Выполнено ли задание эпохи (requires_quest). Пустой id — условие не задано.
func _quest_done(epoch: Dictionary) -> bool:
	var rq: String = str(epoch.get("requires_quest", ""))
	if rq == "":
		return true
	var qm = get_node_or_null("/root/QuestManager")
	if qm == null:
		return false
	return bool(qm.is_completed(rq))


## Пересчитать эпоху по компоненту навыков. true — эпоха изменилась (сигнал уже послан).
func refresh_from_skills(skills) -> bool:
	if _epochs.is_empty():
		return false
	var index: int = clampi(compute_index(skills), 0, _epochs.size() - 1)
	if _saved_floor >= 0:
		if index > _saved_floor:
			_saved_floor = -1
		else:
			index = _saved_floor
	if index == _current_index:
		return false
	_current_index = index
	var epoch: Dictionary = get_current_epoch()
	Events.epoch_changed.emit(
		String(epoch.get("id", "")),
		_current_index,
		String(epoch.get("name", ""))
	)
	return true


## Пересчитать эпоху по навыкам игрока (ищет его в группе "player").
func refresh_from_player() -> bool:
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	var player: Node = tree.get_first_node_in_group("player")
	if player == null:
		return false
	return refresh_from_skills(player.get("skills"))


## Принудительно включить эпоху (отладка, тесты, будущие сюжетные события).
func force_epoch(epoch_id: String) -> bool:
	var index: int = get_epoch_index(epoch_id)
	if index < 0:
		return false
	if index == _current_index:
		return true
	_saved_floor = -1
	_current_index = index
	var epoch: Dictionary = get_current_epoch()
	Events.epoch_changed.emit(
		String(epoch.get("id", "")),
		_current_index,
		String(epoch.get("name", ""))
	)
	return true


func get_save_data() -> Dictionary:
	if _epochs.is_empty():
		_load_epochs()
	return {"index": _current_index, "id": get_current_id()}


func load_save_data(data: Dictionary) -> void:
	if data.is_empty():
		return
	if _epochs.is_empty():
		_load_epochs()
	var idx: int = int(data.get("index", 0))
	_current_index = clampi(idx, 0, maxi(_epochs.size() - 1, 0))
	_loaded_from_save = true
	_saved_floor = _current_index


func reset() -> void:
	_current_index = 0
	_loaded_from_save = false
	_saved_floor = -1


func _on_skill_level_changed(_skill_id: StringName, _level: int) -> void:
	# Пересчёт откладываем на конец кадра: уровней за один кадр может прийти много.
	call_deferred("refresh_from_player")


func _on_quest_completed(_quest_id: String) -> void:
	call_deferred("refresh_from_player")


func _on_game_loaded(_slot: int) -> void:
	if _loaded_from_save:
		_loaded_from_save = false
		return
	if _saved_floor < 0:
		_saved_floor = clampi(_current_index, 0, maxi(_epochs.size() - 1, 0))
	call_deferred("refresh_from_player")


# ---------------------------------------------------------------- Тексты для интерфейса

## Требования эпохи человеческим языком. skills — SkillComponent или null.
func get_requirements_text(epoch: Dictionary, skills = null) -> String:
	var req: Dictionary = epoch.get("requires", {})
	var quest_note: String = ""
	if not _quest_done(epoch):
		quest_note = "Задание: %s" % _quest_label(str(epoch.get("requires_quest", "")))
	if req.is_empty():
		return quest_note if quest_note != "" else "без условий"
	var parts: Array[String] = []
	for key in req.keys():
		var skill_id: StringName = StringName(String(key))
		var need: int = int(req[key])
		if skills != null:
			var have: int = int(skills.get_level(skill_id))
			parts.append("%s ур. %d (есть %d)" % [SkillDB.get_skill_name(skill_id), need, have])
		else:
			parts.append("%s ур. %d" % [SkillDB.get_skill_name(skill_id), need])
	var text: String = ", ".join(parts)
	if quest_note != "":
		text += "; " + quest_note
	return text


## Строка прогресса до следующей эпохи для HUD.
func get_progress_text(skills = null) -> String:
	var next_epoch: Dictionary = get_next_epoch()
	if next_epoch.is_empty():
		return "Все эпохи пройдены"
	return "До «%s»: %s" % [
		String(next_epoch.get("name", "?")),
		get_requirements_text(next_epoch, skills)
	]


## Чего не хватает до следующей эпохи — списком. Пусто — всё выполнено.
func get_missing_for_next(skills) -> Array:
	var result: Array = []
	var next_epoch: Dictionary = get_next_epoch()
	if next_epoch.is_empty():
		return result
	var req: Dictionary = next_epoch.get("requires", {})
	for key in req.keys():
		var skill_id: StringName = StringName(String(key))
		var need: int = int(req[key])
		var have: int = 0
		if skills != null:
			have = int(skills.get_level(skill_id))
		if have < need:
			result.append({
				"skill": String(skill_id),
				"name": SkillDB.get_skill_name(skill_id),
				"need": need,
				"have": have,
			})
	if not _quest_done(next_epoch):
		var rq: String = str(next_epoch.get("requires_quest", ""))
		result.append({
			"skill": "quest",
			"name": _quest_label(rq),
			"need": 1,
			"have": 0,
		})
	return result
