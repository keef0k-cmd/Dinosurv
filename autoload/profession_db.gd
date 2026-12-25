extends Node
## ProfessionDB — читает res://data/professions/professions_data.gd.
##
## Отвечает на вопросы о ремёслах и эпохах:
##   какие ремёсла есть, к какой эпохе относятся, открыто ли ремесло
##   для текущего набора навыков.

var _professions: Dictionary = {}
var _stages: Array = []


func _ready() -> void:
	_load()


func _load() -> void:
	var path: String = "res://data/professions/professions_data.gd"
	if not ResourceLoader.exists(path):
		push_error("ProfessionDB: не найден файл данных: " + path)
		return
	var scr = load(path)
	if scr == null:
		push_error("ProfessionDB: не удалось загрузить: " + path)
		return
	var data_obj = scr.new()
	if data_obj == null:
		push_error("ProfessionDB: пустой файл данных")
		return
	if data_obj.has_method("get_professions"):
		_professions = data_obj.call("get_professions")
	if data_obj.has_method("get_stages"):
		_stages = data_obj.call("get_stages")
	print("ProfessionDB: загружено ремёсел: %d" % _professions.size())


func get_all_ids() -> Array:
	return _professions.keys()


func get_profession(profession_id) -> Dictionary:
	return _professions.get(String(profession_id), {})


func get_profession_name(profession_id) -> String:
	var p: Dictionary = get_profession(profession_id)
	return String(p.get("name", String(profession_id)))


func get_stage_of(profession_id) -> String:
	return String(get_profession(profession_id).get("stage", "stone_age"))


func get_stages() -> Array:
	return _stages


func get_stage_name(stage_id: String) -> String:
	for s in _stages:
		if String(s.get("id", "")) == stage_id:
			return String(s.get("name", stage_id))
	return stage_id


func get_recommended_skill(profession_id) -> StringName:
	return StringName(String(get_profession(profession_id).get("trains", "crafting")))


## Открыто ли ремесло при текущих навыках. skills — SkillComponent или null.
func is_unlocked(profession_id, skills) -> bool:
	var req: Dictionary = get_profession(profession_id).get("requires", {})
	if req.is_empty():
		return true
	if skills == null:
		return false
	for skill_key in req.keys():
		var need: int = int(req[skill_key])
		if skills.get_level(StringName(String(skill_key))) < need:
			return false
	return true


## Чего не хватает до открытия, человеческим языком. Пусто — ремесло открыто.
func get_lock_reason(profession_id, skills) -> String:
	var req: Dictionary = get_profession(profession_id).get("requires", {})
	var missing: Array[String] = []
	for skill_key in req.keys():
		var need: int = int(req[skill_key])
		var have: int = 0
		if skills != null:
			have = skills.get_level(StringName(String(skill_key)))
		if have < need:
			missing.append("%s ур. %d (есть %d)" % [SkillDB.get_skill_name(skill_key), need, have])
	if missing.is_empty():
		return ""
	return "Нужно: " + ", ".join(missing)
