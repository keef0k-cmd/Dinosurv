extends Node
## QuestManager — задания (квесты) PROJECT: ORIGIN (автозагрузка).
##
## Читает res://data/quests/quests_data.gd. Следит за тем, что делает игрок
## (собирает, крафтит, говорит с жителями, доходит до места, убивает, торгует,
## строит), хранит, какие задания взяты и сданы, и выдаёт награды.
##
## Что даёт другим системам:
##   get_all_quests() / get_quest(id)            — данные задания;
##   get_active_quests() / get_completed_quests() — состояние;
##   available_for_npc(npc) / turnin_for_npc(npc) — что можно взять/сдать у жителя;
##   accept_quest(id) / complete_quest(id, npc)   — взять и сдать (вызывает диалог);
##   has_available_for(npc) / has_turnin_for(npc) — для значка «!» / «?» над головой;
##   get_tracker_lines()                          — строки для HUD (текущее задание);
##   get_objective_lines(id)                      — список условий с прогрессом для журнала (J).
##
## Сохранение: SaveManager сохраняет get_save_data() и восстанавливает load_save_data().

const DATA_PATH: String = "res://data/quests/quests_data.gd"

## Какие задания сейчас взяты (id в порядке взятия) и какие сданы (id в порядке сдачи).
var _active: Array[String] = []
var _completed: Array[String] = []
## Прогресс по условиям, которые не читаются из инвентаря напрямую:
## id задания → массив чисел (по одному на условие).
var _progress: Dictionary = {}
var _order_day: Dictionary = {}
## Все задания по порядку из файла и словарь по id.
var _quests: Array = []
var _by_id: Dictionary = {}
## Путь к сцене постройки → id предмета (чтобы отличать поставленные стены от ловушек).
var _scene_to_item: Dictionary = {}

var _reach_timer: float = 0.0
var _reach_targets: Array = []
var _reach_dirty: bool = true
var _cached_player: Node = null
var _cached_player_frame: int = -1
var _cached_village: Node = null
var _cached_village_ms: int = -1000
var _tracker_cache_lines: Array[String] = []
var _tracker_cache_max: int = -1
var _tracker_cache_valid: bool = false
var _ending: String = ""


func _ready() -> void:
	_load_quests()
	Events.recipe_crafted.connect(_on_recipe_crafted)
	Events.creature_killed.connect(_on_creature_killed)
	Events.npc_died.connect(_on_npc_died)
	Events.trade_completed.connect(_on_trade_completed)
	Events.building_placed.connect(_on_building_placed)
	Events.building_removed.connect(_on_building_removed)
	Events.npc_talked.connect(_on_npc_talked)
	Events.game_loaded.connect(_on_game_loaded)
	Events.player_slept.connect(_on_player_slept)
	Events.raid_ended.connect(_on_raid_ended)
	Events.siege_ended.connect(_on_siege_ended)
	Events.hut_extinguished.connect(_on_hut_extinguished)
	Events.colony_campfire_lit.connect(_on_colony_campfire_lit)
	Events.fire_taught.connect(_on_fire_taught)
	Events.quest_progress.connect(_invalidate_tracker_cache)
	Events.quest_accepted.connect(_invalidate_tracker_cache)
	Events.quest_completed.connect(_invalidate_tracker_cache)
	Events.inventory_changed.connect(_invalidate_tracker_cache)
	Events.skill_level_changed.connect(_invalidate_tracker_cache)
	Events.epoch_changed.connect(_invalidate_tracker_cache)
	Events.colony_stage_changed.connect(_invalidate_tracker_cache)
	Events.day_started.connect(_invalidate_tracker_cache)
	print("QuestManager: загружено заданий: %d" % _quests.size())


func _exit_tree() -> void:
	if Events.recipe_crafted.is_connected(_on_recipe_crafted):
		Events.recipe_crafted.disconnect(_on_recipe_crafted)
	if Events.creature_killed.is_connected(_on_creature_killed):
		Events.creature_killed.disconnect(_on_creature_killed)
	if Events.npc_died.is_connected(_on_npc_died):
		Events.npc_died.disconnect(_on_npc_died)
	if Events.trade_completed.is_connected(_on_trade_completed):
		Events.trade_completed.disconnect(_on_trade_completed)
	if Events.building_placed.is_connected(_on_building_placed):
		Events.building_placed.disconnect(_on_building_placed)
	if Events.building_removed.is_connected(_on_building_removed):
		Events.building_removed.disconnect(_on_building_removed)
	if Events.npc_talked.is_connected(_on_npc_talked):
		Events.npc_talked.disconnect(_on_npc_talked)
	if Events.game_loaded.is_connected(_on_game_loaded):
		Events.game_loaded.disconnect(_on_game_loaded)
	if Events.player_slept.is_connected(_on_player_slept):
		Events.player_slept.disconnect(_on_player_slept)
	if Events.raid_ended.is_connected(_on_raid_ended):
		Events.raid_ended.disconnect(_on_raid_ended)
	if Events.siege_ended.is_connected(_on_siege_ended):
		Events.siege_ended.disconnect(_on_siege_ended)
	if Events.hut_extinguished.is_connected(_on_hut_extinguished):
		Events.hut_extinguished.disconnect(_on_hut_extinguished)
	if Events.colony_campfire_lit.is_connected(_on_colony_campfire_lit):
		Events.colony_campfire_lit.disconnect(_on_colony_campfire_lit)
	if Events.fire_taught.is_connected(_on_fire_taught):
		Events.fire_taught.disconnect(_on_fire_taught)
	if Events.quest_progress.is_connected(_invalidate_tracker_cache):
		Events.quest_progress.disconnect(_invalidate_tracker_cache)
	if Events.quest_accepted.is_connected(_invalidate_tracker_cache):
		Events.quest_accepted.disconnect(_invalidate_tracker_cache)
	if Events.quest_completed.is_connected(_invalidate_tracker_cache):
		Events.quest_completed.disconnect(_invalidate_tracker_cache)
	if Events.inventory_changed.is_connected(_invalidate_tracker_cache):
		Events.inventory_changed.disconnect(_invalidate_tracker_cache)
	if Events.skill_level_changed.is_connected(_invalidate_tracker_cache):
		Events.skill_level_changed.disconnect(_invalidate_tracker_cache)
	if Events.epoch_changed.is_connected(_invalidate_tracker_cache):
		Events.epoch_changed.disconnect(_invalidate_tracker_cache)
	if Events.colony_stage_changed.is_connected(_invalidate_tracker_cache):
		Events.colony_stage_changed.disconnect(_invalidate_tracker_cache)
	if Events.day_started.is_connected(_invalidate_tracker_cache):
		Events.day_started.disconnect(_invalidate_tracker_cache)
	_cached_player = null
	_cached_player_frame = -1
	_cached_village = null
	_cached_village_ms = -1000


# ---------------------------------------------------------------- Загрузка данных

func _load_quests() -> void:
	_quests.clear()
	_by_id.clear()
	if not ResourceLoader.exists(DATA_PATH):
		push_error("QuestManager: не найден файл данных: " + DATA_PATH)
		return
	var scr = load(DATA_PATH)
	if scr == null:
		push_error("QuestManager: не удалось загрузить: " + DATA_PATH)
		return
	var data_obj = scr.new()
	if data_obj == null or not data_obj.has_method("get_quests"):
		push_error("QuestManager: в файле данных нет метода get_quests()")
		return
	var loaded: Array = data_obj.call("get_quests")
	for raw in loaded:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var q: Dictionary = _normalize(raw as Dictionary)
		var qid: String = String(q.get("id", ""))
		if qid == "":
			push_warning("QuestManager: задание без id пропущено")
			continue
		if _by_id.has(qid):
			push_warning("QuestManager: повторяется id задания %s — пропущено" % qid)
			continue
		_quests.append(q)
		_by_id[qid] = q
	_rebuild_scene_map()


func _normalize(raw: Dictionary) -> Dictionary:
	var q: Dictionary = raw.duplicate(true)
	var qid: String = String(q.get("id", ""))
	q["id"] = qid
	q["name"] = String(q.get("name", qid))
	q["giver"] = String(q.get("giver", ""))
	q["era"] = String(q.get("era", "stone_age"))
	q["desc"] = String(q.get("desc", ""))
	q["text_start"] = String(q.get("text_start", ""))
	q["text_progress"] = String(q.get("text_progress", ""))
	q["text_done"] = String(q.get("text_done", ""))

	var req_q: Array = []
	for rq in (q.get("requires_quests", []) as Array):
		req_q.append(String(rq))
	q["requires_quests"] = req_q

	var req_s: Dictionary = {}
	var raw_s: Dictionary = q.get("requires_skills", {})
	for key in raw_s.keys():
		req_s[String(key)] = int(raw_s[key])
	q["requires_skills"] = req_s

	var objectives: Array = []
	var raw_obj: Array = q.get("objectives", [])
	for raw_one in raw_obj:
		if typeof(raw_one) != TYPE_DICTIONARY:
			continue
		var o: Dictionary = raw_one as Dictionary
		var otype: String = String(o.get("type", ""))
		if otype == "":
			continue
		var obj: Dictionary = {
			"type": otype,
			"count": maxi(1, int(o.get("count", 1))),
			"text": String(o.get("text", "")),
		}
		match otype:
			"collect":
				obj["item"] = String(o.get("item", ""))
				obj["consume"] = bool(o.get("consume", false))
			"craft":
				obj["recipe"] = String(o.get("recipe", ""))
				obj["item"] = String(o.get("item", ""))
			"talk":
				obj["npc"] = String(o.get("npc", ""))
			"reach":
				var p: Array = o.get("point", [0.0, 0.0, 0.0])
				var px: float = float(p[0]) if p.size() > 0 else 0.0
				var pz: float = float(p[2]) if p.size() > 2 else 0.0
				obj["point"] = Vector2(px, pz)
				obj["radius"] = maxf(0.5, float(o.get("radius", 6.0)))
			"kill":
				obj["target"] = String(o.get("target", ""))
			"kill_night":
				obj["target"] = String(o.get("target", ""))
			"trade":
				pass
			"build":
				obj["item"] = String(o.get("item", ""))
			"place":
				obj["item"] = String(o.get("item", ""))
				obj["at_night"] = bool(o.get("at_night", false))
			"raid_defend":
				pass
			"siege_defend":
				pass
			"firefight":
				pass
			"sleep":
				pass
			"colony_fire":
				pass
			"teach_fire":
				pass
		if obj["text"] == "":
			obj["text"] = _default_objective_text(obj)
		objectives.append(obj)
	q["objectives"] = objectives

	var rewards: Dictionary = (q.get("rewards", {}) as Dictionary).duplicate(true)
	var r_items: Dictionary = {}
	var raw_items: Dictionary = rewards.get("items", {})
	for key in raw_items.keys():
		r_items[String(key)] = int(raw_items[key])
	rewards["items"] = r_items
	var r_xp: Dictionary = {}
	var raw_xp: Dictionary = rewards.get("xp", {})
	for key in raw_xp.keys():
		r_xp[String(key)] = float(raw_xp[key])
	rewards["xp"] = r_xp
	rewards["coins"] = int(rewards.get("coins", 0))
	rewards["attitude"] = int(rewards.get("attitude", 0))
	q["rewards"] = rewards
	return q


## Текст условия «по умолчанию», если в данных поле text не заполнено.
func _default_objective_text(obj: Dictionary) -> String:
	var need: int = int(obj.get("count", 1))
	match String(obj.get("type", "")):
		"collect":
			return "Собрать: %s ×%d" % [ItemDB.get_item_name(StringName(String(obj.get("item", "")))), need]
		"craft":
			var rid: StringName = StringName(String(obj.get("recipe", "")))
			var r: Dictionary = RecipeDB.get_recipe(rid) if RecipeDB != null else {}
			var item_id: StringName = StringName(String(obj.get("item", "")))
			if item_id == &"" and not r.is_empty():
				item_id = (r.get("output", {}) as Dictionary).get("item", &"")
			return "Скрафтить: %s ×%d" % [ItemDB.get_item_name(item_id), need]
		"talk":
			return "Поговорить: %s" % String(obj.get("npc", ""))
		"reach":
			return "Дойти до места"
		"kill":
			return "Победить: %s ×%d" % [_kill_target_name(String(obj.get("target", ""))), need]
		"kill_night":
			return "Победить ночью: %s ×%d" % [_kill_target_name(String(obj.get("target", ""))), need]
		"trade":
			return "Совершить сделок: %d" % need
		"build":
			return "Поставить: %s ×%d" % [ItemDB.get_item_name(StringName(String(obj.get("item", "")))), need]
		"place":
			return "Поставить ночью: %s ×%d" % [ItemDB.get_item_name(StringName(String(obj.get("item", "")))), need]
		"raid_defend":
			return "Отбить налёт дикарей ×%d" % need
		"siege_defend":
			return "Отбить осаду деревни ×%d" % need
		"firefight":
			return "Потушить пожар в деревне ×%d" % need
		"sleep":
			return "Поспать у костра ночью"
		"colony_fire":
			return "Разжечь первый костёр колонии"
		"teach_fire":
			return "Научить жителя добывать огонь"
	return "Выполнить условие"


func _kill_target_name(target: String) -> String:
	if CreatureDB != null and not CreatureDB.get_creature(target).is_empty():
		return CreatureDB.get_creature_name(target)
	if NpcDB != null and NpcDB.has_npc(target):
		return NpcDB.get_npc_name(target)
	return target


func _rebuild_scene_map() -> void:
	_scene_to_item.clear()
	if ItemDB == null:
		return
	for raw_id in ItemDB.get_all_ids():
		var item_id: StringName = StringName(String(raw_id))
		var path: String = ItemDB.get_place_scene(item_id)
		if path != "":
			_scene_to_item[path] = String(item_id)


# ---------------------------------------------------------------- Вопросы о данных

func get_all_quests() -> Array:
	return _quests


func get_quest(quest_id) -> Dictionary:
	return _by_id.get(String(quest_id), {})


func has_quest(quest_id) -> bool:
	return _by_id.has(String(quest_id))


func get_active_quests() -> Array[String]:
	return _active.duplicate()


func get_completed_quests() -> Array[String]:
	return _completed.duplicate()


func is_active(quest_id) -> bool:
	return _active.has(String(quest_id))


func is_completed(quest_id) -> bool:
	return _completed.has(String(quest_id))


## Отладка, осада и тесты: отметить задание сданным, не трогая награды и прогресс.
## Так можно открыть следующее задание цепочки (например q24_siege после q10_raid).
func debug_mark_completed(quest_id) -> bool:
	var qid: String = String(quest_id)
	if not _by_id.has(qid) or _completed.has(qid):
		return false
	_active.erase(qid)
	_reach_dirty = true
	_completed.append(qid)
	Events.quest_completed.emit(qid)
	Events.quest_progress.emit(qid)
	return true


func _is_valid_ending(ending_id: String) -> bool:
	if ending_id == "":
		return false
	var q: Dictionary = get_quest("q33_final_choice")
	var raw_choices: Array = q.get("choices", [])
	for raw in raw_choices:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		if String((raw as Dictionary).get("id", "")) == ending_id:
			return true
	return false


func choose_ending(ending_id: String) -> bool:
	if _ending != "":
		return false
	if not _is_valid_ending(ending_id):
		return false
	_ending = ending_id
	Events.ending_reached.emit(ending_id)
	return true


func get_ending() -> String:
	return _ending


func has_ending() -> bool:
	return _ending != ""


## Кто может выдать задание: «Ур» (имя жителя), «caveman» (npc_id) или пусто — любой племенной.
func get_giver_text(quest_id) -> String:
	var q: Dictionary = get_quest(quest_id)
	var giver: String = String(q.get("giver", ""))
	if giver == "":
		return "Любой житель племени"
	if NpcDB != null and NpcDB.has_npc(giver):
		return NpcDB.get_npc_name(giver)
	return giver


# ---------------------------------------------------------------- Условия выдачи

func _get_player() -> Node:
	if get_tree() == null:
		return null
	var frame: int = Engine.get_process_frames()
	if frame == _cached_player_frame and _cached_player != null and is_instance_valid(_cached_player):
		return _cached_player
	_cached_player = get_tree().get_first_node_in_group("player")
	_cached_player_frame = frame
	return _cached_player


func are_requirements_met(quest_id) -> bool:
	var q: Dictionary = get_quest(quest_id)
	if q.is_empty():
		return false
	if _is_peaceful_blocked(quest_id):
		return false
	for rq in (q.get("requires_quests", []) as Array):
		if not _completed.has(String(rq)):
			return false
	var req_s: Dictionary = q.get("requires_skills", {})
	if not req_s.is_empty():
		var player: Node = _get_player()
		if player == null or player.get("skills") == null:
			return false
		var skills = player.get("skills")
		for key in req_s.keys():
			if int(skills.get_level(StringName(String(key)))) < int(req_s[key]):
				return false
	var era: String = String(q.get("era", "stone_age"))
	if EpochManager != null and not EpochManager.is_epoch_reached(era):
		return false
	return true


func _today() -> int:
	if WorldClock == null:
		return 0
	return WorldClock.get_day()


func can_accept(quest_id) -> bool:
	var q: Dictionary = get_quest(quest_id)
	if q.is_empty():
		return false
	if _active.has(String(quest_id)):
		return false
	if _completed.has(String(quest_id)) and not bool(q.get("repeatable", false)):
		return false
	var last_day: int = int(_order_day.get(String(quest_id), 0))
	if _today() > 0 and last_day > 0 and last_day >= _today():
		return false
	return are_requirements_met(quest_id)


## Почему задание пока нельзя взять (для журнала и подсказок). Пусто — можно.
func get_lock_reason(quest_id) -> String:
	var q: Dictionary = get_quest(quest_id)
	if q.is_empty():
		return "Задание не найдено"
	if _completed.has(String(quest_id)) and not bool(q.get("repeatable", false)):
		return "Выполнено"
	if _active.has(String(quest_id)):
		return "Уже взято"
	var last_day: int = int(_order_day.get(String(quest_id), 0))
	if _today() > 0 and last_day > 0 and last_day >= _today():
		return "Заказ уже выполнен сегодня"
	if _is_peaceful_blocked(quest_id):
		return "Недоступно в мирном режиме"
	var era: String = String(q.get("era", "stone_age"))
	if EpochManager != null and not EpochManager.is_epoch_reached(era):
		return "Нужна эпоха: %s" % EpochManager.get_epoch_name_by_id(era)
	for rq in (q.get("requires_quests", []) as Array):
		if not _completed.has(String(rq)):
			var prev: Dictionary = get_quest(String(rq))
			return "Сначала: %s" % String(prev.get("name", String(rq)))
	var req_s: Dictionary = q.get("requires_skills", {})
	var player: Node = _get_player()
	for key in req_s.keys():
		var have: int = 0
		if player != null and player.get("skills") != null:
			have = int(player.get("skills").get_level(StringName(String(key))))
		if have < int(req_s[key]):
			return "Нужен навык: %s (ур. %d)" % [SkillDB.get_skill_name(StringName(String(key))), int(req_s[key])]
	return ""


## Задание закрыто мирным режимом (налёты, осада, ночная охота, мамонт)?
func _is_peaceful_blocked(quest_id) -> bool:
	if GameRules == null:
		return false
	return GameRules.is_quest_blocked(quest_id)


# ---------------------------------------------------------------- Кто из жителей что даёт

func _npc_matches_giver(npc: Node, giver: String) -> bool:
	if giver == "":
		return true
	if npc == null or not is_instance_valid(npc):
		return false
	var disp: String = String(npc.get("display_name")) if npc.get("display_name") != null else ""
	var nid: String = String(npc.get("npc_id")) if npc.get("npc_id") != null else ""
	if giver == disp or giver == nid:
		return true
	if NpcDB != null and nid != "" and NpcDB.get_npc_name(nid) == giver:
		return true
	return false


func _npc_can_give(npc: Node) -> bool:
	if npc == null or not is_instance_valid(npc):
		return false
	if npc.has_method("is_alive") and not bool(npc.call("is_alive")):
		return false
	var faction: String = String(npc.get("faction")) if npc.get("faction") != null else "tribe"
	return faction == "tribe"


## Задания, которые этот житель может дать прямо сейчас.
func available_for_npc(npc: Node) -> Array[String]:
	var result: Array[String] = []
	if not _npc_can_give(npc):
		return result
	for q in _quests:
		var qid: String = String(q.get("id", ""))
		if not can_accept(qid):
			continue
		if _npc_matches_giver(npc, String(q.get("giver", ""))):
			result.append(qid)
	return result


## Взятые задания, которые этот житель готов принять (условия выполнены).
func turnin_for_npc(npc: Node) -> Array[String]:
	var result: Array[String] = []
	if npc == null or not is_instance_valid(npc):
		return result
	for qid in _active:
		var q: Dictionary = get_quest(qid)
		if q.is_empty():
			continue
		if not _npc_matches_giver(npc, String(q.get("giver", ""))):
			continue
		if _npc_can_give(npc) and is_quest_ready(qid):
			result.append(qid)
	return result


func has_available_for(npc: Node) -> bool:
	return not available_for_npc(npc).is_empty()


func has_turnin_for(npc: Node) -> bool:
	return not turnin_for_npc(npc).is_empty()


# ---------------------------------------------------------------- Взятие и сдача

## Взять задание. true — взято.
func accept_quest(quest_id) -> bool:
	var qid: String = String(quest_id)
	if not can_accept(qid):
		return false
	var q: Dictionary = get_quest(qid)
	_relocate_reach_to_colony(q)
	_active.append(qid)
	_reach_dirty = true
	var prog: Array = []
	for i in range((q.get("objectives", []) as Array).size()):
		prog.append(0)
	_progress[qid] = prog
	Events.quest_accepted.emit(qid)
	Events.quest_progress.emit(qid)
	return true


## Если колония уже стоит в новом месте, а задание ведёт к старой деревне (13, 13) —
## переводим цель «дойти до места» к костру колонии.
func _relocate_reach_to_colony(q: Dictionary) -> void:
	if ColonyManager == null or not ColonyManager.is_colony_founded():
		return
	var center: Vector3 = ColonyManager.get_center()
	var objectives: Array = q.get("objectives", [])
	for obj in objectives:
		if typeof(obj) != TYPE_DICTIONARY:
			continue
		if String((obj as Dictionary).get("type", "")) != "reach":
			continue
		var p: Vector2 = (obj as Dictionary).get("point", Vector2.ZERO)
		if p.distance_to(Vector2(13.0, 13.0)) <= 80.0:
			(obj as Dictionary)["point"] = Vector2(center.x, center.z)


## Сдать задание: забрать нужные предметы, выдать награды. npc — у кого сдают (может быть null).
func complete_quest(quest_id, npc: Node = null) -> bool:
	var qid: String = String(quest_id)
	if not _active.has(qid):
		return false
	if not is_quest_ready(qid):
		return false
	var q: Dictionary = get_quest(qid)
	var player: Node = _get_player()
	if player == null:
		return false
	var inventory: Variant = player.get("inventory")

	# 1) Забрать предметы, которые просили принести (consume = true).
	var objectives: Array = q.get("objectives", [])
	for i in range(objectives.size()):
		var obj: Dictionary = objectives[i]
		if String(obj.get("type", "")) == "collect" and bool(obj.get("consume", false)) and inventory != null:
			inventory.remove_item(StringName(String(obj.get("item", ""))), int(obj.get("count", 1)))

	# 2) Награды.
	var rewards: Dictionary = q.get("rewards", {})
	var items: Dictionary = rewards.get("items", {})
	for raw_item in items.keys():
		var item_id: StringName = StringName(String(raw_item))
		var count: int = int(items[raw_item])
		if count <= 0 or inventory == null:
			continue
		if not ItemDB.has_item(item_id):
			continue
		inventory.add_item(item_id, count)
	var coins: int = int(rewards.get("coins", 0))
	if coins > 0 and inventory != null:
		inventory.add_item(&"coin", coins)
	var xp_rewards: Dictionary = rewards.get("xp", {})
	if player.has_method("add_xp"):
		for raw_skill in xp_rewards.keys():
			var amount: float = float(xp_rewards[raw_skill])
			if amount > 0.0 and not SkillDB.get_skill(String(raw_skill)).is_empty():
				player.add_xp(StringName(String(raw_skill)), amount)
	var att: int = int(rewards.get("attitude", 0))
	if att != 0 and npc != null and is_instance_valid(npc) and npc.has_method("add_attitude"):
		npc.add_attitude(att)

	_active.erase(qid)
	if bool(q.get("repeatable", false)):
		_order_day[qid] = _today()
	if not bool(q.get("repeatable", false)) and not _completed.has(qid):
		_completed.append(qid)
	_reach_dirty = true
	Events.quest_completed.emit(qid)
	Events.quest_progress.emit(qid)
	return true


# ---------------------------------------------------------------- Прогресс условий

## Сколько уже сделано (текущее) и сколько нужно (цель).
func get_objective_progress(quest_id, index: int) -> Vector2i:
	var q: Dictionary = get_quest(quest_id)
	var objectives: Array = q.get("objectives", [])
	if index < 0 or index >= objectives.size():
		return Vector2i(0, 0)
	var obj: Dictionary = objectives[index]
	var need: int = int(obj.get("count", 1))
	var qid: String = String(quest_id)
	if _completed.has(qid):
		return Vector2i(need, need)
	var cur: int = 0
	if String(obj.get("type", "")) == "collect":
		# «Собрать» считается по инвентарю: сколько предметов есть сейчас.
		cur = _count_in_inventory(String(obj.get("item", "")))
	else:
		var prog: Array = _progress.get(qid, [])
		if index < prog.size():
			cur = int(prog[index])
	return Vector2i(clampi(cur, 0, need), need)


func is_objective_done(quest_id, index: int) -> bool:
	var p: Vector2i = get_objective_progress(quest_id, index)
	return p.y > 0 and p.x >= p.y


func is_quest_ready(quest_id) -> bool:
	var q: Dictionary = get_quest(quest_id)
	if q.is_empty():
		return false
	if _is_peaceful_blocked(quest_id):
		return false
	var objectives: Array = q.get("objectives", [])
	for i in range(objectives.size()):
		if not is_objective_done(quest_id, i):
			return false
	return true


## Строки условий для журнала: [{"text": "...", "current": 1, "need": 3, "done": false}].
func get_objective_lines(quest_id) -> Array:
	var result: Array = []
	var q: Dictionary = get_quest(quest_id)
	var objectives: Array = q.get("objectives", [])
	for i in range(objectives.size()):
		var obj: Dictionary = objectives[i]
		var p: Vector2i = get_objective_progress(quest_id, i)
		result.append({
			"text": String(obj.get("text", "")),
			"current": p.x,
			"need": p.y,
			"done": p.y > 0 and p.x >= p.y,
		})
	return result


func _count_in_inventory(item: String) -> int:
	var player: Node = _get_player()
	if player == null or player.get("inventory") == null:
		return 0
	return int(player.get("inventory").get_count(StringName(item)))


func _inc(quest_id: String, index: int, amount: int = 1) -> void:
	if _is_peaceful_blocked(quest_id):
		return
	var q: Dictionary = get_quest(quest_id)
	var objectives: Array = q.get("objectives", [])
	if index < 0 or index >= objectives.size():
		return
	var need: int = int(objectives[index].get("count", 1))
	var prog: Array = _progress.get(quest_id, [])
	while prog.size() < objectives.size():
		prog.append(0)
	var before: int = int(prog[index])
	prog[index] = mini(need, before + amount)
	_progress[quest_id] = prog
	if int(prog[index]) != before:
		Events.quest_progress.emit(quest_id)


func _dec(quest_id: String, index: int, amount: int = 1) -> void:
	if _is_peaceful_blocked(quest_id):
		return
	var q: Dictionary = get_quest(quest_id)
	var objectives: Array = q.get("objectives", [])
	if index < 0 or index >= objectives.size():
		return
	var prog: Array = _progress.get(quest_id, [])
	while prog.size() < objectives.size():
		prog.append(0)
	var before: int = int(prog[index])
	prog[index] = maxi(0, before - amount)
	_progress[quest_id] = prog
	if int(prog[index]) != before:
		Events.quest_progress.emit(quest_id)


func _advance_matching(otype: String, key_name: String, key_value: String, night_only: bool = false) -> void:
	var night: bool = _is_night_now()
	for qid in _active:
		var q: Dictionary = get_quest(qid)
		var objectives: Array = q.get("objectives", [])
		for i in range(objectives.size()):
			var obj: Dictionary = objectives[i]
			if String(obj.get("type", "")) != otype:
				continue
			if String(obj.get(key_name, "")) != key_value:
				continue
			if night_only and bool(obj.get("at_night", false)) and not night:
				continue
			_inc(qid, i, 1)


# ---------------------------------------------------------------- События игры

func _on_recipe_crafted(recipe_id: StringName, _count: int) -> void:
	var rid: String = String(recipe_id)
	var out_item: String = ""
	if RecipeDB != null:
		var r: Dictionary = RecipeDB.get_recipe(recipe_id)
		if not r.is_empty():
			out_item = String((r.get("output", {}) as Dictionary).get("item", ""))
	for qid in _active:
		var q: Dictionary = get_quest(qid)
		var objectives: Array = q.get("objectives", [])
		for i in range(objectives.size()):
			var obj: Dictionary = objectives[i]
			if String(obj.get("type", "")) != "craft":
				continue
			var want_recipe: String = String(obj.get("recipe", ""))
			var want_item: String = String(obj.get("item", ""))
			var match_recipe: bool = want_recipe != "" and want_recipe == rid
			var match_item: bool = want_recipe == "" and want_item != "" and want_item == out_item
			if match_recipe or match_item:
				_inc(qid, i, 1)


func _on_creature_killed(creature_id: StringName, killer: Node) -> void:
	if not _is_player(killer):
		return
	_advance_matching("kill", "target", String(creature_id))
	# Ночная охота: волк в темноте — отдельное условие.
	if _is_night_now():
		_advance_matching("kill_night", "target", String(creature_id))


func _is_night_now() -> bool:
	return WorldClock != null and WorldClock.is_night()


func _on_player_slept(hours: int) -> void:
	if hours > 0:
		_advance_matching("sleep", "", "")


## Первый огонь колонии разожжён (костёр друга зажгли) — условие «Первый огонь» выполнено.
func _on_colony_campfire_lit() -> void:
	_advance_matching("colony_fire", "", "")


## Игрок научил жителя добывать огонь (палочки + древесина) — условие teach_fire.
func _on_fire_taught(_npc: Node) -> void:
	_advance_matching("teach_fire", "", "")


## Налёт отбит (все волны) — засчитываем условие raid_defend, если игрок был рядом с деревней.
func _on_raid_ended(_raid_index: int, repelled: bool, _killed: int, _lost: int) -> void:
	if not repelled:
		return
	if _player_near_village():
		_advance_matching("raid_defend", "", "")


## Осада отбита — засчитываем условие siege_defend, если игрок был рядом с деревней.
func _on_siege_ended(_siege_index: int, repelled: bool, _killed: int, _burned: int, _lost: int) -> void:
	if not repelled:
		return
	if _player_near_village():
		_advance_matching("siege_defend", "", "")


## Игрок потушил пожар в деревне — условие firefight.
func _on_hut_extinguished(_hut: Node, by_player: bool) -> void:
	if not by_player:
		return
	_advance_matching("firefight", "", "")


func _player_near_village() -> bool:
	var player: Node = _get_player()
	if player == null or not (player is Node3D):
		return false
	var pos: Vector3 = (player as Node3D).global_position
	if _cached_village != null and not is_instance_valid(_cached_village):
		_cached_village = null
	var now_ms: int = Time.get_ticks_msec()
	if (get_tree() != null) and (now_ms - _cached_village_ms >= 500 or (_cached_village == null and _cached_village_ms < 0)):
		_cached_village = get_tree().get_first_node_in_group("village")
		_cached_village_ms = now_ms
	var village: Node = _cached_village
	var center: Vector3 = Vector3(13.0, 0.0, 13.0)
	var radius: float = 40.0
	if village != null and village is Node3D:
		center = (village as Node3D).global_position
		if village.has_method("get_radius"):
			radius = maxf(radius, float(village.call("get_radius")) + 20.0)
	return Vector2(pos.x - center.x, pos.z - center.z).length() <= radius


func _on_npc_died(npc: Node, killer: Node) -> void:
	if not _is_player(killer):
		return
	if npc == null or not is_instance_valid(npc):
		return
	var nid: String = String(npc.get("npc_id")) if npc.get("npc_id") != null else ""
	if nid != "":
		_advance_matching("kill", "target", nid)


func _on_trade_completed(_npc: Node, _item_id: StringName, _count: int, _bought: bool) -> void:
	_advance_matching("trade", "", "")


func _building_item_id(building: Node) -> String:
	if building == null or not is_instance_valid(building):
		return ""
	var scene_path: String = ""
	if building.has_meta("origin_scene_path"):
		scene_path = String(building.get_meta("origin_scene_path"))
	var item_id: String = String(_scene_to_item.get(scene_path, ""))
	if item_id == "" and "piece_id" in building:
		var raw: Variant = building.get("piece_id")
		if raw != null and String(raw) != "":
			item_id = String(raw)
	return item_id


func _on_building_placed(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	var item_id: String = _building_item_id(node)
	if item_id == "":
		return
	_advance_matching("build", "item", item_id)
	_advance_matching("place", "item", item_id, true)


func _on_building_removed(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	var item_id: String = _building_item_id(node)
	if item_id == "":
		return
	var night: bool = _is_night_now()
	for qid in _active:
		var q: Dictionary = get_quest(qid)
		var objectives: Array = q.get("objectives", [])
		for i in range(objectives.size()):
			var obj: Dictionary = objectives[i]
			var otype: String = String(obj.get("type", ""))
			if otype != "build" and otype != "place":
				continue
			if String(obj.get("item", "")) != item_id:
				continue
			if otype == "place" and bool(obj.get("at_night", false)) and not night:
				continue
			_dec(qid, i, 1)


func _on_npc_talked(npc: Node, _player: Node) -> void:
	if npc == null or not is_instance_valid(npc):
		return
	var disp: String = String(npc.get("display_name")) if npc.get("display_name") != null else ""
	var nid: String = String(npc.get("npc_id")) if npc.get("npc_id") != null else ""
	if disp != "":
		_advance_matching("talk", "npc", disp)
	if nid != "" and nid != disp:
		_advance_matching("talk", "npc", nid)


func _is_player(node: Node) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	return node.is_in_group("player")


# ---------------------------------------------------------------- Условие «дойти до места»

func _process(delta: float) -> void:
	if _active.is_empty():
		return
	if _reach_dirty:
		_rebuild_reach_targets()
	if _reach_targets.is_empty():
		return
	_reach_timer -= delta
	if _reach_timer > 0.0:
		return
	_reach_timer = 0.4
	var player: Node = _get_player()
	if player == null or not (player is Node3D):
		return
	var pos: Vector3 = (player as Node3D).global_position
	for pair in _reach_targets:
		var qid: String = String(pair[0])
		var i: int = int(pair[1])
		var q: Dictionary = get_quest(qid)
		var objectives: Array = q.get("objectives", [])
		if i < 0 or i >= objectives.size():
			continue
		var obj: Dictionary = objectives[i]
		if String(obj.get("type", "")) != "reach":
			continue
		if is_objective_done(qid, i):
			continue
		var point: Vector2 = obj.get("point", Vector2.ZERO)
		var radius: float = float(obj.get("radius", 6.0))
		if Vector2(pos.x - point.x, pos.z - point.y).length() <= radius:
			_inc(qid, i, 1)


func _rebuild_reach_targets() -> void:
	_reach_targets.clear()
	for qid in _active:
		var q: Dictionary = get_quest(qid)
		var objectives: Array = q.get("objectives", [])
		for i in range(objectives.size()):
			if String((objectives[i] as Dictionary).get("type", "")) != "reach":
				continue
			_reach_targets.append([qid, i])
	_reach_dirty = false


## Колония переехала: условия «дойти до места» у активных заданий, которые вели к старой
## деревне (from_point), теперь ведут к новому центру (to_point). margin — запас в метрах.
func relocate_reach(from_point: Vector2, to_point: Vector2, margin: float = 80.0) -> void:
	for qid in _active:
		var q: Dictionary = get_quest(qid)
		if q.is_empty():
			continue
		var objectives: Array = q.get("objectives", [])
		for i in range(objectives.size()):
			var obj: Dictionary = objectives[i]
			if String(obj.get("type", "")) != "reach":
				continue
			var p: Vector2 = obj.get("point", Vector2.ZERO)
			if p.distance_to(from_point) <= margin:
				obj["point"] = to_point
				_reach_dirty = true
				Events.quest_progress.emit(qid)


# ---------------------------------------------------------------- Строки для HUD и журнала

## Короткие строки для подсказки в HUD: что делать прямо сейчас.
func get_tracker_lines(max_lines: int = 3) -> Array[String]:
	if _tracker_cache_valid and _tracker_cache_max == max_lines:
		return _tracker_cache_lines.duplicate()
	var built: Array[String] = _build_tracker_lines(max_lines)
	_tracker_cache_lines = built.duplicate()
	_tracker_cache_max = max_lines
	_tracker_cache_valid = true
	return built


func _invalidate_tracker_cache(_arg1: Variant = null, _arg2: Variant = null, _arg3: Variant = null) -> void:
	_tracker_cache_valid = false


func _build_tracker_lines(max_lines: int) -> Array[String]:
	var lines: Array[String] = []
	for qid in _active:
		if lines.size() >= max_lines:
			break
		var q: Dictionary = get_quest(qid)
		var qname: String = String(q.get("name", qid))
		if is_quest_ready(qid):
			lines.append("✓ Сдать: %s — %s" % [qname, get_giver_text(qid)])
			continue
		lines.append("Задание: %s" % qname)
		if lines.size() >= max_lines:
			break
		var objectives: Array = q.get("objectives", [])
		for i in range(objectives.size()):
			var p: Vector2i = get_objective_progress(qid, i)
			if p.y > 0 and p.x >= p.y:
				continue
			lines.append("  • %s  (%d/%d)" % [String(objectives[i].get("text", "")), p.x, p.y])
			break
	if lines.is_empty():
		# Ничего не взято — подсказываем, с кем поговорить о первом задании.
		for q in _quests:
			var qid: String = String(q.get("id", ""))
			if is_completed(qid) or is_active(qid):
				continue
			if can_accept(qid):
				lines.append("Новое задание: поговорите с %s  (J — журнал)" % get_giver_text(qid))
				break
	return lines


## Награды задания человеческим языком (для журнала).
func get_rewards_text(quest_id) -> String:
	var q: Dictionary = get_quest(quest_id)
	if q.is_empty():
		return ""
	var rewards: Dictionary = q.get("rewards", {})
	var parts: Array[String] = []
	var items: Dictionary = rewards.get("items", {})
	for raw_item in items.keys():
		var iid: StringName = StringName(String(raw_item))
		parts.append("%s ×%d" % [ItemDB.get_item_name(iid), int(items[raw_item])])
	var coins: int = int(rewards.get("coins", 0))
	if coins > 0:
		parts.append("монет: %d" % coins)
	var xp_rewards: Dictionary = rewards.get("xp", {})
	for raw_skill in xp_rewards.keys():
		parts.append("опыт «%s» +%d" % [
			SkillDB.get_skill_name(StringName(String(raw_skill))),
			int(round(float(xp_rewards[raw_skill])))
		])
	var att: int = int(rewards.get("attitude", 0))
	if att > 0:
		parts.append("отношение +%d" % att)
	return ", ".join(parts)


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	var progress_copy: Dictionary = {}
	for key in _progress.keys():
		progress_copy[String(key)] = (_progress[key] as Array).duplicate()
	return {
		"active": _active.duplicate(),
		"completed": _completed.duplicate(),
		"progress": progress_copy,
		"order_day": _order_day.duplicate(),
		"ending": _ending,
	}


func load_save_data(data: Dictionary) -> void:
	_active.clear()
	_completed.clear()
	_progress.clear()
	_order_day.clear()
	for raw in (data.get("completed", []) as Array):
		var cid: String = String(raw)
		if _by_id.has(cid) and not _completed.has(cid):
			_completed.append(cid)
	for raw in (data.get("active", []) as Array):
		var aid: String = String(raw)
		if not _by_id.has(aid) or _active.has(aid) or _completed.has(aid):
			continue
		_active.append(aid)
		var objectives: Array = (get_quest(aid) as Dictionary).get("objectives", [])
		var prog: Array = []
		for i in range(objectives.size()):
			prog.append(0)
		_progress[aid] = prog
	var saved_progress: Dictionary = data.get("progress", {})
	for key in saved_progress.keys():
		var qid: String = String(key)
		if not _active.has(qid):
			continue
		var raw_prog: Array = saved_progress[key]
		var objectives: Array = (get_quest(qid) as Dictionary).get("objectives", [])
		var prog: Array = _progress.get(qid, [])
		for i in range(mini(objectives.size(), raw_prog.size())):
			prog[i] = clampi(int(raw_prog[i]), 0, int(objectives[i].get("count", 1)))
		_progress[qid] = prog
	var saved_order_day: Variant = data.get("order_day", {})
	if saved_order_day is Dictionary:
		for key in (saved_order_day as Dictionary).keys():
			if _by_id.has(String(key)):
				_order_day[String(key)] = int((saved_order_day as Dictionary)[key])
	var saved_ending: String = String(data.get("ending", ""))
	_ending = saved_ending if _is_valid_ending(saved_ending) else ""
	_reach_dirty = true
	_reach_timer = 0.0
	Events.quest_progress.emit("")


## Сброс к началу игры: ни одного взятого или сданного задания.
func reset_for_new_world() -> void:
	_active.clear()
	_completed.clear()
	_progress.clear()
	_order_day.clear()
	_ending = ""
	_cached_village = null
	_cached_village_ms = -1000
	_reach_dirty = true
	_reach_timer = 0.0
	Npc.reset_shared_caches()
	Events.quest_progress.emit("")


func _on_game_loaded(_slot: int) -> void:
	_cached_village = null
	_cached_village_ms = -1000
	Npc.reset_shared_caches()
	Events.quest_progress.emit("")
