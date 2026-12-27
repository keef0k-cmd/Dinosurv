extends Node
## ForeignVillages — чужие деревни вокруг колонии игрока (автозагрузка).
##
## Держит 4 чужие деревни (см. data/villages/villages_data.gd) и их состояние:
##  - создаёт деревни, когда колония основана (Events.colony_stage_changed) или загружен сейв;
##  - раз в день (Events.day_started) даёт деревням tick(): припасы торговца, монеты, рост;
##  - хранит репутацию игрока у каждой деревни (Economy.get_reputation / add_reputation);
##  - кладёт своё состояние в сохранение (SaveManager: раздел "foreign_villages").
##
## Сами деревни — modules/village/foreign_village.gd (class_name ForeignVillage).
## Живут в текущей сцене рядом с World, чтобы не попадать в сохранение деревни игрока.

var _villages: Dictionary = {}
var _last_day: int = 0
var _spawned: bool = false


func _ready() -> void:
	Events.colony_stage_changed.connect(_on_colony_stage_changed)
	Events.game_loaded.connect(_on_game_loaded)
	Events.day_started.connect(_on_day_started)


# ---------------------------------------------------------------- Создание

## Поставить все чужие деревни вокруг центра колонии. Повторный вызов ничего не делает.
func spawn_all(center: Vector3) -> void:
	if _spawned:
		return
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var parent: Node = tree.current_scene
	if parent == null:
		return
	_spawned = true
	for raw_id in VillagesDB.get_all_ids():
		_spawn_village(parent, String(raw_id), center)


func _spawn_village(parent: Node, id: String, center: Vector3) -> void:
	if _villages.has(id):
		return
	if not VillagesDB.has_village(id):
		return
	var data: Dictionary = VillagesDB.get_village(id)
	var village: ForeignVillage = ForeignVillage.new()
	village.name = "ForeignVillage_" + id
	village.setup(id, data)
	var node_name: String = String(village.name)
	var existing: Node = parent.get_node_or_null(NodePath(node_name))
	if existing != null and existing is ForeignVillage:
		village.free()
		_villages[id] = existing as ForeignVillage
		return
	# В словарь и на место — ДО add_child: жители в _ready() ищут свою деревню и её позицию.
	_villages[id] = village
	var off: Vector3 = data.get("offset", Vector3.ZERO)
	village.position = Vector3(center.x + off.x, 0.0, center.z + off.z)
	parent.add_child(village)


# ---------------------------------------------------------------- Вопросы

func get_village(id: String) -> ForeignVillage:
	if _villages.has(id):
		var v: Variant = _villages[id]
		if v is ForeignVillage and is_instance_valid(v):
			return v as ForeignVillage
	return null


func get_all() -> Array:
	var result: Array = []
	for id in _villages.keys():
		var v: Variant = _villages[id]
		if v is ForeignVillage and is_instance_valid(v):
			result.append(v)
	return result


## Жители конкретной деревни (группа "fv_<id>").
func get_by_group(group: String) -> Array:
	var result: Array = []
	var tree: SceneTree = get_tree()
	if tree == null:
		return result
	for node in tree.get_nodes_in_group(group):
		if is_instance_valid(node):
			result.append(node)
	return result


## Ближайшая чужая деревня к точке (или null).
func get_nearest(pos: Vector3) -> ForeignVillage:
	var best: ForeignVillage = null
	var best_d: float = INF
	for v in get_all():
		var d: float = pos.distance_to(v.global_position)
		if d < best_d:
			best_d = d
			best = v as ForeignVillage
	return best


func is_spawned() -> bool:
	return _spawned


# ---------------------------------------------------------------- День

## Раз в день: припасы торговцев, монеты, рост деревень. Идемпотентно по номеру дня.
func tick_all(day: int) -> void:
	if not _spawned:
		return
	if day <= _last_day:
		return
	_last_day = day
	var epoch: int = 0
	if EpochManager != null:
		epoch = EpochManager.get_current_index()
	for v in get_all():
		v.tick(day, epoch)


func _on_day_started(day: int) -> void:
	tick_all(day)


# ---------------------------------------------------------------- События

func _on_colony_stage_changed(stage: int, _title: String) -> void:
	if ColonyManager == null or not ColonyManager.is_colony_founded():
		return
	spawn_all(ColonyManager.get_center())
	var day: int = 1
	if WorldClock != null:
		day = WorldClock.get_day()
	tick_all(day)


func _on_game_loaded(_slot: int) -> void:
	var data: Dictionary = SaveManager.get_last_foreign_data()
	if data.is_empty():
		return
	var center: Vector3 = Vector3.ZERO
	if ColonyManager != null:
		center = ColonyManager.get_center()
	spawn_all(center)
	load_save_data(data)


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	var villages: Dictionary = {}
	for id in _villages.keys():
		var v: Variant = _villages[id]
		if v is ForeignVillage and is_instance_valid(v):
			villages[id] = (v as ForeignVillage).get_save_data()
	var rep: Dictionary = {}
	if Economy != null:
		rep = Economy.get_reputation_data()
	return {"villages": villages, "reputation": rep, "last_day": _last_day}


func load_save_data(data: Dictionary) -> void:
	if data.is_empty():
		return
	var raw_villages: Variant = data.get("villages", {})
	if typeof(raw_villages) == TYPE_DICTIONARY:
		for id in (raw_villages as Dictionary).keys():
			var v: ForeignVillage = get_village(String(id))
			if v == null:
				continue
			var saved: Variant = (raw_villages as Dictionary)[id]
			if typeof(saved) == TYPE_DICTIONARY:
				v.load_save_data(saved as Dictionary)
	if Economy != null:
		var raw_rep: Variant = data.get("reputation", {})
		if typeof(raw_rep) == TYPE_DICTIONARY:
			Economy.set_reputation_data(raw_rep as Dictionary)
	_last_day = int(data.get("last_day", _last_day))
	print("ForeignVillages: загружено деревень: %d" % get_all().size())


## Новый мир: убрать чужие деревни и жителей, обнулить репутацию.
func reset_for_new_world() -> void:
	for v in get_all():
		(v as Node).queue_free()
	var tree: SceneTree = get_tree()
	if tree != null:
		for node in tree.get_nodes_in_group("foreign_npc"):
			if is_instance_valid(node) and not node.is_queued_for_deletion():
				node.queue_free()
	_villages.clear()
	_last_day = 0
	_spawned = false
	if Economy != null:
		Economy.set_reputation_data({})
