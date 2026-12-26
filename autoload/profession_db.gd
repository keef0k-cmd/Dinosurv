extends Node
## ProfessionDB — профессии (ремёсла) в духе World of Warcraft 3.3.5 (автозагрузка).
##
## Читает res://data/professions/professions_data.gd. Отвечает за:
##   - какие профессии ИЗУЧЕНЫ игроком и уровень навыка каждой (1…300);
##   - все 8 ремёсел (category == "craft") известны с самого начала (навык 1):
##     учиться у мастеров и забывать профессии не нужно, растут все сразу;
##   - ранги: Ученик (1–75) → Подмастерье (76–150) → Умелец (151–225) → Мастер (226–300);
##   - рост навыка за крафт: add_skill(id, amount) — вызывается из RecipeDB, когда
##     игрок создал предмет по рецепту этой профессии;
##   - кто из жителей может обучить профессии (поле trainer в данных).
##
## «Добывающие» и «особые» профессии (Собирательство, Лесозаготовка, Горное дело, Охота,
## Выживание, Приручение) бесплатны, слот не занимают и растут от обычных действий —
## их уровень берётся из обычных навыков игрока (SkillDB).
##
## Сохранение: SaveManager пишет раздел "professions" (get_save_data / load_save_data).
##
## Что даёт другим системам:
##   is_learned(id) / learn(id) / forget(id) / can_learn(id);
##   get_skill(id) / add_skill(id, amount) / get_rank(id) / get_rank_name(id);
##   get_learned_ids() / get_free_slots();
##   get_trainer_of(id) / professions_for_trainer(npc_id);
##   get_skill_from_skills(id, skills) — уровень для любых профессий (включая добывающие).

signal changed

const MAX_SKILL: int = 300
const DATA_PATH: String = "res://data/professions/professions_data.gd"

var _professions: Dictionary = {}
var _ranks: Array = []
## Изученные «основные» профессии: id → навык (0…300).
var _learned: Dictionary = {}


func _ready() -> void:
	_load()


func _load() -> void:
	if not ResourceLoader.exists(DATA_PATH):
		push_error("ProfessionDB: не найден файл данных: " + DATA_PATH)
		return
	var scr = load(DATA_PATH)
	if scr == null:
		push_error("ProfessionDB: не удалось загрузить: " + DATA_PATH)
		return
	var data_obj = scr.new()
	if data_obj == null:
		push_error("ProfessionDB: пустой файл данных")
		return
	if data_obj.has_method("get_professions"):
		_professions = data_obj.call("get_professions")
	if data_obj.has_method("get_ranks"):
		_ranks = data_obj.call("get_ranks")
	_learn_all_crafts()
	print("ProfessionDB: загружено профессий: %d (все ремёсла изучены с начала игры)" % _professions.size())


## Все основные ремёсла известны с самого начала: кто ещё не изучен — навык 1.
func _learn_all_crafts() -> void:
	for id in get_craft_ids():
		if not _learned.has(id):
			_learned[id] = 1
	# Порядок как в данных (кулинария, кожевничество, …), а не как попало.
	var ordered: Dictionary = {}
	for id in get_craft_ids():
		if _learned.has(id):
			ordered[id] = _learned[id]
	_learned = ordered


# ---------------------------------------------------------------- Вопросы о профессиях

func get_all_ids() -> Array:
	return _professions.keys()


## Все id профессий-«изготовителей» (их изучают у мастера, они занимают слот).
func get_craft_ids() -> Array[String]:
	var result: Array[String] = []
	for id in _professions.keys():
		if String((_professions[id] as Dictionary).get("category", "craft")) == "craft":
			result.append(String(id))
	return result


func get_profession(profession_id) -> Dictionary:
	return _professions.get(String(profession_id), {})


func has_profession_data(profession_id) -> bool:
	return _professions.has(String(profession_id))


func get_profession_name(profession_id) -> String:
	return String(get_profession(profession_id).get("name", String(profession_id)))


func get_profession_title(profession_id) -> String:
	return String(get_profession(profession_id).get("title", get_profession_name(profession_id)))


func get_icon(profession_id) -> String:
	return String(get_profession(profession_id).get("icon", "•"))


func get_desc(profession_id) -> String:
	return String(get_profession(profession_id).get("desc", ""))


func get_category(profession_id) -> String:
	return String(get_profession(profession_id).get("category", "craft"))


## Основная профессия (изучается, занимает слот, качается крафтом)?
func is_main_profession(profession_id) -> bool:
	return get_category(profession_id) == "craft"


func get_ranks() -> Array:
	return _ranks


func get_rank_for_skill(skill: int) -> Dictionary:
	for r in _ranks:
		if skill >= int(r.get("min", 1)) and skill <= int(r.get("max", 75)):
			return r
	if skill <= 0 and not _ranks.is_empty():
		return _ranks[0]
	if not _ranks.is_empty():
		return _ranks[_ranks.size() - 1]
	return {"id": 1, "name": "Ученик", "min": 1, "max": 75}


func get_rank_name_for_skill(skill: int) -> String:
	return String(get_rank_for_skill(skill).get("name", "Ученик"))


# ---------------------------------------------------------------- Изучение и забывание

func is_learned(profession_id) -> bool:
	var id: String = String(profession_id)
	# Добывающие и особые профессии доступны всегда — их не «изучают».
	if not is_main_profession(id):
		return has_profession_data(id)
	return _learned.has(id)


func get_learned_ids() -> Array[String]:
	var result: Array[String] = []
	for id in _learned.keys():
		result.append(String(id))
	return result


func get_learned_count() -> int:
	return _learned.size()


func get_free_slots() -> int:
	return 0


## Можно ли изучить профессию. Пусто — можно.
func get_learn_reason(profession_id) -> String:
	var id: String = String(profession_id)
	if not has_profession_data(id):
		return "Неизвестная профессия"
	if not is_main_profession(id):
		return "Эта профессия доступна всегда"
	if _learned.has(id):
		return "Уже изучено"
	return ""


func can_learn(profession_id) -> bool:
	return get_learn_reason(profession_id) == ""


## Выучить профессию. true — получилось (навык начинается с 1, как у WoW).
func learn(profession_id, announce: bool = true) -> bool:
	var id: String = String(profession_id)
	if not can_learn(id):
		return false
	_learned[id] = 1
	changed.emit()
	Events.profession_learned.emit(id)
	if announce:
		Events.notice.emit("Изучена профессия: %s (%s)" % [get_profession_name(id), get_rank_name_for_skill(1)])
	return true


## Забыть профессию (кнопки «Забыть» в интерфейсе больше нет — все ремёсла изучены сразу).
func forget(profession_id) -> bool:
	var id: String = String(profession_id)
	if not _learned.has(id):
		return false
	_learned.erase(id)
	changed.emit()
	Events.profession_forgotten.emit(id)
	return true


# ---------------------------------------------------------------- Навык и ранги

## Навык изученной профессии (0 — не изучена).
func get_skill(profession_id) -> int:
	return int(_learned.get(String(profession_id), 0))


func get_rank(profession_id) -> Dictionary:
	return get_rank_for_skill(get_skill(profession_id))


func get_rank_name(profession_id) -> String:
	return get_rank_name_for_skill(get_skill(profession_id))


## Растёт ли навык профессии от крафта (основная профессия).
func grows_from_craft(profession_id) -> bool:
	return is_main_profession(profession_id) and _learned.has(String(profession_id))


## Прибавить навык профессии (за созданный предмет). Возвращает новый навык.
func add_skill(profession_id, amount: float) -> int:
	var id: String = String(profession_id)
	if not _learned.has(id) or amount <= 0.0:
		return get_skill(id)
	var old: int = int(_learned[id])
	var new_skill: int = clampi(old + int(round(amount)), 1, MAX_SKILL)
	_learned[id] = new_skill
	if new_skill != old:
		changed.emit()
		Events.profession_skill_changed.emit(id, new_skill, old)
		var old_rank: Dictionary = get_rank_for_skill(old)
		var new_rank: Dictionary = get_rank_for_skill(new_skill)
		if int(old_rank.get("id", 1)) != int(new_rank.get("id", 1)):
			Events.notice.emit("%s: новый ранг — %s (%d)" % [
				get_profession_name(id), String(new_rank.get("name", "")), new_skill
			])
	return new_skill


## Уровень навыка для ЛЮБОЙ профессии: у основных — из ProfessionDB,
## у добывающих и особых — из обычных навыков игрока (SkillDB).
func get_skill_from_skills(profession_id, skills) -> int:
	var id: String = String(profession_id)
	if is_main_profession(id):
		return get_skill(id)
	if skills == null:
		return 0
	if SkillDB != null and not SkillDB.get_skill(id).is_empty():
		return int(skills.get_level(StringName(id)))
	return 0


# ---------------------------------------------------------------- Мастера-наставники

## npc_id жителя, который обучает этой профессии (пусто — не обучает никто).
func get_trainer_of(profession_id) -> String:
	return String(get_profession(profession_id).get("trainer", ""))


func get_trainer_name(profession_id) -> String:
	return String(get_profession(profession_id).get("trainer_name", ""))


## Какие основные профессии может обучить этот житель (по npc_id или по имени).
func professions_for_trainer(npc_id: String, display_name: String = "") -> Array[String]:
	var result: Array[String] = []
	for id in get_craft_ids():
		var tr_id: String = get_trainer_of(id)
		var tr_name: String = get_trainer_name(id)
		if tr_id == "":
			continue
		if tr_id == npc_id or (display_name != "" and tr_name == display_name):
			result.append(id)
	return result


# ---------------------------------------------------------------- Совместимость со старым

func get_stage_of(_profession_id) -> String:
	return ""


func get_stages() -> Array:
	return []


func get_stage_name(stage_id: String) -> String:
	return stage_id


func get_recommended_skill(profession_id) -> StringName:
	return StringName(String(get_profession(profession_id).get("trains", profession_id)))


func is_unlocked(profession_id, _skills = null) -> bool:
	return is_learned(profession_id)


func get_lock_reason(profession_id, _skills = null) -> String:
	return get_learn_reason(profession_id)


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	return {"learned": _learned.duplicate(true)}


func load_save_data(data: Dictionary) -> void:
	_learned.clear()
	var saved: Dictionary = data.get("learned", {})
	for key in saved.keys():
		var id: String = String(key)
		if not is_main_profession(id) or not has_profession_data(id):
			continue
		_learned[id] = clampi(int(saved[key]), 1, MAX_SKILL)
	# Старые сохранения знали 1–2 ремесла — остальные добавляем с навыком 1.
	_learn_all_crafts()
	changed.emit()


## Сброс к началу игры: все ремёсла известны, навык 1.
func reset() -> void:
	_learned.clear()
	_learn_all_crafts()
	changed.emit()
