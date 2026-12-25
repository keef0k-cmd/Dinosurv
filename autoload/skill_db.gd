extends Node
## SkillDB — читает res://data/skills/skills_data.gd.

var _skills: Dictionary = {}


func _ready() -> void:
	_load_skills()


func _load_skills() -> void:
	var path: String = "res://data/skills/skills_data.gd"
	if not ResourceLoader.exists(path):
		push_error("SkillDB: не найден файл данных: " + path)
		return
	var scr = load(path)
	if scr == null:
		push_error("SkillDB: не удалось загрузить: " + path)
		return
	var data_obj = scr.new()
	if data_obj == null or not data_obj.has_method("get_skills"):
		push_error("SkillDB: в файле данных нет метода get_skills()")
		return
	_skills = data_obj.call("get_skills")
	print("SkillDB: загружено навыков: %d" % _skills.size())


func get_skill(skill_id) -> Dictionary:
	return _skills.get(String(skill_id), {})


func get_skill_name(skill_id) -> String:
	var s: Dictionary = get_skill(skill_id)
	return String(s.get("name", String(skill_id)))


func get_max_level(skill_id) -> int:
	return int(get_skill(skill_id).get("max_level", 20))


func get_effect_per_level(skill_id) -> Dictionary:
	return get_skill(skill_id).get("effect_per_level", {})


func get_all_ids() -> Array:
	return _skills.keys()


## Сколько всего опыта нужно, чтобы достичь указанного уровня.
func total_xp_for_level(skill_id, level: int) -> float:
	if level <= 0:
		return 0.0
	var s: Dictionary = get_skill(skill_id)
	var base: float = float(s.get("base_xp", 10.0))
	var growth: float = float(s.get("xp_growth", 1.4))
	var total: float = 0.0
	var step: float = base
	for i in range(level):
		total += step
		step *= growth
	return total
