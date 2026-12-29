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
				var arr: Array = _cells.get(_key(ix, iz), [])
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


func _ready() -> void:
	add_to_group("saveable")
	_clear_zones = _collect_clear_zones()
	_seed_seen = _seed_value()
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
	while true:
		if _spawn_job.is_empty():
			if _spawn_queue.is_empty():
				break
			var coord: Vector2i = _spawn_queue.pop_front()
			if _loaded_chunks.has(coord):
				_spawn_active.erase(coord)
				continue
			_spawn_job = _spawn_prepare(coord, self)
			if Time.get_ticks_usec() - t0 >= SPAWN_BUDGET_US:
				break
		_spawn_place(_spawn_job)
		if int(_spawn_job["index"]) >= (_spawn_job["pts"] as Array).size():
			var done: Vector2i = _spawn_job["coord"] as Vector2i
			_loaded_chunks[done] = _spawn_job["nodes"]
			_spawn_active.erase(done)
			_spawn_job = {}
		if Time.get_ticks_usec() - t0 >= SPAWN_BUDGET_US:
			break
	if _spawn_job.is_empty() and _spawn_queue.is_empty():
		_announce_pending = true


func _spawn_cancel() -> void:
	if _spawn_job.is_empty():
		return
	for raw in (_spawn_job["nodes"] as Array):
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


func _chunk_key(coord: Vector2i) -> String:
	return "%d:%d" % [coord.x, coord.y]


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
	var job: Dictionary = _spawn_prepare(coord, parent)
	_spawn_place_all(job)
	_loaded_chunks[coord] = job["nodes"]


func _spawn_prepare(coord: Vector2i, parent: Node = null) -> Dictionary:
	_clear_zones = _collect_clear_zones()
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
		_collect_group(_chunk_rng(coord, 10), GATHER_SCENE, "Grass", int(undergrowth_count * 0.5), 0.8, &"vine", null, pts, coord, start_chunk, dry_cells, dry, ["forest", "grass"], "grass")
		_collect_group(_chunk_rng(coord, 12), GATHER_SCENE, "Bush", bush_count, 1.5, &"berry", null, pts, coord, start_chunk, dry_cells, dry, ["forest", "grass"], "bush")
		_collect_group(_chunk_rng(coord, 13), GATHER_SCENE, "Flower", flower_count, 1.5, &"herb", null, pts, coord, start_chunk, dry_cells, dry, ["forest", "grass"], "flower")
	_collect_starter(pts, coord)

	var place_rng: RandomNumberGenerator = _chunk_rng(coord, 9)
	var key: String = _chunk_key(coord)
	var chunk_ov: Dictionary = {}
	if _overrides.has(key) and typeof(_overrides[key]) == TYPE_DICTIONARY:
		chunk_ov = _overrides[key] as Dictionary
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


func _spawn_place(job: Dictionary) -> void:
	var pts: Array = job["pts"] as Array
	var i: int = int(job["index"])
	if i >= pts.size():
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
		String(info.get("flora", ""))
	)
	if node == null:
		return
	var chunk_ov: Dictionary = job["chunk_ov"] as Dictionary
	var pid_key: String = str(pid)
	if chunk_ov.has(pid_key):
		var st: Variant = chunk_ov[pid_key]
		if typeof(st) == TYPE_DICTIONARY and node.has_method("load_save_data"):
			node.call("load_save_data", st as Dictionary)
	(job["nodes"] as Array).append(node)


func _spawn_place_all(job: Dictionary) -> void:
	var pts: Array = job["pts"] as Array
	while int(job["index"]) < pts.size():
		_spawn_place(job)


## Выгрузка чанка: состояние узлов с get_save_data сохраняется в _overrides
## (только не дефолтное), узлы удаляются.
func despawn_chunk(coord: Vector2i) -> void:
	_spawn_queue.erase(coord)
	_spawn_active.erase(coord)
	if not _spawn_job.is_empty() and (_spawn_job["coord"] as Vector2i) == coord:
		_spawn_cancel()
	if not _loaded_chunks.has(coord):
		return
	var key: String = _chunk_key(coord)
	var table: Dictionary = {}
	var arr: Array = _loaded_chunks[coord] as Array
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
	flora_prefix: String = ""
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
		if not biomes.is_empty() and not (Terrain.biome_at_height(pos.x, pos.z, pos.y) in biomes):
			continue
		if _is_in_clear_zone(pos):
			continue
		if not own_grid.is_free(pos, min_distance):
			continue
		own_grid.add(pos)
		placed_count += 1
		pts.append({"scene": scene_path, "prefix": prefix, "pos": pos, "res": resource_id, "flora": flora_prefix})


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
	flora_prefix: String = ""
) -> Node3D:
	if not ResourceLoader.exists(scene_path):
		return null
	var packed: PackedScene = load(scene_path) as PackedScene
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
		var keys: Array = FloraModels.by_category(flora_prefix)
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
	node.position = pos
	parent.add_child(node)
	node.global_position = pos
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
	return node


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
	var total: int = 0
	for raw_key in _loaded_chunks.keys():
		for raw in (_loaded_chunks[raw_key] as Array):
			if raw != null and is_instance_valid(raw):
				total += 1
	return total


func get_save_data() -> Dictionary:
	var overrides: Dictionary = {}
	for raw_key in _overrides.keys():
		var key: String = String(raw_key)
		var t: Variant = _overrides[raw_key]
		if typeof(t) != TYPE_DICTIONARY:
			continue
		var td: Dictionary = t as Dictionary
		if td.is_empty():
			continue
		overrides[key] = td.duplicate(true)
	for raw_coord in _loaded_chunks.keys():
		var coord: Vector2i = raw_coord
		var key2: String = _chunk_key(coord)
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
		new_overrides = (saved_overrides as Dictionary).duplicate(true)
	var seed_changed: bool = saved_seed != 0 and saved_seed != _seed_value()
	_suppress_capture = true
	if seed_changed:
		_overrides = {}
		Terrain.set_world(saved_seed, Terrain.spawn_center)
	_seed_seen = _seed_value()
	_overrides = new_overrides.duplicate(true)
	_respawn_loaded()
	_suppress_capture = false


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
		_loaded_chunks.erase(coord)
	for raw_coord in coords:
		spawn_chunk(raw_coord as Vector2i, self)
