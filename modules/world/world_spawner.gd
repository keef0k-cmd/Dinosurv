class_name WorldSpawner
extends Node3D
## Расставляет ресурсы по чанкам детерминированно: хеш-RNG от (coord, world_seed).
## Леса, одиночные деревья, камни, руда, мелкие ресурсы (палочки, малые камни,
## лианы с ягодами, трава, кремень).
##
## Каждая точка привязана к своему чанку: при загрузке чанка Terrain шлёт
## chunk_loaded → spawn_chunk(coord, self); при выгрузке chunk_unloaded →
## despawn_chunk(coord). Позиции не хранятся: одно и то же зерно и координата
## всегда дают одну и ту же точку. Состояние изменённых узлов (сколько осталось,
## таймер) копится в override-словаре {chunk_key: {point_id: state}} и
## применяется при повторном появлении чанка.
##
## Плотность берётся из @export-счётчиков на площадь континента:
## per_chunk = count * CHUNK_SIZE² * dry / (PI * island_radius²),
## где dry — доля сухих клеток чанка (вода ресурсы не получает).
## island_radius, inner_clear_radius и стартовый набор применяются только к
## чанку старта; остальные чанки без ограничения острова.
##
## Стартовый набор у стоянки — кольцом [starter_min_radius, starter_max_radius]
## вокруг spawn_center, своим зерном (world_seed + 7).

signal chunk_spawned(coord: Vector2i, nodes: Array)
signal chunk_despawned(coord: Vector2i)

const TREE_SCENE: String = "res://modules/resources/tree.tscn"
const TREE_PINE_SCENE: String = "res://modules/resources/tree_pine.tscn"
const ROCK_SCENE: String = "res://modules/resources/rock.tscn"
const GATHER_SCENE: String = "res://modules/resources/gatherable.tscn"
const IRON_SCENE: String = "res://modules/resources/iron_rock.tscn"
const CHUNK_SIZE: float = WorldGenConfig.CHUNK_SIZE
const STARTER_POINT_BASE: int = 100000
const DRY_CELLS: int = 16
const DRY_STEP: float = CHUNK_SIZE / float(DRY_CELLS)
const CHUNK_MARGIN: float = 0.5
const SPAWN_BUDGET_US: int = 9000
const PLACE_EMA_MIN_US: int = 300
const PLACE_EMA_MAX_US: int = 2000
const PLACE_GUARD_MIN_US: int = 1500
const PLACE_GUARD_MAX_US: int = 4500
const PREPARE_EMA_MIN_US: int = 1500
const PREPARE_EMA_MAX_US: int = 3500
const PREPARE_GUARD_MIN_US: int = 3000
const PREPARE_GUARD_MAX_US: int = 7000
const MAX_OBJECTS: int = 3200
const PLACE_MAX_COUNT: int = 24
const SUMMARY_INTERVAL_US: int = 5000000
const ZONES_REFRESH_MS: int = 1000
const POPULATION_DATA: Script = preload("res://data/world/population_data.gd")
const FOREST_FAR: Script = preload("res://modules/world/forest_far.gd")
## Отдельные лимиты групп (Q64 MAX_TOTAL_NPCS, Q63 MAX_VILLAGES_TOTAL).
const MAX_NPC_OBJECTS: int = POPULATION_DATA.MAX_TOTAL_NPCS
const MAX_VILLAGE_OBJECTS: int = POPULATION_DATA.MAX_VILLAGES_TOTAL
## Плотность «настоящих» пучков травы по биому: доля от плотности леса/луга.
## Реки и вода не входят вовсе; песок/снег/камень — редкие низкие пучки.
const GRASS_BIOME_DENSITY: Dictionary = {
	"forest": 1.0,
	"grass": 1.0,
	"dirt": 0.7,
	"stone": 0.3,
	"sand": 0.25,
	"snow": 0.15,
}
## Цветы в сухих биомах: открытый луг и лес, немного на грунте.
const FLOWER_BIOME_DENSITY: Dictionary = {
	"forest": 1.0,
	"grass": 1.0,
	"dirt": 0.5,
}

## Простая сетка-«корзина» для быстрой проверки расстояний между объектами.
class _Grid:
	var cell: float = 2.0
	var _cells: Dictionary = {}

	func _init(cell_size: float) -> void:
		cell = maxf(0.5, cell_size)

	func _key(ix: int, iz: int) -> int:
		return (ix + 100000) * 2000003 + (iz + 100000)

	func is_free(pos: Vector3, radius: float) -> bool:
		var reach: int = int(ceil(radius / cell))
		var cx: int = int(floor(pos.x / cell))
		var cz: int = int(floor(pos.z / cell))
		var r2: float = radius * radius
		for ix in range(cx - reach, cx + reach + 1):
			for iz in range(cz - reach, cz + reach + 1):
				var arr: Variant = _cells.get(_key(ix, iz))
				if arr == null:
					continue
				for raw in arr:
					var p: Vector3 = raw
					var dx: float = p.x - pos.x
					var dz: float = p.z - pos.z
					if dx * dx + dz * dz < r2:
						return false
		return true

	func add(pos: Vector3) -> void:
		var k: int = _key(int(floor(pos.x / cell)), int(floor(pos.z / cell)))
		if not _cells.has(k):
			_cells[k] = []
		_cells[k].append(pos)


@export_group("Размер континента")
## Радиус, по которому расселяются ресурсы. Земля (Ground) чуть больше — 390 м.
@export var island_radius: float = 385.0
@export var inner_clear_radius: float = 6.0

@export_group("Леса")
## Сколько чащ (лесов) растёт на континенте.
@export var forest_count: int = 50
## Деревьев в одной чаще.
@export var trees_per_forest: int = 12
## Радиус одной чащи вокруг её центра.
@export var forest_radius: float = 20.0
## Минимальное расстояние между деревьями в чаще.
@export var forest_tree_spacing: float = 2.3

@export_group("Сколько чего растёт")
## Одиночные деревья между лесами.
@export var tree_count: int = 450
@export var rock_count: int = 240
@export var sticks_count: int = 200
@export var small_stone_count: int = 200
@export var vine_count: int = 170
@export var iron_count: int = 60
@export var herb_count: int = 150

@export_group("Стартовый набор у стоянки")
## Мелкие ресурсы вокруг точки появления: чтобы в первые минуты было что
## собрать руками. Ставится отдельным зерном мира не меняет.
@export var starter_cluster: bool = true
@export var starter_min_radius: float = 7.0
@export var starter_max_radius: float = 22.0
@export var starter_sticks: int = 5
@export var starter_small_stones: int = 6
@export var starter_vines: int = 5
@export var starter_herbs: int = 4
## Первая эпоха: кремень и несколько камней с киркой рядом со стоянкой.
@export var starter_flints: int = 3
## Сколько «кремешковых» камней поставить по континенту (добываются киркой или руками).
@export var flint_count: int = 110
@export_group("Подлесок и кусты")
@export var undergrowth_count: int = 1200
@export var undergrowth_spacing: float = 1.5
@export var bush_count: int = 700
@export var flower_count: int = 2400

@export_group("Мир")
## Зерно генерации. Одно и то же зерно — один и тот же континент.
## Поменяйте число, чтобы получить другой мир.
@export var world_seed: int = 20260101

var _clear_zones: Array = []
var _loaded_chunks: Dictionary = {}
var _overrides: Dictionary = {}
var _seed_seen: int = 0
var _suppress_capture: bool = false
var _announced: bool = false
var _spawn_queue: Array[Vector2i] = []
var _spawn_active: Dictionary = {}
var _spawn_job: Dictionary = {}
var _announce_pending: bool = false
var _spawned_total: int = 0
var _spawned_npc: int = 0
var _spawned_village: int = 0
var _spawned_decor: int = 0
var _over_limit_count: int = 0
var _summary_total: int = 0
var _summary_over: int = 0
var _scene_cache: Dictionary = {}
var _flora_cache: Dictionary = {}
var _clear_zones_usec: int = 0
var _sum_prepare_us: int = 0
var _sum_place_us: int = 0
var _place_unit_us: int = 600
var _prepare_ema_us: int = 0
var _budget_over: int = 0
var _budget_over_single: int = 0
var _chunks_spawned: int = 0
var _summary_usec: int = 0
var _pop_data: RefCounted = null
var _pop_logged: bool = false
var _suppress_after_respawn: bool = false
var _forest_far: Node3D = null


func _ready() -> void:
	add_to_group("saveable")
	_refresh_clear_zones(true)
	_refresh_population_log()
	_seed_seen = _seed_value()
	_forest_far = FOREST_FAR.new() as Node3D
	if _forest_far != null:
		_forest_far.name = "ForestFar"
		add_child(_forest_far)
		chunk_spawned.connect(Callable(_forest_far, "on_chunk_spawned"))
		chunk_despawned.connect(Callable(_forest_far, "on_chunk_despawned"))
	var terrain_node: Node = get_tree().get_first_node_in_group("terrain")
	if terrain_node != null:
		if terrain_node.has_signal("chunk_loaded") and not terrain_node.is_connected("chunk_loaded", Callable(self, "_on_chunk_loaded")):
			terrain_node.connect("chunk_loaded", Callable(self, "_on_chunk_loaded"))
		if terrain_node.has_signal("chunk_unloaded") and not terrain_node.is_connected("chunk_unloaded", Callable(self, "_on_chunk_unloaded")):
			terrain_node.connect("chunk_unloaded", Callable(self, "_on_chunk_unloaded"))
		if terrain_node.has_method("loaded_coords"):
			for raw_coord in (terrain_node.call("loaded_coords") as Array):
				spawn_chunk(raw_coord as Vector2i, self)
	if not _loaded_chunks.is_empty():
		_announce_loaded()
	set_process(false)


func _process(_delta: float) -> void:
	if _announce_pending:
		_announce_pending = false
		if _spawn_job.is_empty() and _spawn_queue.is_empty():
			set_process(false)
			var full: int = (2 * WorldGenConfig.LOAD_RADIUS + 1) * (2 * WorldGenConfig.LOAD_RADIUS + 1)
			if _loaded_chunks.size() == full:
				_announce_loaded()
			return
	var t0: int = Time.get_ticks_usec()
	_refresh_clear_zones(false)
	_refresh_population_log()
	var placed: int = 0
	if not _spawn_job.is_empty() and _loaded_chunks.has(_spawn_job["coord"] as Vector2i):
		_spawn_cancel()
	if _spawn_job.is_empty():
		while not _spawn_queue.is_empty():
			var coord: Vector2i = _spawn_queue.pop_front()
			if _loaded_chunks.has(coord):
				_spawn_active.erase(coord)
				continue
			var tp: int = Time.get_ticks_usec()
			_spawn_job = _spawn_prepare(coord, self)
			var prep_us: int = Time.get_ticks_usec() - tp
			_sum_prepare_us += prep_us
			_prepare_ema_us = int(float(_prepare_ema_us) * 0.75 + float(prep_us) * 0.25)
			break
	else:
		var guard: int = _budget_guard_us(_place_unit_us, PLACE_EMA_MIN_US, PLACE_EMA_MAX_US, PLACE_GUARD_MIN_US, PLACE_GUARD_MAX_US)
		var budget: int = SPAWN_BUDGET_US - guard - (Time.get_ticks_usec() - t0)
		if budget > 0:
			var unit_us: int = maxi(1, _place_unit_us) * 2
			var count: int = clampi(int(float(budget) / float(unit_us)), 1, PLACE_MAX_COUNT)
			var i_before: int = int(_spawn_job["index"])
			var tq: int = Time.get_ticks_usec()
			_spawn_place(_spawn_job, budget, count)
			_sum_place_us += Time.get_ticks_usec() - tq
			placed = int(_spawn_job["index"]) - i_before
		if int(_spawn_job["index"]) >= (_spawn_job["pts"] as Array).size():
			var done: Vector2i = _spawn_job["coord"] as Vector2i
			_loaded_chunks[done] = _spawn_job["nodes"]
			_chunks_spawned += 1
			chunk_spawned.emit(done, _spawn_job["nodes"] as Array)
			_spawn_active.erase(done)
			_spawn_job = {}
	var elapsed: int = Time.get_ticks_usec() - t0
	if elapsed >= SPAWN_BUDGET_US:
		if placed == 1:
			_budget_over_single += 1
		else:
			_budget_over += 1
	_log_summary(false)
	if _spawn_job.is_empty() and _spawn_queue.is_empty():
		if _suppress_after_respawn:
			_suppress_after_respawn = false
			_suppress_capture = false
		_announce_pending = true


func _spawn_cancel() -> void:
	if _spawn_job.is_empty():
		return
	for raw in (_spawn_job["nodes"] as Array):
		_release_budget_node(raw)
		if raw != null and is_instance_valid(raw):
			var node: Node = raw as Node
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.queue_free()
	_spawn_job = {}


## Печатает сводку по загруженным чанкам один раз за запуск.
func _announce_loaded() -> void:
	if _announced:
		return
	_announced = true
	print("WorldSpawner: объектов в загруженных чанках: %d, чанков: %d" % [
		get_spawned_count(), _loaded_chunks.size()
	])
	_log_summary(true)


func _log_summary(force: bool) -> void:
	if _chunks_spawned <= 0:
		return
	var now: int = Time.get_ticks_usec()
	if not force and now - _summary_usec < SUMMARY_INTERVAL_US:
		return
	if not force and _spawned_total == _summary_total and _over_limit_count == _summary_over:
		return
	_summary_usec = now
	_summary_total = _spawned_total
	_summary_over = _over_limit_count
	print("WorldSpawner: сводка — чанков %d, объектов %d/%d (нпс %d, деревень %d, декор %d), отказов по лимиту %d, prepare %d us, place %d us, превышений бюджета %d, одиночных %d" % [
		_loaded_chunks.size(), _spawned_total, MAX_OBJECTS, _spawned_npc, _spawned_village, _spawned_decor, _over_limit_count,
		_sum_prepare_us, _sum_place_us, _budget_over, _budget_over_single
	])


func _refresh_clear_zones(force: bool) -> void:
	var now_ms: int = Time.get_ticks_msec()
	if not force and _clear_zones_usec > 0 and now_ms - _clear_zones_usec < ZONES_REFRESH_MS:
		return
	_clear_zones_usec = now_ms
	_clear_zones = _collect_clear_zones()


func _refresh_population_log() -> void:
	if _pop_logged:
		return
	_pop_logged = true
	if _pop_data == null:
		_pop_data = POPULATION_DATA.new()
	if _pop_data == null:
		return
	print("WorldSpawner: население — %s" % String(_pop_data.call("describe")))


func _exit_tree() -> void:
	_spawn_cancel()
	_loaded_chunks.clear()
	_overrides.clear()
	_clear_zones = []
	_spawn_queue.clear()
	_spawn_active.clear()
	_spawn_job = {}
	_announced = false
	_announce_pending = false
	_seed_seen = 0
	_suppress_capture = false
	_suppress_after_respawn = false
	_spawned_total = 0
	_spawned_npc = 0
	_spawned_village = 0
	_spawned_decor = 0
	_over_limit_count = 0
	_scene_cache.clear()
	_flora_cache.clear()
	_clear_zones_usec = 0
	_sum_prepare_us = 0
	_sum_place_us = 0
	_place_unit_us = 600
	_prepare_ema_us = 0
	_budget_over = 0
	_budget_over_single = 0
	_chunks_spawned = 0
	_summary_usec = 0
	_summary_total = 0
	_summary_over = 0
	set_process(false)


func _on_chunk_loaded(coord: Vector2i) -> void:
	if _loaded_chunks.has(coord) or _spawn_active.has(coord):
		return
	_spawn_active[coord] = true
	_spawn_queue.append(coord)
	set_process(true)


func _on_chunk_unloaded(coord: Vector2i) -> void:
	despawn_chunk(coord)


## Зерно мира: Terrain.world_seed, если в @export не задано своё (не default).
func _seed_value() -> int:
	if world_seed != 0 and world_seed != WorldGenConfig.DEFAULT_SEED:
		return world_seed
	return Terrain.world_seed


func _coord_from_save_key(raw_key: Variant) -> Vector2i:
	if typeof(raw_key) == TYPE_VECTOR2I:
		return raw_key as Vector2i
	var parts: PackedStringArray = String(raw_key).split(":")
	if parts.size() != 2:
		return Vector2i.ZERO
	return Vector2i(int(parts[0]), int(parts[1]))


func _start_coord() -> Vector2i:
	var sc: Vector3 = Terrain.spawn_center
	return Vector2i(floori(sc.x / CHUNK_SIZE), floori(sc.z / CHUNK_SIZE))


func _dist_to_spawn(pos: Vector3) -> float:
	var sc: Vector3 = Terrain.spawn_center
	return Vector2(pos.x - sc.x, pos.z - sc.z).length()


## Хеш-RNG подпотока чанка: зависит от (coord, world_seed, stream).
func _chunk_rng(coord: Vector2i, stream: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([coord.x, coord.y, _seed_value(), stream])
	return rng


## Сколько объектов этой группы должно попасть в один чанк:
## count * площадь_чанка * dry / площадь_континента; дробная часть — вероятностно.
func _per_chunk(count: int, rng: RandomNumberGenerator, dry: float) -> int:
	if count <= 0 or dry <= 0.0:
		return 0
	var area_island: float = PI * island_radius * island_radius
	if area_island <= 0.0:
		return 0
	var exact: float = float(count) * CHUNK_SIZE * CHUNK_SIZE * dry / area_island
	var n: int = int(floor(exact))
	if rng.randf() < exact - float(n):
		n += 1
	return n


## Сухая ли точка (вода — h <= 0.05 вне ровного центра у стоянки).
func _is_dry(x: float, z: float) -> bool:
	var mask: float = Terrain.river_mask_at(x, z)
	if mask > 0.1:
		return false
	var h: float = Terrain.height_with_mask(x, z, mask)
	if h > 0.05:
		return true
	var sc: Vector3 = Terrain.spawn_center
	var dx: float = x - sc.x
	var dz: float = z - sc.z
	return dx * dx + dz * dz <= Terrain.FLAT_RADIUS * Terrain.FLAT_RADIUS


## Маска сухих клеток чанка (DRY_CELLS × DRY_CELLS): быстро отсекает воду
## и даёт долю суши для плотности.
func _dry_cells(coord: Vector2i) -> PackedInt32Array:
	var cells: PackedInt32Array = PackedInt32Array()
	var ox: float = float(coord.x) * CHUNK_SIZE
	var oz: float = float(coord.y) * CHUNK_SIZE
	for iz in DRY_CELLS:
		for ix in DRY_CELLS:
			var x: float = ox + (float(ix) + 0.5) * DRY_STEP
			var z: float = oz + (float(iz) + 0.5) * DRY_STEP
			if _is_dry(x, z):
				cells.append(iz * DRY_CELLS + ix)
	return cells


## Спавн всех ресурсов чанка coord под parent (по умолчанию — сам спавнер).
func spawn_chunk(coord: Vector2i, parent: Node = null) -> void:
	if _loaded_chunks.has(coord):
		return
	var tp: int = Time.get_ticks_usec()
	var job: Dictionary = _spawn_prepare(coord, parent)
	_sum_prepare_us += Time.get_ticks_usec() - tp
	var tq: int = Time.get_ticks_usec()
	_spawn_place_all(job)
	_sum_place_us += Time.get_ticks_usec() - tq
	_loaded_chunks[coord] = job["nodes"]
	_chunks_spawned += 1
	chunk_spawned.emit(coord, job["nodes"] as Array)
	_log_summary(false)


func _spawn_prepare(coord: Vector2i, parent: Node = null) -> Dictionary:
	_refresh_clear_zones(false)
	var seed_value: int = _seed_value()
	if _seed_seen != seed_value:
		_seed_seen = seed_value
		_overrides.clear()
	var host: Node = parent
	if host == null or not is_instance_valid(host):
		host = self
	var start_chunk: bool = coord == _start_coord()
	var dry_cells: PackedInt32Array = _dry_cells(coord)
	var dry: float = float(dry_cells.size()) / float(DRY_CELLS * DRY_CELLS)
	var pts: Array = []
	if dry > 0.0:
		_collect_forests(_chunk_rng(coord, 0), coord, start_chunk, pts, dry_cells, dry)
		_collect_group(_chunk_rng(coord, 2), ROCK_SCENE, "Rock", rock_count, 3.5, &"", null, pts, coord, start_chunk, dry_cells, dry)
		_collect_group(_chunk_rng(coord, 3), IRON_SCENE, "IronRock", iron_count, 6.0, &"", null, pts, coord, start_chunk, dry_cells, dry)
		_collect_group(_chunk_rng(coord, 4), GATHER_SCENE, "Sticks", sticks_count, 1.8, &"sticks", null, pts, coord, start_chunk, dry_cells, dry)
		_collect_group(_chunk_rng(coord, 5), GATHER_SCENE, "SmallStone", small_stone_count, 1.8, &"small_stone", null, pts, coord, start_chunk, dry_cells, dry)
		_collect_group(_chunk_rng(coord, 6), GATHER_SCENE, "Flint", flint_count, 2.4, &"flint", null, pts, coord, start_chunk, dry_cells, dry)
		_collect_group(_chunk_rng(coord, 7), GATHER_SCENE, "Vine", vine_count, 2.0, &"vine", null, pts, coord, start_chunk, dry_cells, dry)
		_collect_group(_chunk_rng(coord, 8), GATHER_SCENE, "Herb", herb_count, 1.6, &"herb", null, pts, coord, start_chunk, dry_cells, dry)
		_collect_group(_chunk_rng(coord, 10), GATHER_SCENE, "Grass", int(undergrowth_count * 0.9), 0.55, &"vine", null, pts, coord, start_chunk, dry_cells, dry, GRASS_BIOME_DENSITY.keys(), "grass", GRASS_BIOME_DENSITY)
		_collect_group(_chunk_rng(coord, 12), GATHER_SCENE, "Bush", bush_count, 1.5, &"berry", null, pts, coord, start_chunk, dry_cells, dry, ["forest", "grass"], "bush")
		_collect_group(_chunk_rng(coord, 13), GATHER_SCENE, "Flower", flower_count, 1.5, &"herb", null, pts, coord, start_chunk, dry_cells, dry, FLOWER_BIOME_DENSITY.keys(), "flower", FLOWER_BIOME_DENSITY)
	_collect_starter(pts, coord)

	var place_rng: RandomNumberGenerator = _chunk_rng(coord, 9)
	var chunk_ov: Dictionary = {}
	if _overrides.has(coord) and typeof(_overrides[coord]) == TYPE_DICTIONARY:
		chunk_ov = _overrides[coord] as Dictionary
	return {
		"coord": coord,
		"host": host,
		"pts": pts,
		"rng": place_rng,
		"chunk_ov": chunk_ov,
		"nodes": [],
		"index": 0,
		"next_id": 0,
	}


func _spawn_place(job: Dictionary, budget_us: int = -1, max_count: int = -1) -> void:
	if job.is_empty():
		return
	var pts: Array = job["pts"] as Array
	var t0: int = Time.get_ticks_usec()
	var done: int = 0
	while true:
		var i: int = int(job["index"])
		if i >= pts.size():
			_track_place_unit(done, t0)
			return
		if max_count >= 0 and done >= max_count:
			_track_place_unit(done, t0)
			return
		if budget_us >= 0 and done > 0 and Time.get_ticks_usec() - t0 + maxi(1, _place_unit_us) * 2 >= budget_us:
			_track_place_unit(done, t0)
			return
		var info: Dictionary = pts[i] as Dictionary
		job["index"] = i + 1
		var coord: Vector2i = job["coord"] as Vector2i
		var pid: int = int(job["next_id"])
		if info.has("point_id"):
			pid = int(info["point_id"])
		else:
			job["next_id"] = pid + 1
		var node: Node3D = _place_node(
			String(info["scene"]), String(info["prefix"]), coord, pid,
			info["pos"] as Vector3, info["res"] as StringName,
			job["rng"] as RandomNumberGenerator, job["host"] as Node,
			String(info.get("flora", "")), String(info.get("flora_biome", ""))
		)
		if node != null:
			var chunk_ov: Dictionary = job["chunk_ov"] as Dictionary
			var pid_key: String = str(pid)
			if chunk_ov.has(pid_key):
				var st: Variant = chunk_ov[pid_key]
				if typeof(st) == TYPE_DICTIONARY and node.has_method("load_save_data"):
					node.call("load_save_data", st as Dictionary)
			(job["nodes"] as Array).append(node)
		done += 1
		if budget_us >= 0 and Time.get_ticks_usec() - t0 >= budget_us:
			_track_place_unit(done, t0)
			return


func _spawn_place_all(job: Dictionary) -> void:
	_spawn_place(job, -1)


func _budget_guard_us(ema_us: int, ema_min: int, ema_max: int, guard_min: int, guard_max: int) -> int:
	var e: int = clampi(ema_us, ema_min, ema_max)
	return clampi(e * 2, guard_min, guard_max)


func _track_place_unit(done: int, t0: int) -> void:
	if done <= 0:
		return
	var per: int = int(float(Time.get_ticks_usec() - t0) / float(done))
	_place_unit_us = clampi(int(float(_place_unit_us) * 0.6 + float(per) * 0.4), PLACE_EMA_MIN_US, PLACE_EMA_MAX_US)


## Выгрузка чанка: состояние узлов с get_save_data сохраняется в _overrides
## (только не дефолтное), узлы удаляются.
func despawn_chunk(coord: Vector2i) -> void:
	_spawn_queue.erase(coord)
	_spawn_active.erase(coord)
	if not _spawn_job.is_empty() and (_spawn_job["coord"] as Vector2i) == coord:
		_spawn_cancel()
	if not _loaded_chunks.has(coord):
		return
	chunk_despawned.emit(coord)
	var key: Vector2i = coord
	var table: Dictionary = {}
	var arr: Array = _loaded_chunks[coord] as Array
	for raw in arr:
		_release_budget_node(raw)
	for raw in arr:
		if raw == null or not is_instance_valid(raw):
			continue
		var node: Node = raw as Node
		if node.has_method("get_save_data") and node.has_meta("origin_point_id"):
			var st: Variant = node.call("get_save_data")
			if typeof(st) == TYPE_DICTIONARY and not _is_default_state(node, st as Dictionary):
				table[str(int(node.get_meta("origin_point_id")))] = st
		var par: Node = node.get_parent()
		if par != null:
			par.remove_child(node)
		node.queue_free()
	_loaded_chunks.erase(coord)
	if table.is_empty() or _suppress_capture:
		_overrides.erase(key)
	else:
		_overrides[key] = table


## Дефолтное состояние ресурса: amount == max_amount, respawn_timer == 0.
func _is_default_state(node: Node, state: Dictionary) -> bool:
	if not state.has("amount"):
		return false
	var max_v: Variant = node.get("max_amount")
	if max_v == null:
		return false
	var max_a: int = int(max_v)
	if max_a <= 0:
		return false
	if int(state.get("amount", -1)) != max_a:
		return false
	return absf(float(state.get("respawn_timer", 0.0))) < 0.0001


## Чащи леса: forest_count центров на континент, вокруг каждого — trees_per_forest
## деревьев. Центр — внутри чанка с отступом forest_radius, деревья — в чанке.
func _collect_forests(
	rng: RandomNumberGenerator,
	coord: Vector2i,
	start_chunk: bool,
	pts: Array,
	dry_cells: PackedInt32Array,
	dry: float
) -> void:
	var tree_grid: _Grid = _Grid.new(1.6)
	if forest_count > 0 and trees_per_forest > 0 and ResourceLoader.exists(TREE_SCENE) and _chunk_has_forest(coord):
		var n_forests: int = _per_chunk(forest_count, rng, dry)
		var centers: _Grid = _Grid.new(forest_radius * 1.5)
		var made_forests: int = 0
		var attempts: int = 0
		var max_attempts: int = maxi(1, n_forests) * 24 + 12
		while made_forests < n_forests and attempts < max_attempts:
			attempts += 1
			var center: Vector3 = _forest_center(rng, coord, start_chunk, dry_cells)
			if center == Vector3.ZERO:
				continue
			# Лес не ставим на стоянке и вплотную к краю континента (только чанк старта).
			if start_chunk and _dist_to_spawn(center) < inner_clear_radius + forest_radius + 4.0:
				continue
			if _is_in_clear_zone(center):
				continue
			if not centers.is_free(center, forest_radius * 1.4):
				continue
			centers.add(center)
			made_forests += 1

			var planted: int = 0
			var tree_tries: int = 0
			while planted < trees_per_forest and tree_tries < trees_per_forest * 30:
				tree_tries += 1
				var ang: float = rng.randf() * TAU
				var r: float = sqrt(rng.randf()) * forest_radius
				var px: float = center.x + cos(ang) * r
				var pz: float = center.z + sin(ang) * r
				# Деревья чащи не выходят за границы чанка (важно при большом forest_radius).
				px = clampf(px, float(coord.x) * CHUNK_SIZE + CHUNK_MARGIN, float(coord.x + 1) * CHUNK_SIZE - CHUNK_MARGIN)
				pz = clampf(pz, float(coord.y) * CHUNK_SIZE + CHUNK_MARGIN, float(coord.y + 1) * CHUNK_SIZE - CHUNK_MARGIN)
				var pos: Vector3 = _ground_point(px, pz)
				if pos == Vector3.ZERO:
					continue
				if start_chunk and _dist_to_spawn(pos) > island_radius:
					continue
				if _is_in_clear_zone(pos):
					continue
				var b: String = Terrain.biome_at_height(pos.x, pos.z, pos.y)
				if b != "forest" and b != "grass":
					continue
				if not tree_grid.is_free(pos, forest_tree_spacing):
					continue
				tree_grid.add(pos)
				planted += 1
				if b == "forest" and rng.randf() < 0.5 and ResourceLoader.exists(TREE_PINE_SCENE):
					pts.append({"scene": TREE_PINE_SCENE, "prefix": "Pine", "pos": pos, "res": &""})
				else:
					pts.append({"scene": TREE_SCENE, "prefix": "Tree", "pos": pos, "res": &""})
	# Одиночные деревья — в ту же сетку, что и чащи.
	_collect_group(_chunk_rng(coord, 1), TREE_SCENE, "Tree", tree_count, 3.0, &"", tree_grid, pts, coord, start_chunk, dry_cells, dry, ["forest", "grass"])


## Точки группы по чанку: count на континент → per_chunk на чанк, разнос на min_distance.
func _collect_group(
	rng: RandomNumberGenerator,
	scene_path: String,
	prefix: String,
	count: int,
	min_distance: float,
	resource_id: StringName,
	grid: _Grid,
	pts: Array,
	coord: Vector2i,
	start_chunk: bool,
	dry_cells: PackedInt32Array,
	dry: float,
	biomes: Array = [],
	flora_prefix: String = "",
	biome_density: Dictionary = {}
) -> void:
	if count <= 0 or dry <= 0.0:
		return
	if not ResourceLoader.exists(scene_path):
		return
	var own_grid: _Grid = grid
	if own_grid == null:
		own_grid = _Grid.new(min_distance)
	var need: int = _per_chunk(count, rng, dry)
	var placed_count: int = 0
	var attempts: int = 0
	var max_attempts: int = maxi(1, need) * 20 + 10
	while placed_count < need and attempts < max_attempts:
		attempts += 1
		var pos: Vector3 = _chunk_point(rng, coord, start_chunk, dry_cells)
		if pos == Vector3.ZERO:
			continue
		var b: String = Terrain.biome_at_height(pos.x, pos.z, pos.y)
		if not biomes.is_empty() and not (b in biomes):
			continue
		if _is_low_flora_biome(biome_density, b, rng):
			continue
		if _is_in_clear_zone(pos):
			continue
		if not own_grid.is_free(pos, min_distance):
			continue
		own_grid.add(pos)
		placed_count += 1
		pts.append({"scene": scene_path, "prefix": prefix, "pos": pos, "res": resource_id, "flora": flora_prefix, "flora_biome": b})


## Стартовая группа: кольцо вокруг spawn_center (своё зерно world_seed + 7).
## Каждая точка попадает только в тот чанк, который её содержит; point_id
## стартовых точек — STARTER_POINT_BASE + номер в группе.
func _collect_starter(pts: Array, coord: Vector2i) -> void:
	if not starter_cluster or not ResourceLoader.exists(GATHER_SCENE):
		return
	var sc: Vector3 = Terrain.spawn_center
	# Чанк может задеть кольцо стартового набора, только если он рядом со spawn_center.
	if sc.x + starter_max_radius < float(coord.x) * CHUNK_SIZE:
		return
	if sc.x - starter_max_radius >= float(coord.x + 1) * CHUNK_SIZE:
		return
	if sc.z + starter_max_radius < float(coord.y) * CHUNK_SIZE:
		return
	if sc.z - starter_max_radius >= float(coord.y + 1) * CHUNK_SIZE:
		return
	var starter_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	starter_rng.seed = _seed_value() + 7
	var groups: Array = [
		["SticksStart", starter_sticks, 1.6, &"sticks"],
		["SmallStoneStart", starter_small_stones, 1.6, &"small_stone"],
		["FlintStart", starter_flints, 1.5, &"flint"],
		["VineStart", starter_vines, 1.8, &"vine"],
		["HerbStart", starter_herbs, 1.4, &"herb"],
	]
	for group_idx in range(groups.size()):
		var g: Array = groups[group_idx] as Array
		var prefix: String = String(g[0])
		var count: int = int(g[1])
		var min_distance: float = float(g[2])
		var resource_id: StringName = StringName(String(g[3]))
		if count <= 0:
			continue
		var grid: _Grid = _Grid.new(min_distance)
		var placed_count: int = 0
		var attempts: int = 0
		var max_attempts: int = count * 60
		while placed_count < count and attempts < max_attempts:
			attempts += 1
			var angle: float = starter_rng.randf() * TAU
			var r: float = sqrt(starter_rng.randf_range(starter_min_radius * starter_min_radius, starter_max_radius * starter_max_radius))
			var pos: Vector3 = _ground_point(sc.x + cos(angle) * r, sc.z + sin(angle) * r)
			if pos == Vector3.ZERO:
				continue
			if _is_in_clear_zone(pos):
				continue
			if not grid.is_free(pos, min_distance):
				continue
			grid.add(pos)
			placed_count += 1
			if Vector2i(floori(pos.x / CHUNK_SIZE), floori(pos.z / CHUNK_SIZE)) == coord:
				pts.append({
					"scene": GATHER_SCENE,
					"prefix": prefix,
					"pos": pos,
					"res": resource_id,
					"flora": "",
					"point_id": STARTER_POINT_BASE + group_idx * 1000 + placed_count,
				})


## Создаёт объект ресурса под parent: имя, resource_id и меты — ДО add_child.
func _place_node(
	scene_path: String,
	prefix: String,
	coord: Vector2i,
	point_id: int,
	pos: Vector3,
	resource_id: StringName,
	rng: RandomNumberGenerator,
	parent: Node,
	flora_prefix: String = "",
	flora_biome: String = ""
) -> Node3D:
	var grp: int = _spawn_group_of(prefix)
	if _spawned_total >= MAX_OBJECTS or _group_count(grp) >= _group_limit(grp):
		_over_limit_count += 1
		return null
	if not _scene_cache.has(scene_path):
		var loaded_scene: PackedScene = null
		if ResourceLoader.exists(scene_path):
			loaded_scene = load(scene_path) as PackedScene
		_scene_cache[scene_path] = loaded_scene
	var packed: PackedScene = _scene_cache[scene_path] as PackedScene
	if packed == null:
		return null
	var node: Node3D = packed.instantiate() as Node3D
	if node == null:
		return null
	var cx: String = str(coord.x).replace("-", "m")
	var cz: String = str(coord.y).replace("-", "m")
	node.name = "%s%d_%s_%s" % [prefix, point_id, cx, cz]
	# resource_id назначаем ДО add_child: _ready() у ресурса строит модель
	# и настраивает добычу по resource_id. Иначе малые камни, лианы и трава
	# успевали стать «палочками» по умолчанию.
	if resource_id != &"" and node.get("resource_id") != null:
		node.set("resource_id", resource_id)
	if flora_prefix != "" and node.get("flora_key") != null:
		var biome: String = flora_biome
		if biome == "":
			biome = Terrain.biome_at_height(pos.x, pos.z, pos.y)
		node.set("flora_biome", biome)
		var keys: Array = _flora_keys(flora_prefix, biome)
		if not keys.is_empty():
			node.set("flora_key", String(keys[rng.randi_range(0, keys.size() - 1)]))
		node.set("soft", true)
		var bonus_id: StringName = &"fiber" if flora_prefix == "grass" else &"leaf"
		node.set("bonus_resource_id", bonus_id)
		node.set("bonus_amount", 1)
		var chance: float = 0.35
		if flora_prefix == "bush":
			chance = 0.6
		elif flora_prefix == "grass":
			chance = 0.5
		node.set("bonus_chance", chance)
		var base_amount: int = 2 if flora_prefix == "bush" else 1
		node.set("amount", base_amount)
		node.set("max_amount", base_amount)
	node.set_meta("origin_generated", true)
	node.set_meta("origin_point_id", point_id)
	node.set_meta("origin_chunk", [coord.x, coord.y])
	node.set_meta("origin_budget_group", grp)
	node.rotation.y = rng.randf() * TAU
	# Деревья и валуны чуть разного размера — континент выглядит живее.
	# Масштаб только равномерный (s, s, s): Jolt Physics не принимает сплюснутые тела.
	var rid: String = String(node.get("resource_id")) if node.get("resource_id") != null else ""
	if rid == "wood" or rid == "stone":
		var s: float = rng.randf_range(0.85, 1.35)
		if node.has_method("apply_scale"):
			node.apply_scale(s)
		else:
			node.scale = Vector3(s, s, s)
	elif rid == "iron_ore":
		var s2: float = rng.randf_range(0.9, 1.25)
		if node.has_method("apply_scale"):
			node.apply_scale(s2)
		else:
			node.scale = Vector3(s2, s2, s2)
	node.position = pos
	parent.add_child(node)
	_spawned_total += 1
	if grp == 1:
		_spawned_npc += 1
	elif grp == 2:
		_spawned_village += 1
	else:
		_spawned_decor += 1
	return node


## Группа бюджета по префиксу спавнера: 1 — НПС (Npc*), 2 — деревня (Village*), 0 — декор.
func _spawn_group_of(prefix: String) -> int:
	if prefix.begins_with("Npc"):
		return 1
	if prefix.begins_with("Village"):
		return 2
	return 0


func _group_count(grp: int) -> int:
	if grp == 1:
		return _spawned_npc
	if grp == 2:
		return _spawned_village
	return _spawned_decor


func _group_limit(grp: int) -> int:
	if grp == 1:
		return MAX_NPC_OBJECTS
	if grp == 2:
		return MAX_VILLAGE_OBJECTS
	return MAX_OBJECTS


## Снимает объект с учёта бюджета при выгрузке/отмене спавна.
func _release_budget_node(raw: Variant) -> void:
	if _spawned_total <= 0:
		return
	_spawned_total -= 1
	var grp: int = 0
	if raw != null and is_instance_valid(raw) and (raw as Node).has_meta("origin_budget_group"):
		grp = int((raw as Node).get_meta("origin_budget_group"))
	if grp == 1 and _spawned_npc > 0:
		_spawned_npc -= 1
	elif grp == 2 and _spawned_village > 0:
		_spawned_village -= 1
	elif grp == 0 and _spawned_decor > 0:
		_spawned_decor -= 1


## Ключи флоры категории по биому точки: модели с этим биомом в данных.
## Если таких нет (луг, грунт, камень, песок, снег) — модели, у которых
## в данных только трава/грунт: это низкие пучки. Кусты — как раньше.
func _flora_keys(category: String, biome: String) -> Array:
	var cache_key: String = "%s|%s" % [category, biome]
	if _flora_cache.has(cache_key):
		return _flora_cache[cache_key] as Array
	var result: Array = _flora_keys_uncached(category, biome)
	_flora_cache[cache_key] = result
	return result


func _flora_keys_uncached(category: String, biome: String) -> Array:
	if category == "bush" or category == "flower":
		return FloraModels.by_category(category)
	var out: Array = []
	for key in FloraModels.for_biome(biome):
		var rec: Variant = FloraModels.get_model(key)
		if rec is Dictionary and String((rec as Dictionary).get("category", "")) == category:
			out.append(key)
	if out.is_empty() and not _is_full_grass_biome(biome):
		for key in FloraModels.by_category(category):
			if _flora_is_low_grass(key):
				out.append(key)
	if out.is_empty():
		return FloraModels.by_category(category)
	return out


## Биом с полным набором травы из данных (высокие и низкие пучки).
func _is_full_grass_biome(biome: String) -> bool:
	return biome == "forest" or biome == "grass"


## Низкий пучок: в данных модели биомы только трава и грунт.
func _flora_is_low_grass(key: String) -> bool:
	var rec: Variant = FloraModels.get_model(key)
	if not (rec is Dictionary):
		return false
	var biomes: Array = (rec as Dictionary).get("biomes", [])
	if biomes.is_empty():
		return false
	for b in biomes:
		if String(b) != "grass":
			return false
	return true


## Множитель плотности группы для биома по таблице; нет в таблице — 0.
func _biome_density(table: Dictionary, biome: String) -> float:
	return float(table.get(biome, 0.0))


## Биом с пониженной плотностью группы (песок, снег, камень, грунт):
## точка принимается с вероятностью, равной множителю таблицы.
func _is_low_flora_biome(table: Dictionary, biome: String, rng: RandomNumberGenerator) -> bool:
	if table.is_empty():
		return false
	return rng.randf() > _biome_density(table, biome)


## Собирает «пятна», которые нельзя занимать ресурсами: жители и постройки
## из группы keep_clear (у каждого есть get_clear_radius()).
func _collect_clear_zones() -> Array:
	var zones: Array = []
	for node in get_tree().get_nodes_in_group("keep_clear"):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		var radius: float = 3.0
		if node.has_method("get_clear_radius"):
			radius = float(node.call("get_clear_radius"))
		zones.append({"pos": (node as Node3D).global_position, "radius": radius})
	return zones


func _is_in_clear_zone(pos: Vector3) -> bool:
	for i in range(_clear_zones.size()):
		var z: Dictionary = _clear_zones[i]
		var p: Vector3 = z["pos"]
		var r: float = float(z["radius"])
		if Vector2(pos.x - p.x, pos.z - p.z).length() < r:
			return true
	return false


## Точка на высоте рельефа. Vector3.ZERO — под водой или вплотную к воде.
## Ровный центр (r ≤ Terrain.FLAT_RADIUS) считается сушей: там высота ровно 0.
func _ground_point(x: float, z: float) -> Vector3:
	var mask: float = Terrain.river_mask_at(x, z)
	if mask > 0.1:
		return Vector3.ZERO
	var h: float = Terrain.height_with_mask(x, z, mask)
	if h <= 0.05:
		var sc: Vector3 = Terrain.spawn_center
		var dx: float = x - sc.x
		var dz: float = z - sc.z
		if dx * dx + dz * dz > Terrain.FLAT_RADIUS * Terrain.FLAT_RADIUS:
			return Vector3.ZERO
	return Vector3(x, h, z)


## Случайная сухая точка внутри чанка по маске сухих клеток. Для чанка старта
## дополнительно действуют inner_clear_radius и island_radius.
func _chunk_point(rng: RandomNumberGenerator, coord: Vector2i, start_chunk: bool, dry_cells: PackedInt32Array) -> Vector3:
	if dry_cells.is_empty():
		return Vector3.ZERO
	var ox: float = float(coord.x) * CHUNK_SIZE
	var oz: float = float(coord.y) * CHUNK_SIZE
	var tries: int = 0
	while tries < 10:
		tries += 1
		var cell: int = dry_cells[rng.randi_range(0, dry_cells.size() - 1)]
		var ix: int = cell % DRY_CELLS
		var iz: int = floori(float(cell) / float(DRY_CELLS))
		var x: float = ox + float(ix) * DRY_STEP + rng.randf_range(CHUNK_MARGIN, DRY_STEP - CHUNK_MARGIN)
		var z: float = oz + float(iz) * DRY_STEP + rng.randf_range(CHUNK_MARGIN, DRY_STEP - CHUNK_MARGIN)
		var pos: Vector3 = _ground_point(x, z)
		if pos == Vector3.ZERO:
			continue
		if start_chunk:
			var d: float = _dist_to_spawn(pos)
			var min_r: float = maxf(inner_clear_radius, 0.0)
			if d < min_r or d > island_radius:
				continue
		return pos
	return Vector3.ZERO


func _chunk_has_forest(coord: Vector2i) -> bool:
	var ox: float = float(coord.x) * CHUNK_SIZE
	var oz: float = float(coord.y) * CHUNK_SIZE
	var step: float = CHUNK_SIZE / 4.0
	for iz in 5:
		for ix in 5:
			var x: float = ox + float(ix) * step
			var z: float = oz + float(iz) * step
			if Terrain.biome_at(x, z) == "forest":
				return true
	return false


## Центр чащи: случайная сухая точка чанка с отступом forest_radius от границ,
## чтобы все деревья чащи остались в своём чанке.
func _forest_center(rng: RandomNumberGenerator, coord: Vector2i, start_chunk: bool, dry_cells: PackedInt32Array) -> Vector3:
	if dry_cells.is_empty():
		return Vector3.ZERO
	var ox: float = float(coord.x) * CHUNK_SIZE
	var oz: float = float(coord.y) * CHUNK_SIZE
	var inset: float = forest_radius + CHUNK_MARGIN
	if inset * 2.0 >= CHUNK_SIZE:
		inset = CHUNK_MARGIN
	var x0: float = ox + inset
	var x1: float = ox + CHUNK_SIZE - inset
	var z0: float = oz + inset
	var z1: float = oz + CHUNK_SIZE - inset
	var tries: int = 0
	while tries < 48:
		tries += 1
		var x: float = rng.randf_range(x0, x1)
		var z: float = rng.randf_range(z0, z1)
		var pos: Vector3 = _ground_point(x, z)
		if pos == Vector3.ZERO:
			continue
		if Terrain.biome_at_height(pos.x, pos.z, pos.y) != "forest":
			continue
		if start_chunk and _dist_to_spawn(pos) > island_radius:
			continue
		return pos
	return Vector3.ZERO


## Сколько объектов сейчас в загруженных чанках — для проверки и отладки.
func get_spawned_count() -> int:
	return _spawned_total


func get_save_data() -> Dictionary:
	var overrides: Dictionary = {}
	for raw_key in _overrides.keys():
		var ck: Vector2i = raw_key as Vector2i
		var key: String = "%d:%d" % [ck.x, ck.y]
		var t: Variant = _overrides[raw_key]
		if typeof(t) != TYPE_DICTIONARY:
			continue
		var td: Dictionary = t as Dictionary
		if td.is_empty():
			continue
		overrides[key] = td.duplicate(true)
	for raw_coord in _loaded_chunks.keys():
		var coord: Vector2i = raw_coord
		var key2: String = "%d:%d" % [coord.x, coord.y]
		var table: Dictionary = {}
		for raw in (_loaded_chunks[coord] as Array):
			if raw == null or not is_instance_valid(raw):
				continue
			var node: Node = raw as Node
			if node.has_method("get_save_data") and node.has_meta("origin_point_id"):
				var st: Variant = node.call("get_save_data")
				if typeof(st) == TYPE_DICTIONARY and not _is_default_state(node, st as Dictionary):
					table[str(int(node.get_meta("origin_point_id")))] = st
		if table.is_empty():
			overrides.erase(key2)
		else:
			overrides[key2] = table
	return {"seed": _seed_value(), "overrides": overrides}


func load_save_data(data: Dictionary) -> void:
	var saved_seed: int = int(data.get("seed", 0))
	var saved_overrides: Variant = data.get("overrides", {})
	var new_overrides: Dictionary = {}
	if typeof(saved_overrides) == TYPE_DICTIONARY:
		for raw_key in (saved_overrides as Dictionary).keys():
			var st: Variant = (saved_overrides as Dictionary)[raw_key]
			if typeof(st) != TYPE_DICTIONARY:
				continue
			new_overrides[_coord_from_save_key(raw_key)] = (st as Dictionary).duplicate(true)
	var seed_changed: bool = saved_seed != 0 and saved_seed != _seed_value()
	_suppress_capture = true
	if seed_changed:
		_overrides = {}
		Terrain.set_world(saved_seed, Terrain.spawn_center)
	_seed_seen = _seed_value()
	_overrides = new_overrides.duplicate(true)
	_respawn_loaded()
	_suppress_capture = false if _spawn_queue.is_empty() and _spawn_job.is_empty() else _suppress_capture


## Удаляет узлы загруженных чанков и строит их заново с тем же зерном.
func _respawn_loaded() -> void:
	_spawn_queue.clear()
	_spawn_active.clear()
	_spawn_cancel()
	_announce_pending = false
	set_process(false)
	var coords: Array = _loaded_chunks.keys()
	for raw_coord in coords:
		var coord: Vector2i = raw_coord
		for raw in (_loaded_chunks[coord] as Array):
			if raw != null and is_instance_valid(raw):
				var node: Node = raw as Node
				if node.get_parent() != null:
					node.get_parent().remove_child(node)
				node.queue_free()
		chunk_despawned.emit(coord)
		_loaded_chunks.erase(coord)
	_spawned_total = 0
	_spawned_npc = 0
	_spawned_village = 0
	_spawned_decor = 0
	_announced = false
	for raw_coord in coords:
		var c: Vector2i = raw_coord as Vector2i
		_spawn_active[c] = true
		_spawn_queue.append(c)
	_suppress_after_respawn = not _spawn_queue.is_empty() and _suppress_capture
	set_process(not _spawn_queue.is_empty())
