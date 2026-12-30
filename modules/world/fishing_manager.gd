extends Node3D

const MAX_PER_CHUNK: int = 2
const MIN_DEPTH: float = 0.6
const MAX_DEPTH: float = 1.8
const SHORE_HEIGHT: float = 0.0
const SEED_STREAM: int = 31
const SHORE_DIRS: Array[Vector2] = [
	Vector2(1.0, 0.0), Vector2(-1.0, 0.0), Vector2(0.0, 1.0), Vector2(0.0, -1.0),
	Vector2(1.0, 1.0), Vector2(1.0, -1.0), Vector2(-1.0, 1.0), Vector2(-1.0, -1.0),
]

var _terrain: Node = null
var _spots: Dictionary = {}
var _seed_value: int = 0


func _enter_tree() -> void:
	_bind_terrain()


func _bind_terrain() -> void:
	if _terrain != null and not is_instance_valid(_terrain):
		_terrain = null
	var t: Node = get_tree().get_first_node_in_group("terrain")
	if t == null or t == _terrain:
		return
	_terrain = t
	_terrain.connect("chunk_loaded", Callable(self, "_on_chunk_loaded"))
	_terrain.connect("chunk_unloaded", Callable(self, "_on_chunk_unloaded"))
	_seed_value = Terrain.world_seed
	for coord in _terrain.call("loaded_coords"):
		_on_chunk_loaded(coord)


func _process(_delta: float) -> void:
	if _terrain == null or not is_instance_valid(_terrain):
		_bind_terrain()
		if _terrain == null:
			return
	if Terrain.world_seed == _seed_value:
		return
	for coord in _spots:
		for node in _spots[coord]:
			if is_instance_valid(node):
				node.queue_free()
	_spots.clear()
	_seed_value = Terrain.world_seed
	for c in _terrain.call("loaded_coords"):
		_on_chunk_loaded(c)


func _on_chunk_loaded(coord: Vector2i) -> void:
	if _spots.has(coord) or _terrain == null or not is_instance_valid(_terrain):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([coord.x, coord.y, Terrain.world_seed, SEED_STREAM])
	var step: float = float(WorldGenConfig.CELL)
	var origin_x: float = float(coord.x) * WorldGenConfig.CHUNK_SIZE
	var origin_z: float = float(coord.y) * WorldGenConfig.CHUNK_SIZE
	var candidates: Array[Vector2] = []
	for i in range(WorldGenConfig.CHUNK_CELLS):
		for j in range(WorldGenConfig.CHUNK_CELLS):
			var x: float = origin_x + (float(i) + 0.5) * step
			var z: float = origin_z + (float(j) + 0.5) * step
			var h: float = Terrain.height_at(x, z)
			if h < -MAX_DEPTH or h > -MIN_DEPTH:
				continue
			var shore: bool = false
			for dist in [step, step * 2.0]:
				for dir in SHORE_DIRS:
					if Terrain.height_at(x + dir.x * dist, z + dir.y * dist) > SHORE_HEIGHT:
						shore = true
						break
				if shore:
					break
			if shore:
				candidates.append(Vector2(x, z))
	for k in range(candidates.size() - 1, 0, -1):
		var swap: int = rng.randi_range(0, k)
		var tmp: Vector2 = candidates[k]
		candidates[k] = candidates[swap]
		candidates[swap] = tmp
	var nodes: Array[Node3D] = []
	var count: int = mini(MAX_PER_CHUNK, candidates.size())
	for idx in range(count):
		var point: Vector2 = candidates[idx]
		var spot: FishingSpot = FishingSpot.new()
		spot.position = Vector3(point.x, WorldGenConfig.SEA_LEVEL + 0.02, point.y)
		spot.set_meta("origin_chunk", coord)
		add_child(spot)
		nodes.append(spot)
	_spots[coord] = nodes


func _on_chunk_unloaded(coord: Vector2i) -> void:
	if not _spots.has(coord):
		return
	for node in _spots[coord]:
		if is_instance_valid(node):
			node.queue_free()
	_spots.erase(coord)
