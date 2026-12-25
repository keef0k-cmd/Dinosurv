extends Node
## RecipeDB — читает рецепты из res://data/recipes/recipes_data.gd,
## проверяет доступность и выполняет крафт с учётом качества.

var _recipes: Array = []
var _by_id: Dictionary = {}


func _ready() -> void:
	_load_recipes()


func _load_recipes() -> void:
	var path: String = "res://data/recipes/recipes_data.gd"
	if not ResourceLoader.exists(path):
		push_error("RecipeDB: не найден файл данных: " + path)
		return
	var scr = load(path)
	if scr == null:
		push_error("RecipeDB: не удалось загрузить: " + path)
		return
	var data_obj = scr.new()
	if data_obj == null or not data_obj.has_method("get_recipes"):
		push_error("RecipeDB: в файле данных нет метода get_recipes()")
		return
	var loaded: Array = data_obj.call("get_recipes")
	_recipes.clear()
	_by_id.clear()

	for raw in loaded:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var r: Dictionary = (raw as Dictionary).duplicate(true)
		var id_str: String = String(r.get("id", ""))
		if id_str == "":
			push_warning("RecipeDB: рецепт без id пропущен")
			continue
		var rid: StringName = StringName(id_str)
		r["id"] = rid
		r["name"] = String(r.get("name", id_str))
		r["station"] = String(r.get("station", "hand"))

		var out_raw: Dictionary = r.get("output", {})
		var out_item_str: String = String(out_raw.get("item", ""))
		if out_item_str == "":
			push_warning("RecipeDB: у рецепта %s нет output.item" % id_str)
			continue
		r["output"] = {
			"item": StringName(out_item_str),
			"count": int(out_raw.get("count", 1)),
		}

		var norm_inputs: Dictionary = {}
		var inputs_raw: Dictionary = r.get("inputs", {})
		for key in inputs_raw.keys():
			norm_inputs[StringName(String(key))] = int(inputs_raw[key])
		r["inputs"] = norm_inputs

		var norm_skills: Dictionary = {}
		var skills_raw: Dictionary = r.get("requires_skills", {})
		for key in skills_raw.keys():
			norm_skills[String(String(key))] = int(skills_raw[key])
		r["requires_skills"] = norm_skills

		var tool_raw: Dictionary = r.get("requires_tool", {})
		if not tool_raw.is_empty() and String(tool_raw.get("class", "")) != "":
			r["requires_tool"] = {
				"class": StringName(String(tool_raw.get("class", ""))),
				"tier": int(tool_raw.get("tier", 1)),
			}
		else:
			r["requires_tool"] = {}

		var norm_xp: Dictionary = {}
		var xp_raw: Dictionary = r.get("xp", {})
		for key in xp_raw.keys():
			norm_xp[String(String(key))] = float(xp_raw[key])
		r["xp"] = norm_xp

		r["work_steps"] = maxi(1, int(r.get("work_steps", 3)))
		r["difficulty"] = maxf(0.1, float(r.get("difficulty", 1.0)))
		# Эпоха рецепта: до неё рецепт закрыт, а сама эпоха повышает сложность крафта.
		r["era"] = String(r.get("era", "stone_age"))

		_recipes.append(r)
		_by_id[rid] = r

	print("RecipeDB: загружено рецептов: %d" % _recipes.size())


func get_all() -> Array:
	return _recipes


func get_recipe(recipe_id: StringName) -> Dictionary:
	return _by_id.get(recipe_id, {})


func get_work_steps(recipe_id: StringName) -> int:
	return maxi(1, int(get_recipe(recipe_id).get("work_steps", 3)))


## Сложность рецепта «в чистом виде» — без поправки на эпоху.
func get_base_difficulty(recipe_id: StringName) -> float:
	return maxf(0.1, float(get_recipe(recipe_id).get("difficulty", 1.0)))


## Сложность работы: базовая сложность рецепта × множитель текущей эпохи.
## Чем позже эпоха, тем быстрее движется ползунок в мини-игре и тем труднее ковка.
func get_work_difficulty(recipe_id: StringName) -> float:
	var epoch_mult: float = 1.0
	if EpochManager != null:
		epoch_mult = EpochManager.get_craft_difficulty()
	return maxf(0.1, get_base_difficulty(recipe_id) * epoch_mult)


func get_era(recipe_id: StringName) -> String:
	return String(get_recipe(recipe_id).get("era", "stone_age"))


func get_era_name(recipe_id: StringName) -> String:
	if EpochManager != null:
		return EpochManager.get_epoch_name_by_id(get_era(recipe_id))
	return get_era(recipe_id)


func is_era_open(recipe_id: StringName) -> bool:
	if EpochManager == null:
		return true
	return EpochManager.is_epoch_reached(get_era(recipe_id))


func get_station_name(station: String) -> String:
	match station:
		"hand":
			return "Руки"
		"campfire":
			return "Костёр"
		"workbench":
			return "Верстак"
		"sawmill":
			return "Пилорама"
		"furnace":
			return "Печь"
	return station
## Возвращает пустую строку, если рецепт доступен, иначе причину.
func get_block_reason(recipe_id: StringName, inventory, skills, station: String = "hand") -> String:
	var r: Dictionary = get_recipe(recipe_id)
	if r.is_empty():
		return "Рецепт не найден"

	if not is_era_open(recipe_id):
		return "Нужна эпоха: %s" % get_era_name(recipe_id)

	if String(r["station"]) != "hand" and String(r["station"]) != station:
		return "Нужна станция: %s" % get_station_name(String(r["station"]))

	for skill_key in r["requires_skills"].keys():
		var need: int = int(r["requires_skills"][skill_key])
		var have: int = 0
		if skills != null:
			have = skills.get_level(StringName(String(skill_key)))
		if have < need:
			return "Нужен навык: %s (ур. %d)" % [SkillDB.get_skill_name(skill_key), need]

	var tool_req: Dictionary = r["requires_tool"]
	if not tool_req.is_empty():
		var cls: StringName = tool_req["class"]
		var tier: int = int(tool_req["tier"])
		if inventory == null or not inventory.has_tool(cls, tier):
			return "Нужен инструмент: %s (ур. %d)" % [ItemDB.get_tool_class_name(cls), tier]

	for item_id in r["inputs"].keys():
		var need_count: int = int(r["inputs"][item_id])
		var have_count: int = 0
		if inventory != null:
			have_count = inventory.get_count(item_id)
		if have_count < need_count:
			return "Не хватает: %s (%d/%d)" % [
				ItemDB.get_item_name(item_id), have_count, need_count
			]

	return ""


func can_craft(recipe_id: StringName, inventory, skills, station: String = "hand") -> bool:
	return get_block_reason(recipe_id, inventory, skills, station) == ""


## Крафт с заданным качеством (0–100). Качество влияет на прочность инструментов.
func craft_with_quality(
	recipe_id: StringName,
	inventory,
	skills,
	station: String = "hand",
	quality: int = 50
) -> bool:
	var reason: String = get_block_reason(recipe_id, inventory, skills, station)
	if reason != "":
		Events.action_failed.emit(reason)
		return false
	if inventory == null:
		return false

	var r: Dictionary = get_recipe(recipe_id)
	var out: Dictionary = r["output"]
	var out_item: StringName = out["item"]
	var out_count: int = int(out["count"])
	var q: int = clampi(quality, 0, 100)

	var data: Dictionary = {}
	if ItemDB.is_tool(out_item):
		var max_dur: int = ItemDB.get_max_durability(out_item)
		data["quality"] = q
		data["durability"] = maxi(1, int(round(float(max_dur) * (0.6 + 0.4 * float(q) / 100.0))))

	if not inventory.add_item(out_item, out_count, data):
		Events.action_failed.emit("Инвентарь полон")
		return false

	for item_id in r["inputs"].keys():
		inventory.remove_item(item_id, int(r["inputs"][item_id]))

	if skills != null:
		var bonus: float = 1.0 + skills.get_modifier_total("craft_xp_bonus")
		var quality_mult: float = 0.75 + 0.5 * float(q) / 100.0
		for skill_key in r["xp"].keys():
			skills.add_xp(
				StringName(String(skill_key)),
				float(r["xp"][skill_key]) * bonus * quality_mult
			)
		# Каждая новая вещь — маленькое открытие: растёт «Исследование».
		# В поздних эпохах сложнее, поэтому и опыта за открытие больше.
		var era_index: int = 0
		if EpochManager != null:
			era_index = maxi(0, EpochManager.get_epoch_index(get_era(recipe_id)))
		skills.add_xp(&"research", 1.5 + 1.0 * float(era_index))

	Events.recipe_crafted.emit(recipe_id, out_count)
	return true


## Упрощённый крафт для будущих систем (жители, станции) — качество среднее.
func craft(recipe_id: StringName, inventory, skills, station: String = "hand") -> bool:
	return craft_with_quality(recipe_id, inventory, skills, station, 60)
