extends Node
## RecipeDB — читает рецепты из res://data/recipes/recipes_data.gd,
## проверяет доступность и выполняет крафт с учётом качества.
##
## Профессии: у рецепта может быть поле "profession" (id из professions_data.gd)
## и "prof_skill" — какой навык профессии нужен (как «требует 150 кузнечного дела»).
## Если профессия у рецепта есть, а игрок её не изучил — рецепт закрыт.
## За созданный предмет навык профессии растёт (поле "prof_xp", иначе per_level у профессии).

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
		# Профессия и требуемый навык профессии (0 — без требований).
		r["profession"] = String(r.get("profession", ""))
		r["prof_skill"] = maxi(0, int(r.get("prof_skill", 0)))
		r["prof_xp"] = maxf(0.0, float(r.get("prof_xp", 0.0)))

		_recipes.append(r)
		_by_id[rid] = r

	print("RecipeDB: загружено рецептов: %d" % _recipes.size())


func get_all() -> Array:
	return _recipes


func get_recipe(recipe_id: StringName) -> Dictionary:
	return _by_id.get(recipe_id, {})


## Рецепты одной профессии (пусто — все).
func get_by_profession(profession_id: String) -> Array:
	var result: Array = []
	if profession_id == "":
		return _recipes
	for r in _recipes:
		if String(r.get("profession", "")) == profession_id:
			result.append(r)
	return result


func get_work_steps(recipe_id: StringName) -> int:
	return maxi(1, int(get_recipe(recipe_id).get("work_steps", 3)))


## Сложность рецепта «в чистом виде» — без поправки на эпоху.
func get_base_difficulty(recipe_id: StringName) -> float:
	return maxf(0.1, float(get_recipe(recipe_id).get("difficulty", 1.0)))


## Сложность работы: базовая сложность рецепта × множитель текущей эпохи.
## Чем позже эпоха, тем быстрее движется ползунок в мини-игре и тем труднее ковка.
## station_pos — где стоит станция: рядом с работающим водяным колесом ковать легче.
func get_work_difficulty(recipe_id: StringName, station_pos: Variant = null) -> float:
	var epoch_mult: float = 1.0
	if EpochManager != null:
		epoch_mult = EpochManager.get_craft_difficulty()
	var power_mult: float = get_power_factor(station_pos)
	return maxf(0.1, get_base_difficulty(recipe_id) * epoch_mult * power_mult)


## Привод от водяного колеса: 1.0 — привода нет, иначе множитель сложности < 1.
## Колесо должно быть работающим (в воде) и стоять не дальше power_radius.
func get_power_factor(station_pos: Variant = null) -> float:
	if station_pos == null:
		return 1.0
	var tree: SceneTree = null
	if Engine.get_main_loop() is SceneTree:
		tree = Engine.get_main_loop() as SceneTree
	if tree == null:
		return 1.0
	var best: float = 1.0
	for node in tree.get_nodes_in_group("water_wheel"):
		if not (node is Node3D) or not is_instance_valid(node):
			continue
		var wheel: Node3D = node as Node3D
		if wheel.has_method("is_powered") and not bool(wheel.call("is_powered")):
			continue
		var radius: float = 12.0
		if wheel.get("power_radius") != null:
			radius = float(wheel.get("power_radius"))
		if wheel.global_position.distance_to(station_pos as Vector3) > radius:
			continue
		var factor: float = 0.78
		if wheel.get("power_craft_factor") != null:
			factor = float(wheel.get("power_craft_factor"))
		best = minf(best, factor)
	return best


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


func get_profession(recipe_id: StringName) -> String:
	return String(get_recipe(recipe_id).get("profession", ""))


func get_required_prof_skill(recipe_id: StringName) -> int:
	return int(get_recipe(recipe_id).get("prof_skill", 0))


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
		"anvil":
			return "Наковальня"
		"workshop":
			return "Мастерская"
		"loom":
			return "Ткацкий станок"
		"tanning_rack":
			return "Кожевенная рама"
		"kitchen":
			return "Походный очаг"
		"alchemy_table":
			return "Стол травника"
		"jewel_bench":
			return "Ювелирный верстак"
		"smelter":
			return "Плавильня"
	return station


## Возвращает пустую строку, если рецепт доступен, иначе причину.
func get_block_reason(recipe_id: StringName, inventory, skills, station: String = "hand") -> String:
	var r: Dictionary = get_recipe(recipe_id)
	if r.is_empty():
		return "Рецепт не найден"

	if not is_era_open(recipe_id):
		return "Нужна эпоха: %s" % get_era_name(recipe_id)

	# Профессия: сначала надо выучиться у мастера, потом набрать навык.
	var prof_id: String = String(r.get("profession", ""))
	if prof_id != "" and ProfessionDB != null:
		if ProfessionDB.is_main_profession(prof_id) and not ProfessionDB.is_learned(prof_id):
			return "Нужна профессия: %s (найдите мастера)" % ProfessionDB.get_profession_name(prof_id)
		var need_skill: int = int(r.get("prof_skill", 0))
		if need_skill > 0:
			var have_skill: int = ProfessionDB.get_skill_from_skills(prof_id, skills)
			if have_skill < need_skill:
				return "Нужен навык: %s %d (есть %d)" % [
					ProfessionDB.get_profession_name(prof_id), need_skill, have_skill
				]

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


## Профессия рецепта изучена у игрока (или рецепт без профессии).
func is_profession_ok(recipe_id: StringName, skills = null) -> bool:
	var prof_id: String = String(get_recipe(recipe_id).get("profession", ""))
	if prof_id == "" or ProfessionDB == null:
		return true
	if ProfessionDB.is_main_profession(prof_id) and not ProfessionDB.is_learned(prof_id):
		return false
	var need_skill: int = int(get_recipe(recipe_id).get("prof_skill", 0))
	if need_skill > 0 and ProfessionDB.get_skill_from_skills(prof_id, skills) < need_skill:
		return false
	return true


## Сколько навыка профессии даст один созданный предмет этого рецепта.
func get_prof_xp(recipe_id: StringName) -> float:
	var r: Dictionary = get_recipe(recipe_id)
	var prof_id: String = String(r.get("profession", ""))
	if prof_id == "" or ProfessionDB == null:
		return 0.0
	var explicit: float = float(r.get("prof_xp", 0.0))
	if explicit > 0.0:
		return explicit
	return float(ProfessionDB.get_profession(prof_id).get("per_level", 1.0))


## Сколько навыка растёт профессия: как у WoW — за «жёлтые» и «зелёные» рецепты
## (те, что ниже уровня профессии) навык растёт медленнее, за «оранжевые» — полный.
## Здесь: если требуемый навык рецепта сильно ниже текущего (на 50+), рост ×0.35.
func get_prof_gain(recipe_id: StringName, skills = null) -> float:
	var base: float = get_prof_xp(recipe_id)
	if base <= 0.0:
		return 0.0
	var r: Dictionary = get_recipe(recipe_id)
	var prof_id: String = String(r.get("profession", ""))
	var current: int = 0
	if ProfessionDB != null:
		current = ProfessionDB.get_skill_from_skills(prof_id, skills)
	var need_skill: int = int(r.get("prof_skill", 0))
	var gap: int = current - need_skill
	if gap <= 0:
		return base
	if gap <= 25:
		return base * 0.75
	if gap <= 50:
		return base * 0.5
	return base * 0.25


## Крафт с заданным качеством (0–100). Качество влияет на прочность инструментов,
## а заодно растит навык профессии рецепта.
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

	# Навык профессии: растёт только у изученных основных профессий.
	var prof_id: String = String(r.get("profession", ""))
	if prof_id != "" and ProfessionDB != null and ProfessionDB.grows_from_craft(prof_id):
		var gain: float = get_prof_gain(recipe_id, skills) * (0.8 + 0.4 * float(q) / 100.0)
		ProfessionDB.add_skill(prof_id, gain)

	Events.recipe_crafted.emit(recipe_id, out_count)
	return true


## Упрощённый крафт для будущих систем (жители, станции) — качество среднее.
func craft(recipe_id: StringName, inventory, skills, station: String = "hand") -> bool:
	return craft_with_quality(recipe_id, inventory, skills, station, 60)
