class_name WorldSpawner
extends Node3D
## Сам расставляет ресурсы по острову: деревья, камни, кусты, руду.
##
## Позиции берутся из зерна (seed). Одно и то же зерно всегда даёт один и тот же
## мир — поэтому сохранение продолжает работать: пути к объектам не меняются.
##
## Истощённый ресурс исчезает и появляется заново в другом месте — так лес
## не вырубается до пустоты.

const TREE_SCENE: String = "res://modules/resources/tree.tscn"
const ROCK_SCENE: String = "res://modules/resources/rock.tscn"
const GATHER_SCENE: String = "res://modules/resources/gatherable.tscn"
const IRON_SCENE: String = "res://modules/resources/iron_rock.tscn"

@export_group("Размер острова")
@export var island_radius: float = 78.0
@export var inner_clear_radius: float = 6.0

@export_group("Сколько чего растёт")
@export var tree_count: int = 90
@export var rock_count: int = 40
@export var sticks_count: int = 26
@export var small_stone_count: int = 26
@export var vine_count: int = 22
@export var iron_count: int = 12
@export var herb_count: int = 18

@export_group("Мир")
## Зерно генерации. Одно и то же зерно — один и тот же остров.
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
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = world_seed

	_spawn_group(rng, TREE_SCENE, "Tree", tree_count, 2.4)
	_spawn_group(rng, ROCK_SCENE, "Rock", rock_count, 2.2)
	_spawn_group(rng, IRON_SCENE, "IronRock", iron_count, 3.0)
	_spawn_group(rng, GATHER_SCENE, "Sticks", sticks_count, 1.6, &"sticks")
	_spawn_group(rng, GATHER_SCENE, "SmallStone", small_stone_count, 1.6, &"small_stone")
	_spawn_group(rng, GATHER_SCENE, "Vine", vine_count, 1.8, &"vine")
	_spawn_group(rng, GATHER_SCENE, "Herb", herb_count, 1.4, &"herb")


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
func _spawn_group(
	rng: RandomNumberGenerator,
	scene_path: String,
	prefix: String,
	count: int,
	min_distance: float,
	resource_id: StringName = &""
) -> void:
	if count <= 0:
		return
	if not ResourceLoader.exists(scene_path):
		return
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		return

	var placed: Array[Vector3] = []
	var attempts: int = 0
	var max_attempts: int = count * 40
	var index: int = 1

	while placed.size() < count and attempts < max_attempts:
		attempts += 1
		var pos: Vector3 = _random_point(rng)
		if _is_in_clear_zone(pos):
			continue
		var too_close: bool = false
		for other in placed:
			if other.distance_to(pos) < min_distance:
				too_close = true
				break
		if too_close:
			continue
		placed.append(pos)

		var node: Node3D = packed.instantiate() as Node3D
		if node == null:
			continue
		node.name = "%s%d" % [prefix, index]
		index += 1
		add_child(node)
		node.global_position = pos
		node.rotation.y = rng.randf() * TAU

		if resource_id != &"" and node.get("resource_id") != null:
			node.set("resource_id", resource_id)
		if node.has_meta("origin_generated"):
			pass
		node.set_meta("origin_generated", true)


## Случайная точка внутри острова, но не в центре — там стоянка игрока.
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
