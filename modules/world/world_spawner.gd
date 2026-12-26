class_name WorldSpawner
extends Node3D
## Сам расставляет ресурсы по континенту: леса, одиночные деревья, камни, руду,
## мелкие ресурсы (палочки, малые камни, лианы с ягодами, трава).
##
## Позиции берутся из зерна (seed). Одно и то же зерно всегда даёт один и тот же
## мир — поэтому сохранение продолжает работать: пути к объектам не меняются.
##
## Континент круглый, радиус island_radius (по умолчанию 385 м — в 4.8 раза
## больше прежнего острова, площадь больше в 23 раза). Деревья растут не ровным
## ковром, а чащами (лесами): forest_count лесов по trees_per_forest деревьев,
## а между лесами — одиночные деревья tree_count.
##
## Истощённый ресурс исчезает и появляется заново в другом месте — так лес
## не вырубается до пустоты.
##
## Мелкие ресурсы (палочки, малые камни, лианы, трава) собираются руками.
## Вокруг точки появления дополнительно ставится стартовый набор — отдельным
## зерном, чтобы не сдвигать остальной мир.

const TREE_SCENE: String = "res://modules/resources/tree.tscn"
const ROCK_SCENE: String = "res://modules/resources/rock.tscn"
const GATHER_SCENE: String = "res://modules/resources/gatherable.tscn"
const IRON_SCENE: String = "res://modules/resources/iron_rock.tscn"

## Простая сетка-«корзина» для быстрой проверки расстояний между объектами.
## Без неё на континенте (тысячи объектов) перебор всех пар был бы слишком долгим.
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

@export_group("Мир")
## Зерно генерации. Одно и то же зерно — один и тот же континент.
## Поменяйте число, чтобы получить другой мир.
@export var world_seed: int = 20260101

var _generated: bool = false
var _clear_zones: Array = []


func _ready() -> void:
	add_to_group("saveable")
	_clear_zones = _collect_clear_zones()
	_generate()


func _generate() -> void:
	if _generated:
		return
	_generated = true
	var started_msec: int = Time.get_ticks_msec()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = world_seed

	# Деревья: сначала чащи (один общий список имён «Tree1…»), потом одиночные.
	var tree_grid: _Grid = _Grid.new(1.6)
	var tree_names: Array = [0]
	_spawn_forests(rng, tree_grid, tree_names)
	_spawn_group(rng, TREE_SCENE, "Tree", tree_count, 3.0, &"", tree_grid, tree_names)

	_spawn_group(rng, ROCK_SCENE, "Rock", rock_count, 3.5)
	_spawn_group(rng, IRON_SCENE, "IronRock", iron_count, 6.0)
	_spawn_group(rng, GATHER_SCENE, "Sticks", sticks_count, 1.8, &"sticks")
	_spawn_group(rng, GATHER_SCENE, "SmallStone", small_stone_count, 1.8, &"small_stone")
	_spawn_group(rng, GATHER_SCENE, "Flint", flint_count, 2.4, &"flint")
	_spawn_group(rng, GATHER_SCENE, "Vine", vine_count, 2.0, &"vine")
	_spawn_group(rng, GATHER_SCENE, "Herb", herb_count, 1.6, &"herb")

	# Стартовый набор — своим зерном, чтобы не сдвигать остальной мир.
	if starter_cluster:
		var starter_rng: RandomNumberGenerator = RandomNumberGenerator.new()
		starter_rng.seed = world_seed + 7
		_spawn_starter_group(starter_rng, "SticksStart", starter_sticks, 1.6, &"sticks")
		_spawn_starter_group(starter_rng, "SmallStoneStart", starter_small_stones, 1.6, &"small_stone")
		_spawn_starter_group(starter_rng, "FlintStart", starter_flints, 1.5, &"flint")
		_spawn_starter_group(starter_rng, "VineStart", starter_vines, 1.8, &"vine")
		_spawn_starter_group(starter_rng, "HerbStart", starter_herbs, 1.4, &"herb")

	print("WorldSpawner: объектов: %d (радиус %d м), генерация %d мс" % [
		get_child_count(), int(island_radius), Time.get_ticks_msec() - started_msec
	])


## Чащи леса: forest_count центров, вокруг каждого — trees_per_forest деревьев.
func _spawn_forests(rng: RandomNumberGenerator, grid: _Grid, names: Array) -> void:
	if forest_count <= 0 or trees_per_forest <= 0:
		return
	if not ResourceLoader.exists(TREE_SCENE):
		return
	var packed: PackedScene = load(TREE_SCENE) as PackedScene
	if packed == null:
		return
	var centers: _Grid = _Grid.new(forest_radius * 1.5)
	var made_forests: int = 0
	var attempts: int = 0
	var max_attempts: int = forest_count * 80
	while made_forests < forest_count and attempts < max_attempts:
		attempts += 1
		var center: Vector3 = _random_point(rng)
		# Лес не ставим на стоянке, у деревни и вплотную к краю континента.
		if center.length() < inner_clear_radius + forest_radius + 4.0:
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
			var pos: Vector3 = center + Vector3(cos(ang) * r, 0.0, sin(ang) * r)
			if pos.length() > island_radius:
				continue
			if _is_in_clear_zone(pos):
				continue
			if not grid.is_free(pos, forest_tree_spacing):
				continue
			grid.add(pos)
			names[0] = int(names[0]) + 1
			_place_node(packed, "Tree%d" % int(names[0]), pos, rng, &"")


## Кольцо мелких ресурсов вокруг точки появления (от starter_min_radius до starter_max_radius).
func _spawn_starter_group(
	rng: RandomNumberGenerator,
	node_prefix: String,
	count: int,
	min_distance: float,
	resource_id: StringName
) -> void:
	if count <= 0 or not ResourceLoader.exists(GATHER_SCENE):
		return
	var packed: PackedScene = load(GATHER_SCENE) as PackedScene
	if packed == null:
		return
	var grid: _Grid = _Grid.new(min_distance)
	var placed_count: int = 0
	var attempts: int = 0
	var max_attempts: int = count * 60
	while placed_count < count and attempts < max_attempts:
		attempts += 1
		var angle: float = rng.randf() * TAU
		var r: float = sqrt(rng.randf_range(starter_min_radius * starter_min_radius, starter_max_radius * starter_max_radius))
		var pos: Vector3 = Vector3(cos(angle) * r, 0.0, sin(angle) * r)
		if _is_in_clear_zone(pos):
			continue
		if not grid.is_free(pos, min_distance):
			continue
		grid.add(pos)
		placed_count += 1
		_place_node(packed, "%s%d" % [node_prefix, placed_count], pos, rng, resource_id, "origin_generated")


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


## Ставит count объектов, разнося их на min_distance друг от друга.
## grid — общая сетка занятых мест (чтобы новые объекты не налезали на уже поставленные,
## например одиночные деревья — на чащи). names — необязательный счётчик имён [число].
func _spawn_group(
	rng: RandomNumberGenerator,
	scene_path: String,
	prefix: String,
	count: int,
	min_distance: float,
	resource_id: StringName = &"",
	grid: _Grid = null,
	names: Array = []
) -> void:
	if count <= 0:
		return
	if not ResourceLoader.exists(scene_path):
		return
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		return
	var own_grid: _Grid = grid
	if own_grid == null:
		own_grid = _Grid.new(min_distance)
	var placed_count: int = 0
	var attempts: int = 0
	var max_attempts: int = count * 40

	while placed_count < count and attempts < max_attempts:
		attempts += 1
		var pos: Vector3 = _random_point(rng)
		if _is_in_clear_zone(pos):
			continue
		if not own_grid.is_free(pos, min_distance):
			continue
		own_grid.add(pos)
		placed_count += 1
		var node_name: String = ""
		if not names.is_empty():
			names[0] = int(names[0]) + 1
			node_name = "%s%d" % [prefix, int(names[0])]
		else:
			node_name = "%s%d" % [prefix, placed_count]
		_place_node(packed, node_name, pos, rng, resource_id, "origin_generated")


## Создаёт объект ресурса, задаёт ему имя и ресурс ДО add_child и ставит в точку.
func _place_node(
	packed: PackedScene,
	node_name: String,
	pos: Vector3,
	rng: RandomNumberGenerator,
	resource_id: StringName,
	generated_meta: String = "origin_generated"
) -> void:
	var node: Node3D = packed.instantiate() as Node3D
	if node == null:
		return
	node.name = node_name
	# resource_id назначаем ДО add_child: _ready() у ресурса строит модель
	# и настраивает добычу по resource_id. Иначе малые камни, лианы и трава
	# успевали стать «палочками» по умолчанию.
	if resource_id != &"" and node.get("resource_id") != null:
		node.set("resource_id", resource_id)
	if generated_meta != "":
		node.set_meta(generated_meta, true)
	add_child(node)
	node.global_position = pos
	node.rotation.y = rng.randf() * TAU
	# Деревья и валуны чуть разного размера — континент выглядит живее.
	# Масштаб только равномерный (s, s, s): Jolt Physics не принимает сплюснутые тела.
	var rid: String = String(node.get("resource_id")) if node.get("resource_id") != null else ""
	if rid == "wood" or rid == "stone":
		var s: float = rng.randf_range(0.85, 1.35)
		node.scale = Vector3(s, s, s)
	elif rid == "iron_ore":
		var s2: float = rng.randf_range(0.9, 1.25)
		node.scale = Vector3(s2, s2, s2)


## Случайная точка внутри континента, но не в центре — там стоянка игрока.
func _random_point(rng: RandomNumberGenerator) -> Vector3:
	var angle: float = rng.randf() * TAU
	var min_r: float = maxf(inner_clear_radius, 0.0)
	var radius: float = sqrt(rng.randf_range(min_r * min_r, island_radius * island_radius))
	return Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)


## Сколько объектов сейчас в мире — для проверки и отладки.
func get_spawned_count() -> int:
	return get_child_count()


func get_save_data() -> Dictionary:
	return {"seed": world_seed}


func load_save_data(data: Dictionary) -> void:
	var saved_seed: int = int(data.get("seed", 0))
	if saved_seed != 0 and saved_seed != world_seed:
		world_seed = saved_seed
		for child in get_children():
			child.queue_free()
		_generated = false
		_generate()
