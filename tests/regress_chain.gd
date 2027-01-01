extends Node

var _ok: int = 0
var _fail: int = 0
var _fail_names: Array[String] = []
var _ladder_breaks: Array[String] = []


func _ready() -> void:
	_check_counters()
	_check_outputs()
	_check_inputs()
	_check_stations()
	_check_professions()
	_check_prof_skill()
	_check_prof_ladder()
	_check_requires_skills()
	_check_requires_tool()
	_check_xp_relief()
	_check_craft_professions()
	_print_info()
	_finish()


func _expect(name: String, cond: bool) -> void:
	if cond:
		_ok += 1
	else:
		_fail += 1
		_fail_names.append(name)
		print("FAIL: " + name)


func _first5(list: Array[String]) -> String:
	var out: Array[String] = []
	for i in range(mini(5, list.size())):
		out.append(list[i])
	return ", ".join(out)


func _report(label: String, bad: Array[String]) -> void:
	if not bad.is_empty():
		print("CHAIN_BAD: %s count=%d [%s]" % [label, bad.size(), _first5(bad)])


func _check_counters() -> void:
	var items: int = ItemDB.get_all_ids().size()
	var recipes: int = RecipeDB.get_all().size()
	var professions: int = ProfessionDB.get_all_ids().size()
	print("CHAIN_INFO: counters items=%d recipes=%d professions=%d" % [items, recipes, professions])
	_expect("chain_counters", items == 154 and recipes == 132 and professions == 17)


func _check_outputs() -> void:
	var bad: Array[String] = []
	var total: int = 0
	for raw in RecipeDB.get_all():
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		total += 1
		var r: Dictionary = raw as Dictionary
		var rid: String = String(r.get("id", ""))
		var out: Dictionary = r.get("output", {})
		var item_id: StringName = out.get("item", &"")
		if not ItemDB.has_item(item_id):
			bad.append("%s:%s" % [rid, String(item_id)])
	_report("outputs", bad)
	_expect("chain_outputs", bad.is_empty() and total == RecipeDB.get_all().size())


func _check_inputs() -> void:
	var bad: Array[String] = []
	for raw in RecipeDB.get_all():
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var r: Dictionary = raw as Dictionary
		var rid: String = String(r.get("id", ""))
		var inputs: Dictionary = r.get("inputs", {})
		for key in inputs.keys():
			var iid: String = String(key)
			if not ItemDB.has_item(StringName(iid)):
				bad.append("%s:%s" % [rid, iid])
	_report("inputs", bad)
	_expect("chain_inputs", bad.is_empty())


func _check_stations() -> void:
	var bad: Array[String] = []
	var seen: Dictionary = {}
	for raw in RecipeDB.get_all():
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var r: Dictionary = raw as Dictionary
		var rid: String = String(r.get("id", ""))
		var st: String = String(r.get("station", "hand"))
		seen[st] = true
		if RecipeDB.get_station_name(st) == st:
			bad.append("%s:%s" % [rid, st])
	_report("stations", bad)
	var names: Array[String] = []
	for key in seen.keys():
		names.append(String(key))
	names.sort()
	print("CHAIN_INFO: stations_used=%d [%s]" % [names.size(), ", ".join(names)])
	_expect("chain_stations", bad.is_empty())


func _check_professions() -> void:
	var ids: Array = ProfessionDB.get_all_ids()
	var bad: Array[String] = []
	for raw in RecipeDB.get_all():
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var r: Dictionary = raw as Dictionary
		var rid: String = String(r.get("id", ""))
		var prof: String = String(r.get("profession", ""))
		if prof != "" and not ids.has(prof):
			bad.append("%s:%s" % [rid, prof])
	_report("professions", bad)
	_expect("chain_professions", bad.is_empty())


func _check_prof_skill() -> void:
	var bad: Array[String] = []
	for raw in RecipeDB.get_all():
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var r: Dictionary = raw as Dictionary
		var rid: String = String(r.get("id", ""))
		var need: int = int(r.get("prof_skill", 0))
		if need > ProfessionDB.MAX_SKILL:
			bad.append("%s:%d" % [rid, need])
	_report("prof_skill", bad)
	_expect("chain_prof_skill", bad.is_empty())


func _check_prof_ladder() -> void:
	var by_prof: Dictionary = {}
	for raw in RecipeDB.get_all():
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var r: Dictionary = raw as Dictionary
		var prof: String = String(r.get("profession", ""))
		if prof == "":
			continue
		var ps: int = int(r.get("prof_skill", 0))
		if not by_prof.has(prof):
			by_prof[prof] = []
		(by_prof[prof] as Array).append(ps)
	var breaks: Array[String] = []
	for key in by_prof.keys():
		var prof: String = String(key)
		var arr: Array = by_prof[key] as Array
		arr.sort()
		var prev: int = int(arr[0])
		for v in arr:
			var cur: int = int(v)
			if cur - prev > 50:
				breaks.append("%s %d->%d" % [prof, prev, cur])
			if cur > prev:
				prev = cur
	_ladder_breaks = breaks
	_report("prof_ladder", breaks)
	_expect("chain_prof_ladder", breaks.is_empty())


func _check_requires_skills() -> void:
	var skill_ids: Array = SkillDB.get_all_ids()
	var bad: Array[String] = []
	for raw in RecipeDB.get_all():
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var r: Dictionary = raw as Dictionary
		var rid: String = String(r.get("id", ""))
		var skills: Dictionary = r.get("requires_skills", {})
		for key in skills.keys():
			var sid: String = String(key)
			var need: int = int(skills[key])
			if not skill_ids.has(sid) or need > 300:
				bad.append("%s:%s=%d" % [rid, sid, need])
	_report("requires_skills", bad)
	_expect("chain_requires_skills", bad.is_empty())


func _check_requires_tool() -> void:
	var covered: Dictionary = {}
	for iid in ItemDB.get_all_ids():
		covered[ItemDB.get_tool_class(StringName(String(iid)))] = true
	var bad: Array[String] = []
	var with_tool: int = 0
	for raw in RecipeDB.get_all():
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var r: Dictionary = raw as Dictionary
		var rid: String = String(r.get("id", ""))
		var tool: Dictionary = r.get("requires_tool", {})
		if tool.is_empty():
			continue
		with_tool += 1
		var cls: StringName = tool.get("class", &"")
		var tier: int = int(tool.get("tier", 0))
		if cls == &"" or not covered.has(cls) or tier < 1:
			bad.append("%s:%s:%d" % [rid, String(cls), tier])
	_report("requires_tool", bad)
	print("CHAIN_INFO: recipes_with_tool=%d tool_classes=%d" % [with_tool, covered.size()])
	_expect("chain_requires_tool", bad.is_empty())


func _check_xp_relief() -> void:
	var prof_ids: Array = ProfessionDB.get_all_ids()
	var skill_ids: Array = SkillDB.get_all_ids()
	var bad: Array[String] = []
	var not_prof: Dictionary = {}
	for raw in RecipeDB.get_all():
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var r: Dictionary = raw as Dictionary
		var rid: String = String(r.get("id", ""))
		var xp: Dictionary = r.get("xp", {})
		for key in xp.keys():
			var kid: String = String(key)
			if not prof_ids.has(kid) and not skill_ids.has(kid):
				bad.append("%s:%s" % [rid, kid])
			if not prof_ids.has(kid):
				not_prof[kid] = true
	_report("xp_relief", bad)
	var rest: Array[String] = []
	for key in not_prof.keys():
		rest.append(String(key))
	rest.sort()
	print("CHAIN_INFO: xp_keys_outside_professions=%d [%s]" % [rest.size(), ", ".join(rest)])
	_expect("chain_xp_relief", bad.is_empty())


func _check_craft_professions() -> void:
	var bad: Array[String] = []
	for raw_id in ProfessionDB.get_all_ids():
		var pid: String = String(raw_id)
		if ProfessionDB.get_category(pid) != "craft":
			continue
		if RecipeDB.get_by_profession(pid).size() == 0:
			bad.append(pid)
	_report("craft_professions", bad)
	_expect("chain_craft_professions", bad.is_empty())


func _print_info() -> void:
	var produced: Dictionary = {}
	var consumed: Dictionary = {}
	var max_skill: Dictionary = {}
	var no_prof: int = 0
	for raw in RecipeDB.get_all():
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var r: Dictionary = raw as Dictionary
		var out: Dictionary = r.get("output", {})
		produced[String(out.get("item", ""))] = true
		var inputs: Dictionary = r.get("inputs", {})
		for key in inputs.keys():
			consumed[String(key)] = true
		var prof: String = String(r.get("profession", ""))
		if prof == "":
			no_prof += 1
			continue
		var ps: int = int(r.get("prof_skill", 0))
		if not max_skill.has(prof):
			max_skill[prof] = ps
		elif ps > int(max_skill[prof]):
			max_skill[prof] = ps
	var dead: Array[String] = []
	for raw_id in ItemDB.get_all_ids():
		var id: String = String(raw_id)
		if not produced.has(id) and not consumed.has(id):
			dead.append(id)
	dead.sort()
	print("CHAIN_INFO: dead_ends=%d [%s]" % [dead.size(), ", ".join(dead)])
	print("CHAIN_INFO: no_profession_recipes=%d" % no_prof)
	var zero: Array[String] = []
	for raw_id in ProfessionDB.get_all_ids():
		var pid: String = String(raw_id)
		var per: float = float(ProfessionDB.get_profession(pid).get("per_level", 0.0))
		if is_zero_approx(per):
			zero.append(pid)
	zero.sort()
	print("CHAIN_INFO: zero_growth_professions=%d [%s]" % [zero.size(), ", ".join(zero)])
	var keys: Array[String] = []
	for key in max_skill.keys():
		keys.append(String(key))
	keys.sort()
	for pid in keys:
		print("CHAIN_INFO: max_prof_skill=%s:%d" % [pid, int(max_skill[pid])])
	print("CHAIN_INFO: prof_ladder_breaks=%d [%s]" % [_ladder_breaks.size(), ", ".join(_ladder_breaks)])


func _finish() -> void:
	var total: int = _ok + _fail
	print("CHAIN: asserts=%d" % total)
	if _fail == 0:
		print("RESULT: %d/%d PASS" % [total, total])
		get_tree().quit(0)
	else:
		print("RESULT: %d/%d FAIL" % [_ok, total])
		print("FAILED: " + ", ".join(_fail_names))
		get_tree().quit(1)
