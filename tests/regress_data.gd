extends Node

const BuildData = preload("res://data/build/build_data.gd")

var _ok: int = 0
var _fail: int = 0
var _fail_names: Array[String] = []


func _ready() -> void:
	_check_counters()
	_check_skinning()
	_check_scenes()
	_finish()


func _expect(name: String, cond: bool) -> void:
	if cond:
		_ok += 1
	else:
		_fail += 1
		_fail_names.append(name)
		print("FAIL: " + name)


func _check_counters() -> void:
	var start_fail: int = _fail
	_expect("counter_item_db", ItemDB.get_all_ids().size() == 143)
	_expect("counter_recipe_db", RecipeDB.get_all().size() == 128)
	_expect("counter_profession_db", ProfessionDB.get_all_ids().size() == 17)
	_expect("counter_skill_db", SkillDB.get_all_ids().size() == 13)
	_expect("counter_creature_db", CreatureDB.get_all_ids().size() == 9)
	_expect("counter_npc_db", NpcDB.get_all_ids().size() == 16)
	_expect("counter_villages_db", VillagesDB.get_all_ids().size() == 6)
	_expect("counter_races_db", RacesDB.get_all_ids().size() == 6)
	_expect("counter_quest_manager", QuestManager.get_all_quests().size() == 39)
	_expect("counter_epoch_manager", EpochManager.get_epoch_count() == 4)
	_expect("counter_build_data", BuildData.ID_ORDER.size() == 20)
	print("REG91: counters_ok=%s" % ("true" if _fail == start_fail else "false"))


func _check_skinning() -> void:
	var skin_ok: int = _ok
	var skin_fail: int = _fail
	_expect("skinning_profession_exists", ProfessionDB.has_profession_data(&"skinning"))
	_expect("skinning_category_gathering", ProfessionDB.get_category(&"skinning") == "gathering")
	_expect("skinning_skill_exists", SkillDB.get_all_ids().has("skinning"))
	_expect("skinning_knife_exists", ItemDB.has_item(&"skinning_knife"))
	_expect("skinning_knife_class", ItemDB.get_tool_class(&"skinning_knife") == &"knife")
	_expect("stone_knife_class", ItemDB.has_item(&"stone_knife") and ItemDB.get_tool_class(&"stone_knife") == &"knife")
	_expect("bone_knife_class", ItemDB.has_item(&"bone_knife") and ItemDB.get_tool_class(&"bone_knife") == &"knife")
	_expect("leather_scraper_class", ItemDB.has_item(&"leather_scraper") and ItemDB.get_tool_class(&"leather_scraper") == &"knife")
	var recipe_hit: bool = false
	for raw in RecipeDB.get_all():
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var rid: String = String((raw as Dictionary).get("id", ""))
		if rid == "skinning_knife":
			recipe_hit = true
			break
	_expect("skinning_knife_recipe", recipe_hit)
	var skin_ok_count: int = _ok - skin_ok
	var skin_total: int = skin_ok_count + (_fail - skin_fail)
	print("REG91: skinning_ok=%s (%d/%d)" % ["true" if _fail == skin_fail else "false", skin_ok_count, skin_total])


func _collect_scenes(dir_path: String, out: Array[String]) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while entry != "":
		if entry != "." and entry != "..":
			var full: String = dir_path.path_join(entry)
			if dir.current_is_dir():
				if entry != ".godot" and entry != "tests" and entry != "docs":
					_collect_scenes(full, out)
			elif entry.get_extension() == "tscn":
				out.append(full)
		entry = dir.get_next()
	dir.list_dir_end()


func _check_scenes() -> void:
	var scenes: Array[String] = []
	_collect_scenes("res://", scenes)
	scenes.sort()
	print("REG91: scenes=%d" % scenes.size())
	for path in scenes:
		var loaded = load(path)
		_expect("scene_load:" + path, loaded != null)


func _finish() -> void:
	var total: int = _ok + _fail
	if _fail == 0:
		print("RESULT: %d/%d PASS" % [total, total])
		get_tree().quit(0)
	else:
		print("RESULT: %d/%d FAIL" % [_ok, total])
		print("FAILED: " + ", ".join(_fail_names))
		get_tree().quit(1)
