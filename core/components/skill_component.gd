class_name SkillComponent
extends Node
## Компонент навыков. Вешается на игрока, позже — на жителей.
## Хранит опыт и уровни, считает суммарные бонусы.

signal changed

var _xp: Dictionary = {}
var _levels: Dictionary = {}


func _ready() -> void:
	_ensure_entries()


func _ensure_entries() -> void:
	for id in SkillDB.get_all_ids():
		var key: String = String(id)
		if not _xp.has(key):
			_xp[key] = 0.0
		if not _levels.has(key):
			_levels[key] = 0


func add_xp(skill_id: StringName, amount: float) -> void:
	if amount <= 0.0:
		return
	var key: String = String(skill_id)
	if SkillDB.get_skill(key).is_empty():
		push_warning("SkillComponent: неизвестный навык " + key)
		return

	_xp[key] = float(_xp.get(key, 0.0)) + amount
	Events.skill_xp_gained.emit(StringName(key), amount)

	var max_level: int = SkillDB.get_max_level(key)
	var level: int = int(_levels.get(key, 0))
	while level < max_level and float(_xp[key]) >= SkillDB.total_xp_for_level(key, level + 1):
		level += 1
		_levels[key] = level
		Events.skill_level_changed.emit(StringName(key), level)

	changed.emit()


func get_level(skill_id) -> int:
	return int(_levels.get(String(skill_id), 0))


func get_xp(skill_id) -> float:
	return float(_xp.get(String(skill_id), 0.0))


## Суммарный бонус по всем навыкам для указанного ключа эффекта.
func get_modifier_total(modifier_key: String) -> float:
	var total: float = 0.0
	for id in _levels.keys():
		var lvl: int = int(_levels[id])
		if lvl <= 0:
			continue
		var eff: Dictionary = SkillDB.get_effect_per_level(id)
		total += float(eff.get(modifier_key, 0.0)) * float(lvl)
	return total


func get_save_data() -> Dictionary:
	return {"xp": _xp.duplicate(true), "levels": _levels.duplicate(true)}


func load_save_data(data: Dictionary) -> void:
	var saved_xp: Dictionary = data.get("xp", {})
	for key in saved_xp.keys():
		if SkillDB.get_skill(String(key)).is_empty():
			continue
		_xp[String(key)] = float(saved_xp[key])
	var saved_levels: Dictionary = data.get("levels", {})
	for key in saved_levels.keys():
		if SkillDB.get_skill(String(key)).is_empty():
			continue
		_levels[String(key)] = int(saved_levels[key])
	changed.emit()
