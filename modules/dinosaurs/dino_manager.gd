extends Node
## DinoManager — динозавры (этапы 43.2–43.3, автозагрузка).
##
## Спавнит динозавров по биомам во всех эпохах (ERA_ANY, Q59 — эпохи не трогаем).
## Данные видов — data/dinosaurs/dinosaurs_data.gd, поведение — dino_behaviors.gd.
## Q91: пока dino_behaviors.AGGRESSION_ENABLED = false — все динозавры мирные
## (hostile = false), хищник только смотрит и ходит.
## Модель — через BeastVisual (modules/dinosaurs/dino.gd), пока файла нет — фолбэк.
##
## Сохранение: get_save_data() / load_save_data() — список особей
## (species, позиция, здоровье); после загрузки особи восстанавливаются на места.
## reset_for_new_world() — очистить группу "dinosaur" и спавнить заново.

const DINO_SCENE: String = "res://modules/dinosaurs/dino.tscn"
const DINO_DATA_PATH: String = "res://data/dinosaurs/dinosaurs_data.gd"
const DINO_BEHAVIORS_PATH: String = "res://data/dinosaurs/dino_behaviors.gd"
const SPAWN_SEED_SALT: int = 3
const HERD_RADIUS: float = 6.0
const LONE_RANGE: Array = [1, 3]
const HERD_DEFAULT_RANGE: Array = [2, 4]
const PREDATOR_DEFAULT_RANGE: Array = [6, 10]
const DINO_GROUP: String = "dinosaur"
const NEST_GROUP: String = "dino_nest"
const NEST_SCRIPT_PATH: String = "res://modules/dinosaurs/dino_nest.gd"
const DINO_EGGS_PATH: String = "res://data/dinosaurs/dino_eggs.gd"
const NEST_CHANCE_MIN: float = 0.15
const NEST_OFFSET_MIN: float = 2.0
const NEST_OFFSET_MAX: float = 5.0
const MAX_DINOSAURS_FALLBACK: int = 27
const BIOME_DENSITY_FALLBACK: Dictionary = {
	"herbivore": {"grass": 1.0, "forest": 0.7, "dirt": 0.4, "sand": 0.2},
	"predator": {"forest": 1.0, "grass": 0.6, "stone": 0.5, "dirt": 0.4},
	"scavenger": {"grass": 1.0, "dirt": 0.7, "sand": 0.5, "forest": 0.3},
	"flyer": {"stone": 1.0, "sand": 0.7, "grass": 0.5},
}

var _pending_records: Array = []
var _pending_nests: Array = []
var _restore_nests_pending: bool = false
var _restore_pending: bool = false
var _last_scene_id: int = 0
var _no_place: int = 0
var _name_seq: int = 0
var _nest_seq: int = 0


func _ready() -> void:
	Events.game_loaded.connect(_on_game_loaded)
	call_deferred("_apply_scene_spawn")
	print("DinoManager: динозавры по биомам, без эпохи (ERA_ANY)")


func _process(_delta: float) -> void:
	if get_tree() == null:
		return
	var scene: Node = get_tree().current_scene
	var id: int = scene.get_instance_id() if scene != null else 0
	if id == 0 or id == _last_scene_id:
		return
	_last_scene_id = id
	call_deferred("_apply_scene_spawn")


func _on_game_loaded(_slot: int) -> void:
	call_deferred("_apply_scene_spawn")


func _apply_scene_spawn() -> void:
	if get_tree() == null:
		return
	if not _restore_pending and not _restore_nests_pending and not get_tree().get_nodes_in_group(DINO_GROUP).is_empty():
		return
	apply_spawn()


# ---------------------------------------------------------------- Спавн

## Заспавнить динозавров заново: очищает группу "dinosaur" и расставляет особей.
## Возвращает число заспавненных.
func apply_spawn() -> int:
	if get_tree() == null:
		return 0
	if _restore_pending or _restore_nests_pending:
		var restored_nests: int = 0
		var restored: int = 0
		if _restore_pending:
			_restore_pending = false
			var records: Array = _pending_records.duplicate()
			_pending_records.clear()
			_clear_dinosaurs()
			_clear_nests()
			restored = _restore_records(records)
			restored_nests = _take_pending_nests()
			print("DinoManager: динозавров %d, без места %d" % [restored, _no_place])
		else:
			_clear_nests()
			restored_nests = _take_pending_nests()
		print("DinoManager: гнёзд %d" % restored_nests)
		return restored
	_clear_dinosaurs()
	_clear_nests()
	_pending_records.clear()
	_pending_nests.clear()
	_restore_nests_pending = false
	_no_place = 0
	var dinos: Dictionary = _load_dino_data()
	if dinos.is_empty():
		return 0
	var groups: Dictionary = _species_by_type(dinos)
	var hostile_on: bool = _aggression_enabled()
	var parent: Node3D = _find_creature_parent()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = Terrain.world_seed * 31 + SPAWN_SEED_SALT
	var spawned: int = 0
	var cap: int = _max_dinos()
	var herbs: Array = groups.get("herbivore", [])
	if not herbs.is_empty():
		var hr: Array = _const_array(DINO_DATA_PATH, "SPAWN_HERBIVORE_HERDS", HERD_DEFAULT_RANGE)
		var herds: int = clampi(herbs.size(), int(hr[0]), int(hr[1]))
		for i in range(herds):
			if spawned >= cap:
				break
			var hkey: String = String(herbs[i % herbs.size()])
			spawned += _spawn_herd(hkey, dinos[hkey] as Dictionary, parent, rng, hostile_on, cap - spawned)
	var preds: Array = groups.get("predator", [])
	if not preds.is_empty():
		var pr: Array = _const_array(DINO_DATA_PATH, "SPAWN_PREDATORS", PREDATOR_DEFAULT_RANGE)
		var total: int = rng.randi_range(int(pr[0]), int(pr[1]))
		for i in range(total):
			if spawned >= cap:
				break
			var pkey: String = String(preds[i % preds.size()])
			var pdata: Dictionary = dinos[pkey] as Dictionary
			var pos: Vector3 = _random_meadow(rng, pdata.get("biomes", []), String(pdata.get("type", "predator")))
			if pos == Vector3.ZERO:
				_no_place += 1
				continue
			if _spawn_dino(pkey, pdata, pos, parent, hostile_on) != null:
				spawned += 1
	for rare in ["scavenger", "flyer"]:
		var list: Array = groups.get(rare, [])
		if list.is_empty():
			continue
		var n: int = rng.randi_range(int(LONE_RANGE[0]), int(LONE_RANGE[1]))
		for i in range(n):
			if spawned >= cap:
				break
			var rkey: String = String(list[i % list.size()])
			var rdata: Dictionary = dinos[rkey] as Dictionary
			var rpos: Vector3 = _random_meadow(rng, rdata.get("biomes", []), String(rdata.get("type", rare)))
			if rpos == Vector3.ZERO:
				_no_place += 1
				continue
			if _spawn_dino(rkey, rdata, rpos, parent, hostile_on) != null:
				spawned += 1
	var fill_guard: int = 0
	var fill_idx: int = 0
	while spawned < cap and fill_guard < 80:
		fill_guard += 1
		var pool: Array = preds if (fill_idx % 2 == 0 and not preds.is_empty()) or herbs.is_empty() else herbs
		if pool.is_empty():
			break
		var fkey: String = String(pool[fill_idx % pool.size()])
		fill_idx += 1
		var fdata: Dictionary = dinos[fkey] as Dictionary
		var ftype: String = String(fdata.get("type", "herbivore"))
		var fpos: Vector3 = _random_meadow(rng, fdata.get("biomes", []), ftype)
		if fpos == Vector3.ZERO:
			_no_place += 1
			continue
		if _spawn_dino(fkey, fdata, fpos, parent, hostile_on) != null:
			spawned += 1
	var nests_n: int = _spawn_nests(rng)
	print("DinoManager: динозавров %d, без места %d" % [spawned, _no_place])
	print("DinoManager: гнёзд %d" % nests_n)
	return spawned


func _spawn_herd(key: String, data: Dictionary, parent: Node3D, rng: RandomNumberGenerator, hostile_on: bool, allowed: int = 27) -> int:
	var count: int = mini(maxi(1, int(data.get("herd", 1))), maxi(0, allowed))
	if count <= 0:
		return 0
	var biomes: Array = data.get("biomes", [])
	var dtype: String = String(data.get("type", "herbivore"))
	var center: Vector3 = _random_meadow(rng, biomes, dtype)
	if center == Vector3.ZERO:
		_no_place += count
		return 0
	var n: int = 0
	for i in range(count):
		var pos: Vector3 = center if i == 0 else _offset_pos(rng, center, biomes, dtype)
		if _spawn_dino(key, data, pos, parent, hostile_on, i == 0) != null:
			n += 1
	return n


func _spawn_dino(key: String, d: Dictionary, pos: Vector3, parent: Node3D, hostile_on: bool, leader: bool = false) -> Node3D:
	if pos == Vector3.ZERO or not ResourceLoader.exists(DINO_SCENE):
		return null
	var packed: PackedScene = load(DINO_SCENE) as PackedScene
	if packed == null:
		return null
	var node: Node3D = packed.instantiate() as Node3D
	if node == null:
		return null
	var dtype: String = String(d.get("type", "herbivore"))
	node.name = "Dino_%s_%d" % [key, _name_seq]
	_name_seq += 1
	node.set("species", StringName(key))
	node.set("display_name", String(d.get("name", key)))
	node.set("hostile", hostile_on and (dtype == "predator" or dtype == "scavenger"))
	node.set("max_health", float(d.get("health", 60.0)))
	node.set("damage", float(d.get("damage", 0.0)))
	node.set("sight_radius", float(d.get("sight", 12.0)))
	var drops: Dictionary = {}
	var loot_raw: Dictionary = d.get("loot", {})
	for k in loot_raw.keys():
		drops[String(k)] = int(loot_raw[k])
	node.set("drops", drops)
	var sz: float = float(d.get("size", 1.0))
	node.set("body_color", _color_for(key))
	node.set("beast_length", 1.8 * sz)
	node.set("beast_height", 1.0 * sz)
	node.set("beast_width", 0.8 * sz)
	node.set("wander_radius", 22.0)
	var sp: float = float(d.get("speed", 0.0))
	if sp > 0.0:
		node.set("move_speed", sp)
	if leader:
		node.set_meta("herd_leader", true)
	_parent_add(node, pos, parent)
	return node


func _parent_add(node: Node3D, pos: Vector3, parent: Node3D) -> void:
	var target: Node = parent
	if target == null or not is_instance_valid(target):
		target = get_tree().current_scene if get_tree() != null else null
		if target == null and get_tree() != null:
			target = get_tree().root
	if target == null:
		return
	if target is Node3D:
		node.position = (target as Node3D).global_transform.affine_inverse() * pos
	else:
		node.position = pos
	target.add_child(node)


func _clear_dinosaurs() -> void:
	if get_tree() == null:
		return
	for node in get_tree().get_nodes_in_group(DINO_GROUP):
		if not is_instance_valid(node):
			continue
		var parent: Node = node.get_parent()
		if parent != null:
			parent.remove_child(node)
		node.queue_free()


# ---------------------------------------------------------------- Гнёзда

func _load_egg_nests() -> Dictionary:
	if not ResourceLoader.exists(DINO_EGGS_PATH):
		return {}
	var s: Script = load(DINO_EGGS_PATH) as Script
	if s == null:
		return {}
	var inst: RefCounted = s.new() as RefCounted
	if inst == null or not inst.has_method("get_nests"):
		return {}
	var d: Variant = inst.call("get_nests")
	if typeof(d) != TYPE_DICTIONARY:
		return {}
	return d as Dictionary


func _make_nest(type_id: String, species: String, pos: Vector3, parent: Node3D, eggs_max: int, eggs_left: int, respawn_s: float, timer: float) -> Node3D:
	if pos == Vector3.ZERO or not ResourceLoader.exists(NEST_SCRIPT_PATH):
		return null
	var s: Script = load(NEST_SCRIPT_PATH) as Script
	if s == null:
		return null
	var node: Node3D = Node3D.new()
	node.set_script(s)
	node.name = "DinoNest_%s_%d" % [species, _nest_seq]
	_nest_seq += 1
	node.call("setup", type_id, species, eggs_max, eggs_left, respawn_s, timer)
	_parent_add(node, pos, parent)
	return node


func _spawn_nests(rng: RandomNumberGenerator) -> int:
	if get_tree() == null:
		return 0
	var nest_defs: Dictionary = _load_egg_nests()
	if nest_defs.is_empty():
		return 0
	var dinos: Dictionary = _load_dino_data()
	if dinos.is_empty():
		return 0
	var parent: Node3D = _find_creature_parent()
	var by_species: Dictionary = {}
	for node in get_tree().get_nodes_in_group(DINO_GROUP):
		if node == null or not is_instance_valid(node) or not (node is Node3D):
			continue
		var sp_v: Variant = node.get("species")
		if sp_v == null:
			continue
		var sp: String = String(sp_v)
		if not by_species.has(sp):
			by_species[sp] = []
		(by_species[sp] as Array).append(node as Node3D)
	var total: int = 0
	for key in dinos.keys():
		var sp: String = String(key)
		var d: Dictionary = dinos[key] as Dictionary
		var type_id: String = String(d.get("type", "herbivore"))
		if not nest_defs.has(type_id):
			continue
		var nd: Dictionary = nest_defs[type_id] as Dictionary
		var chance: float = maxf(float(d.get("nest_chance", 0.0)), float(nd.get("nest_chance", 0.0)))
		chance = clampf(chance, NEST_CHANCE_MIN, 1.0)
		var hosts: Array = by_species.get(sp, []) as Array
		if hosts.is_empty():
			continue
		var count: int = hosts.size()
		var is_pred: bool = type_id == "predator"
		var made_here: int = 0
		for i in range(count):
			if rng.randf() >= chance:
				continue
			if is_pred and made_here >= 1:
				break
			var host: Node3D = hosts[i % hosts.size()] as Node3D
			var hpos: Vector3 = host.global_position if host.is_inside_tree() else host.position
			var pos: Vector3 = Vector3.ZERO
			for attempt in range(6):
				var ang: float = rng.randf() * TAU
				var r: float = rng.randf_range(NEST_OFFSET_MIN, NEST_OFFSET_MAX)
				var x: float = hpos.x + cos(ang) * r
				var z: float = hpos.z + sin(ang) * r
				var mask: float = Terrain.river_mask_at(x, z)
				if mask > 0.1:
					continue
				var h: float = Terrain.height_with_mask(x, z, mask)
				if h <= 0.05:
					continue
				pos = Vector3(x, h, z)
				break
			if pos == Vector3.ZERO:
				pos = hpos
			var eggs_range: Variant = nd.get("eggs_per_nest", [1, 2])
			var emax: int = 2
			if typeof(eggs_range) == TYPE_ARRAY and (eggs_range as Array).size() >= 2:
				var arr: Array = eggs_range as Array
				emax = maxi(1, rng.randi_range(int(arr[0]), int(arr[1])))
			elif typeof(eggs_range) == TYPE_INT or typeof(eggs_range) == TYPE_FLOAT:
				emax = maxi(1, int(eggs_range))
			var respawn_s: float = float(nd.get("respawn_seconds", 300.0))
			if _make_nest(type_id, sp, pos, parent, emax, emax, respawn_s, 0.0) != null:
				total += 1
				made_here += 1
	return total


func _clear_nests() -> void:
	if get_tree() == null:
		return
	for node in get_tree().get_nodes_in_group(NEST_GROUP):
		if not is_instance_valid(node):
			continue
		var parent: Node = node.get_parent()
		if parent != null:
			parent.remove_child(node)
		node.queue_free()


func _take_pending_nests() -> int:
	var nests: Array = _pending_nests.duplicate()
	_pending_nests.clear()
	_restore_nests_pending = false
	if nests.is_empty():
		return 0
	return _restore_nests(nests)


func _restore_nests(records: Array) -> int:
	if get_tree() == null:
		return 0
	if not ResourceLoader.exists(NEST_SCRIPT_PATH):
		return 0
	var parent: Node3D = _find_creature_parent()
	var nest_defs: Dictionary = _load_egg_nests()
	var restored: int = 0
	for item in records:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var rec: Dictionary = item as Dictionary
		var type_id: String = String(rec.get("type_id", "herbivore"))
		var sp: String = String(rec.get("species", ""))
		if sp == "":
			continue
		var p: Variant = rec.get("pos", null)
		if typeof(p) != TYPE_ARRAY or (p as Array).size() < 3:
			continue
		var pos: Vector3 = Vector3(float((p as Array)[0]), float((p as Array)[1]), float((p as Array)[2]))
		var nd: Dictionary = nest_defs.get(type_id, {}) as Dictionary
		var emax: int = maxi(1, int(rec.get("eggs_max", 2)))
		var eleft: int = clampi(int(rec.get("eggs_left", emax)), 0, emax)
		var respawn_s: float = float(nd.get("respawn_seconds", 300.0))
		var timer: float = maxf(0.0, float(rec.get("timer", 0.0)))
		var node: Node3D = Node3D.new()
		node.set_script(load(NEST_SCRIPT_PATH) as Script)
		node.name = "DinoNest_%s_%d" % [sp, _nest_seq]
		_nest_seq += 1
		node.call("setup", type_id, sp, emax, eleft, respawn_s, timer)
		_parent_add(node, pos, parent)
		restored += 1
	return restored


func _find_creature_parent() -> Node3D:
	if get_tree() == null:
		return null
	var scene: Node = get_tree().current_scene
	if scene != null:
		var w: Node = scene.get_node_or_null("World/Creatures")
		if w is Node3D:
			return w as Node3D
	return null


# ---------------------------------------------------------------- Данные

func _load_dino_data() -> Dictionary:
	if not ResourceLoader.exists(DINO_DATA_PATH):
		return {}
	var s: Script = load(DINO_DATA_PATH) as Script
	if s == null:
		return {}
	var inst: RefCounted = s.new() as RefCounted
	if inst == null or not inst.has_method("get_dinosaurs"):
		return {}
	var d: Variant = inst.call("get_dinosaurs")
	if typeof(d) != TYPE_DICTIONARY:
		return {}
	return d as Dictionary


func get_species_desc(species: String) -> String:
	var dinos: Dictionary = _load_dino_data()
	var d: Dictionary = dinos.get(species, {}) as Dictionary
	return String(d.get("desc", ""))


func _species_by_type(dinos: Dictionary) -> Dictionary:
	var groups: Dictionary = {}
	for key in dinos.keys():
		var d: Dictionary = dinos[key] as Dictionary
		var t: String = String(d.get("type", "herbivore"))
		if not groups.has(t):
			groups[t] = []
		(groups[t] as Array).append(String(key))
	return groups


func _const_array(path: String, const_name: String, fallback: Array) -> Array:
	if not ResourceLoader.exists(path):
		return fallback
	var s: Script = load(path) as Script
	if s == null:
		return fallback
	var v: Variant = s.get_script_constant_map().get(const_name, fallback)
	if typeof(v) == TYPE_ARRAY and (v as Array).size() >= 2:
		return v as Array
	return fallback


func _aggression_enabled() -> bool:
	if not ResourceLoader.exists(DINO_BEHAVIORS_PATH):
		return false
	var s: Script = load(DINO_BEHAVIORS_PATH) as Script
	if s == null:
		return false
	return bool(s.get_script_constant_map().get("AGGRESSION_ENABLED", false))


func _color_for(key: String) -> Color:
	var h: int = absi(key.hash())
	var hue: float = float(h % 360) / 360.0
	var sat: float = 0.34 if h % 3 == 0 else 0.46
	return Color.from_hsv(hue, sat, 0.62)


func _max_dinos() -> int:
	var s: Script = load(DINO_DATA_PATH) as Script if ResourceLoader.exists(DINO_DATA_PATH) else null
	if s != null:
		var v: Variant = s.get_script_constant_map().get("MAX_DINOSAURS", MAX_DINOSAURS_FALLBACK)
		if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT:
			return maxi(1, int(v))
	return MAX_DINOSAURS_FALLBACK


func _biome_density() -> Dictionary:
	var s: Script = load(DINO_DATA_PATH) as Script if ResourceLoader.exists(DINO_DATA_PATH) else null
	if s != null:
		var v: Variant = s.get_script_constant_map().get("BIOME_DENSITY", null)
		if typeof(v) == TYPE_DICTIONARY and not (v as Dictionary).is_empty():
			return v as Dictionary
	return BIOME_DENSITY_FALLBACK


func _density_for(dtype: String, biome: String) -> float:
	var table: Dictionary = _biome_density()
	var row: Variant = table.get(dtype, null)
	if typeof(row) != TYPE_DICTIONARY:
		return 0.0
	return clampf(float((row as Dictionary).get(biome, 0.0)), 0.0, 1.0)


func _random_meadow(rng: RandomNumberGenerator, biomes: Array = [], dtype: String = "") -> Vector3:
	var cx: float = 13.0
	var cz: float = 13.0
	if Terrain.spawn_center != Vector3.ZERO:
		cx = Terrain.spawn_center.x
		cz = Terrain.spawn_center.z
	for attempt in range(200):
		var ang: float = rng.randf() * TAU
		var r: float = sqrt(rng.randf_range(24.0 * 24.0, 330.0 * 330.0))
		var x: float = cx + cos(ang) * r
		var z: float = cz + sin(ang) * r
		if Vector2(x - cx, z - cz).length() <= 24.0:
			continue
		var mask: float = Terrain.river_mask_at(x, z)
		if mask > 0.1:
			continue
		var h: float = Terrain.height_with_mask(x, z, mask)
		if h <= 0.05:
			continue
		var b: String = Terrain.biome_at_moisture(x, z, h, Terrain.moisture_at(x, z))
		if b == "water" or b == "river":
			continue
		if not biomes.is_empty() and not (b in biomes):
			continue
		if dtype != "":
			var dens: float = _density_for(dtype, b)
			if dens <= 0.0 or rng.randf() >= dens:
				continue
		return Vector3(x, h, z)
	return Vector3.ZERO


func _offset_pos(rng: RandomNumberGenerator, center: Vector3, biomes: Array = [], dtype: String = "") -> Vector3:
	for attempt in range(8):
		var ang: float = rng.randf() * TAU
		var r: float = rng.randf_range(1.5, HERD_RADIUS)
		var x: float = center.x + cos(ang) * r
		var z: float = center.z + sin(ang) * r
		var mask: float = Terrain.river_mask_at(x, z)
		if mask > 0.1:
			continue
		var h: float = Terrain.height_with_mask(x, z, mask)
		if h <= 0.05:
			continue
		var b: String = Terrain.biome_at_moisture(x, z, h, Terrain.moisture_at(x, z))
		if b == "water" or b == "river":
			continue
		if not biomes.is_empty() and not (b in biomes):
			continue
		if dtype != "":
			var dens: float = _density_for(dtype, b)
			if dens <= 0.0 or rng.randf() >= dens:
				continue
		return Vector3(x, h, z)
	return center


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	var list: Array = []
	if get_tree() != null:
		for node in get_tree().get_nodes_in_group(DINO_GROUP):
			if not is_instance_valid(node) or not (node is Node3D):
				continue
			if node.is_queued_for_deletion():
				continue
			var sp_v: Variant = node.get("species")
			var sp: String = String(sp_v) if sp_v != null else ""
			if sp == "":
				continue
			var hp: float = 0.0
			var hv: Variant = node.get("health")
			if hv != null:
				hp = float(hv)
			var tmd: bool = false
			var tvv: Variant = node.get("tamed")
			if tvv != null:
				tmd = bool(tvv)
			var n3: Node3D = node as Node3D
			var pos: Vector3 = n3.global_position if n3.is_inside_tree() else n3.position
			list.append({
				"species": sp,
				"position": [pos.x, pos.y, pos.z],
				"health": hp,
				"tamed": tmd,
			})
	return {"dinosaurs": list, "nests": _nests_save_list()}


func _nests_save_list() -> Array:
	var out: Array = []
	if get_tree() == null:
		return out
	for node in get_tree().get_nodes_in_group(NEST_GROUP):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		if node.is_queued_for_deletion():
			continue
		var n3: Node3D = node as Node3D
		var pos: Vector3 = n3.global_position if n3.is_inside_tree() else n3.position
		var tv: Variant = node.get("type_id")
		var sv: Variant = node.get("species")
		var em: Variant = node.get("eggs_max")
		var el: Variant = node.get("eggs_left")
		var tm: Variant = node.get("_timer")
		out.append({
			"type_id": String(tv) if tv != null else "herbivore",
			"species": String(sv) if sv != null else "",
			"pos": [pos.x, pos.y, pos.z],
			"eggs_max": int(em) if em != null else 2,
			"eggs_left": int(el) if el != null else 0,
			"timer": float(tm) if tm != null else 0.0,
		})
	return out


func load_save_data(data: Dictionary) -> void:
	if data.is_empty():
		return
	_pending_records = []
	var raw: Variant = data.get("dinosaurs", [])
	if typeof(raw) == TYPE_ARRAY:
		for item in (raw as Array):
			if typeof(item) == TYPE_DICTIONARY:
				_pending_records.append(item as Dictionary)
	_restore_pending = not _pending_records.is_empty()
	_pending_nests = []
	var raw_n: Variant = data.get("nests", [])
	if typeof(raw_n) == TYPE_ARRAY:
		for item in (raw_n as Array):
			if typeof(item) == TYPE_DICTIONARY:
				_pending_nests.append(item as Dictionary)
	_restore_nests_pending = not _pending_nests.is_empty()
	if (_restore_pending or _restore_nests_pending) and is_inside_tree():
		call_deferred("_apply_scene_spawn")


func _restore_records(records: Array) -> int:
	_no_place = 0
	var dinos: Dictionary = _load_dino_data()
	var hostile_on: bool = _aggression_enabled()
	var parent: Node3D = _find_creature_parent()
	var restored: int = 0
	for item in records:
		var rec: Dictionary = item as Dictionary
		var key: String = String(rec.get("species", ""))
		if key == "" or not dinos.has(key):
			continue
		var d: Dictionary = dinos[key] as Dictionary
		var p: Variant = rec.get("position", null)
		if typeof(p) != TYPE_ARRAY or (p as Array).size() < 3:
			continue
		var px: float = float((p as Array)[0])
		var py: float = float((p as Array)[1])
		var pz: float = float((p as Array)[2])
		var node: Node3D = _spawn_dino(key, d, Vector3(px, py, pz), parent, hostile_on)
		if node == null:
			continue
		if node.has_method("load_save_data") and is_instance_valid(node):
			var h: float = float(rec.get("health", -1.0))
			if h > 0.0:
				node.call("load_save_data", {
					"position": [px, py, pz],
					"health": h,
					"alive": true,
					"species": key,
				})
		if bool(rec.get("tamed", false)):
			node.set("tamed", true)
			var owner_node: Node = get_tree().get_first_node_in_group("player") if get_tree() != null else null
			node.set("tame_owner", owner_node)
			node.set("hostile", false)
			node.remove_from_group("hostile_creature")
			node.add_to_group("friendly_creature")
			node.set("_home", Vector3(px, py, pz))
		restored += 1
	return restored


## Сброс к началу игры: очистить динозавров и забыть отложенное восстановление.
func reset_for_new_world() -> void:
	_restore_pending = false
	_pending_records.clear()
	_pending_nests.clear()
	_restore_nests_pending = false
	_no_place = 0
	_clear_dinosaurs()
	_clear_nests()


func get_dino_count() -> int:
	if get_tree() == null:
		return 0
	var n: int = 0
	for node in get_tree().get_nodes_in_group(DINO_GROUP):
		if is_instance_valid(node) and not node.is_queued_for_deletion():
			n += 1
	return n
