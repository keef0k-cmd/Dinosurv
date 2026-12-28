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
## Уже зарегистрированные регионы: Vector2i → Array id региональных деревень.
var _regions: Dictionary = {}
const REGION_ID_PREFIX := "region_"

## Торговля между деревнями (0v): раз в 3 дня до 2 поставок produce → goods по кругу.
const TRADE_INTERVAL_DAYS: int = 3
const TRADE_BATCH: int = 2
const TRADE_MAX_ROUTES: int = 2

## Последний день, когда караваны уже прошли (идемпотентность по дню).
var last_trade_day: int = 0
## Все возможные поставки между деревнями (кэш; сбрасывается при новом мире).
var _trade_pairs: Array = []


func _ready() -> void:
	Events.colony_stage_changed.connect(_on_colony_stage_changed)
	Events.game_loaded.connect(_on_game_loaded)
	Events.day_started.connect(_on_day_started)
	set_process(true)


func _process(_delta: float) -> void:
	if not _spawned:
		return
	var p := get_tree().get_first_node_in_group("player")
	if p is Node3D:
		_ensure_region(_region_coord(p.global_position))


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
	_ensure_region(_region_coord(center))


func _region_coord(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x / WorldGenConfig.VILLAGE_REGION), floori(pos.z / WorldGenConfig.VILLAGE_REGION))


func _ensure_region(region: Vector2i) -> void:
	if _regions.has(region):
		return
	var parent := get_tree().current_scene
	if parent == null:
		return
	var ids: Array = VillagesDB.get_all_ids()
	if ids.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([region.x, region.y, Terrain.world_seed, 5851])
	for slot in range(WorldGenConfig.REGION_VILLAGES):
		for attempt in range(40):
			var cx: float = (float(region.x) + 0.15 + rng.randf() * 0.7) * WorldGenConfig.VILLAGE_REGION
			var cz: float = (float(region.y) + 0.15 + rng.randf() * 0.7) * WorldGenConfig.VILLAGE_REGION
			if Terrain.height_at(cx, cz) <= WorldGenConfig.REGION_VILLAGE_MIN_HEIGHT:
				continue
			var pt: Vector3 = Terrain.find_flat_spot(cx, cz, 12.0, 1.0, 12.0)
			if not pt.is_finite():
				continue
			if Terrain.height_at(pt.x, pt.z) <= WorldGenConfig.REGION_VILLAGE_MIN_HEIGHT:
				continue
			if _too_close(parent, pt.x, pt.z):
				continue
			var template: Dictionary = VillagesDB.get_village(ids[rng.randi_range(0, ids.size() - 1)])
			var data: Dictionary = template.duplicate(true)
			data["offset"] = Vector3.ZERO
			var id: String = "%s%d_%d_%d" % [REGION_ID_PREFIX, region.x, region.y, slot]
			var village := ForeignVillage.new()
			village.name = "ForeignVillage_%s" % id
			village.setup(id, data)
			var pos := Vector3(pt.x, Terrain.height_at(pt.x, pt.z), pt.z)
			village.position = pos
			_villages[id] = village
			parent.add_child(village)
			_clear_resources_around(pos, village.get_clear_radius())
			_regions[region] = true
			break


func _clear_resources_around(pos: Vector3, radius: float) -> void:
	for n in get_tree().get_nodes_in_group("resource_node"):
		if not is_instance_valid(n) or not (n is Node3D) or not n.has_meta("origin_generated"):
			continue
		var d := Vector2(n.global_position.x - pos.x, n.global_position.z - pos.z)
		if d.length() > radius:
			continue
		var p := n.get_parent()
		if p != null:
			p.remove_child(n)
		n.queue_free()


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
	var base_x: float = center.x + off.x
	var base_z: float = center.z + off.z
	var radius: float = data.get("radius", 12.0)
	var spot: Vector3 = Terrain.find_flat_spot(base_x, base_z, radius, 1.0, 40.0)
	var px: float = base_x
	var pz: float = base_z
	if spot.is_finite():
		px = spot.x
		pz = spot.z
	# Деревни не лепятся друг к другу: при конфликте сдвиг на 25 м по X и один повторный поиск.
	if _too_close(parent, px, pz):
		var alt: Vector3 = Terrain.find_flat_spot(px + 25.0, pz, radius, 1.0, 40.0)
		if alt.is_finite():
			px = alt.x
			pz = alt.z
	village.position = Vector3(px, Terrain.height_at(px, pz), pz)
	parent.add_child(village)


## Уже поставлена чужая деревня ближе 25 м к точке (px, pz)?
func _too_close(parent: Node, px: float, pz: float) -> bool:
	if parent == null:
		return false
	for node in parent.get_children():
		if not (node is Node3D) or not node.is_in_group("foreign_village"):
			continue
		var p: Vector3 = (node as Node3D).global_position
		if Vector2(p.x - px, p.z - pz).length() < 25.0:
			return true
	return false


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
	run_trade_routes(day)


# ---------------------------------------------------------------- Караваны между деревнями (0v)

## Дневные караваны: раз в 3 дня. Возвращает число принятых поставок (0 — тишина).
func run_trade_routes(day: int) -> int:
	if day <= 0 or day % TRADE_INTERVAL_DAYS != 0:
		return 0
	if day == last_trade_day:
		return 0
	last_trade_day = day
	if not _spawned:
		return 0
	if _trade_pairs.is_empty():
		_trade_pairs = _build_trade_pairs()
	if _trade_pairs.is_empty():
		return 0
	var cycle: int = int(floor(float(day) / float(TRADE_INTERVAL_DAYS))) - 1
	var start: int = (maxi(0, cycle) * TRADE_MAX_ROUTES) % _trade_pairs.size()
	var used_out: Dictionary = {}
	var used_in: Dictionary = {}
	var routes: int = 0
	var accepted_routes: int = 0
	for step in range(_trade_pairs.size()):
		if routes >= TRADE_MAX_ROUTES:
			break
		var pair: Dictionary = _trade_pairs[(start + step) % _trade_pairs.size()]
		var src_id: String = String(pair.get("source", ""))
		var dst_id: String = String(pair.get("dest", ""))
		var item_id: StringName = pair.get("item", &"")
		if used_out.has(src_id) or used_in.has(dst_id):
			continue
		var src: ForeignVillage = get_village(src_id)
		var dst: ForeignVillage = get_village(dst_id)
		if src == null or dst == null:
			continue
		routes += 1
		used_out[src_id] = true
		used_in[dst_id] = true
		var accepted: int = dst.add_market_stock(item_id, TRADE_BATCH)
		if accepted <= 0:
			continue
		accepted_routes += 1
		src.add_exported_today(item_id, accepted)
		Events.notice.emit("%s → %s: %s, %d шт." % [
			src.get_village_name(), dst.get_village_name(), ItemDB.get_item_name(item_id), accepted
		])
	return accepted_routes


## Все возможные поставки produce → goods между разными деревнями (детерминированный порядок).
func _build_trade_pairs() -> Array:
	var ids: Array = []
	for raw_id in VillagesDB.get_all_ids():
		ids.append(String(raw_id))
	ids.sort()
	var list: Array = []
	for src_id in ids:
		var src: Dictionary = VillagesDB.get_village(src_id)
		var produce_list: Array = src.get("produce", [])
		for dst_id in ids:
			if dst_id == src_id:
				continue
			var dst: Dictionary = VillagesDB.get_village(dst_id)
			var goods_list: Array = dst.get("goods", [])
			for raw_item in produce_list:
				var item_str: String = String(raw_item)
				if not goods_list.has(item_str):
					continue
				var item_id: StringName = StringName(item_str)
				if item_id == StringName("coin") or not ItemDB.has_item(item_id):
					continue
				if ItemDB.is_tool(item_id) or ItemDB.is_upgrade(item_id):
					continue
				list.append({"source": src_id, "dest": dst_id, "item": item_id})
	return list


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
	return {"villages": villages, "reputation": rep, "last_day": _last_day, "last_trade_day": last_trade_day, "regions": _regions.keys().map(func(r): return [r.x, r.y])}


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
	last_trade_day = maxi(0, int(data.get("last_trade_day", 0)))
	_trade_pairs.clear()
	for id in data.get("villages", {}).keys():
		if not String(id).begins_with(REGION_ID_PREFIX):
			continue
		var parts: PackedStringArray = String(id).split("_")
		if parts.size() < 4:
			continue
		var region := Vector2i(int(parts[1]), int(parts[2]))
		_ensure_region(region)
		var v = get_village(id)
		if v != null and v.has_method("load_save_data"):
			var raw_saved: Variant = data["villages"][id]
			if raw_saved is Dictionary:
				v.load_save_data(raw_saved)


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
	last_trade_day = 0
	_trade_pairs.clear()
	_spawned = false
	_regions.clear()
	if Economy != null:
		Economy.set_reputation_data({})
