class_name Terrain
extends StaticBody3D
## Бесконечный рельеф: height_at(x, z) — чистая static-функция от мировых координат.
## Континентальный шум + FBM-холмы + ridged-горы по маске; плоскость 0 только у spawn_center.
## Чанки рельефа (TerrainChunk) менеджер грузит вокруг игрока в _process.

signal chunk_loaded(coord: Vector2i)
signal chunk_unloaded(coord: Vector2i)

const SEED: int = WorldGenConfig.DEFAULT_SEED
const CELL: float = WorldGenConfig.CELL
const FLAT_RADIUS: float = WorldGenConfig.FLAT_RADIUS
const HILL_HEIGHT: float = WorldGenConfig.HILL_HEIGHT
const HILLS_FREQ: float = WorldGenConfig.HILLS_FREQ
const MOUNTAIN_HEIGHT: float = WorldGenConfig.MOUNTAIN_HEIGHT
const MOUNTAIN_FREQ: float = WorldGenConfig.MOUNTAIN_FREQ
const SEA_LEVEL: float = WorldGenConfig.SEA_LEVEL
const MIN_HEIGHT: float = WorldGenConfig.MIN_HEIGHT
const MAX_HEIGHT: float = WorldGenConfig.MAX_HEIGHT
const SAND_HEIGHT: float = WorldGenConfig.SAND_HEIGHT
const SAND_MIN: float = WorldGenConfig.SAND_MIN
const STONE_HEIGHT: float = WorldGenConfig.STONE_HEIGHT
const SNOW_HEIGHT: float = WorldGenConfig.SNOW_HEIGHT
const MOIST_FOREST: float = 0.12
const MOIST_DIRT: float = -0.12
const MOIST_FREQ: float = WorldGenConfig.MOIST_FREQ
const BIOME_ORDER: Array[String] = ["grass", "forest", "dirt", "sand", "stone", "snow", "water"]
const CHUNK_SIZE: float = WorldGenConfig.CHUNK_SIZE
const LOAD_RADIUS: int = WorldGenConfig.LOAD_RADIUS
const UNLOAD_RADIUS: int = WorldGenConfig.UNLOAD_RADIUS
const CHUNKS_PER_FRAME: int = WorldGenConfig.CHUNKS_PER_FRAME

static var world_seed: int = WorldGenConfig.DEFAULT_SEED
static var spawn_center: Vector3 = Vector3.ZERO

static var _noise_seed: int = -1
static var _continent: FastNoiseLite = null
static var _hills: FastNoiseLite = null
static var _mountains: FastNoiseLite = null
static var _moisture: FastNoiseLite = null
static var _biome_materials: Dictionary = {}

const GRASS_COLOR: Color = Color(0.34, 0.58, 0.2, 1.0)

var _chunks: Dictionary = {}
var _pending: Array[Vector2i] = []
var _center_coord: Vector2i = Vector2i(1 << 30, 1 << 30)


static func set_world(seed_value: int, spawn: Vector3) -> void:
	world_seed = seed_value
	spawn_center = spawn
	_noise_seed = -1
	_continent = null
	_hills = null
	_mountains = null
	_moisture = null
	_reset_chunks()


static func _reset_chunks() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	for node in tree.get_nodes_in_group("terrain"):
		if node != null and is_instance_valid(node) and node.has_method("clear_chunks"):
			node.call("clear_chunks")


func _enter_tree() -> void:
	add_to_group("terrain")
	if WorldGenConfig.pending_active:
		if WorldGenConfig.pending_seed <= 0:
			WorldGenConfig.pending_seed = WorldGenConfig.random_seed()
		WorldGenConfig.world_name = WorldGenConfig.pending_name
		WorldGenConfig.world_type = WorldGenConfig.pending_type
		set_world(WorldGenConfig.pending_seed, WorldGenConfig.pending_spawn)
		WorldGenConfig.pending_active = false


func _ready() -> void:
	_ensure_noise()


func _process(_delta: float) -> void:
	if not is_inside_tree():
		return
	var p: Vector3 = spawn_center
	var player: Node = get_tree().get_first_node_in_group("player")
	if player != null and is_instance_valid(player) and player is Node3D:
		p = (player as Node3D).global_position
	var pco: Vector2i = Vector2i(floori(p.x / CHUNK_SIZE), floori(p.z / CHUNK_SIZE))
	if pco != _center_coord:
		_center_coord = pco
		_rebuild_pending(pco)
	_unload_far(pco)
	_load_some()


func _rebuild_pending(pco: Vector2i) -> void:
	_pending.clear()
	for dx in range(-LOAD_RADIUS, LOAD_RADIUS + 1):
		for dz in range(-LOAD_RADIUS, LOAD_RADIUS + 1):
			var c: Vector2i = Vector2i(pco.x + dx, pco.y + dz)
			if not _chunks.has(c):
				_pending.append(c)
	_pending.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var da: int = (a.x - pco.x) * (a.x - pco.x) + (a.y - pco.y) * (a.y - pco.y)
		var db: int = (b.x - pco.x) * (b.x - pco.x) + (b.y - pco.y) * (b.y - pco.y)
		return da < db
	)


func _load_some() -> void:
	var built: int = 0
	while built < CHUNKS_PER_FRAME and not _pending.is_empty():
		var coord: Vector2i = _pending.pop_front()
		if _chunks.has(coord):
			continue
		var chunk: TerrainChunk = TerrainChunk.build(coord)
		add_child(chunk)
		_chunks[coord] = chunk
		built += 1
		chunk_loaded.emit(coord)


func _unload_far(pco: Vector2i) -> void:
	for raw_key in _chunks.keys():
		var c: Vector2i = raw_key
		var dx: int = absi(c.x - pco.x)
		var dz: int = absi(c.y - pco.y)
		if maxi(dx, dz) > UNLOAD_RADIUS:
			var chunk: Node = _chunks[c] as Node
			_chunks.erase(c)
			chunk_unloaded.emit(c)
			if chunk != null and is_instance_valid(chunk):
				chunk.queue_free()


func clear_chunks() -> void:
	for raw_key in _chunks.keys():
		var c: Vector2i = raw_key
		var chunk: Node = _chunks[c] as Node
		chunk_unloaded.emit(c)
		if chunk != null and is_instance_valid(chunk):
			chunk.queue_free()
	_chunks.clear()
	_pending.clear()
	_center_coord = Vector2i(1 << 30, 1 << 30)


func chunk_count() -> int:
	return _chunks.size()


func loaded_coords() -> Array:
	return _chunks.keys()


## Детерминированная высота земли в точке (x, z). У spawn_center ровно SEA_LEVEL.
static func height_at(x: float, z: float) -> float:
	_ensure_noise()
	var cont: float = _continent.get_noise_2d(x, z) * WorldGenConfig.CONTINENT_AMPLITUDE
	var hills: float = _hills.get_noise_2d(x, z) * HILL_HEIGHT
	var m: float = _mountains.get_noise_2d(x, z)
	var ridge: float = 1.0 - absf(m)
	ridge = ridge * ridge
	var mask: float = smoothstep(0.35, 0.72, cont / WorldGenConfig.CONTINENT_AMPLITUDE)
	var h: float = cont + hills + ridge * MOUNTAIN_HEIGHT * mask
	h = clampf(h, MIN_HEIGHT, MAX_HEIGHT)
	var d: float = Vector2(x - spawn_center.x, z - spawn_center.z).length()
	if d <= FLAT_RADIUS:
		return SEA_LEVEL
	var t: float = smoothstep(FLAT_RADIUS, FLAT_RADIUS * 2.0, d)
	return lerpf(SEA_LEVEL, h, t)


static func _ensure_noise() -> void:
	if _hills != null and _noise_seed == world_seed:
		return
	_noise_seed = world_seed
	_continent = FastNoiseLite.new()
	_continent.seed = world_seed
	_continent.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_continent.frequency = WorldGenConfig.CONTINENT_FREQ
	_continent.fractal_type = FastNoiseLite.FRACTAL_FBM
	_continent.fractal_octaves = 4
	_continent.fractal_gain = 0.5
	_hills = FastNoiseLite.new()
	_hills.seed = world_seed + 101
	_hills.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_hills.frequency = HILLS_FREQ
	_hills.fractal_type = FastNoiseLite.FRACTAL_FBM
	_hills.fractal_octaves = 4
	_hills.fractal_gain = 0.5
	_mountains = FastNoiseLite.new()
	_mountains.seed = world_seed + 202
	_mountains.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_mountains.frequency = MOUNTAIN_FREQ
	_mountains.fractal_type = FastNoiseLite.FRACTAL_FBM
	_mountains.fractal_octaves = 3
	_mountains.fractal_gain = 0.45
	_moisture = FastNoiseLite.new()
	_moisture.seed = world_seed + 303
	_moisture.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_moisture.frequency = MOIST_FREQ
	_moisture.fractal_type = FastNoiseLite.FRACTAL_FBM
	_moisture.fractal_octaves = 3
	_moisture.fractal_gain = 0.5


static func moisture_at(x: float, z: float) -> float:
	_ensure_noise()
	return _moisture.get_noise_2d(x, z)


static func biome_at(x: float, z: float) -> String:
	return biome_at_height(x, z, height_at(x, z))


## Биом по готовой высоте h — чтобы не сэмплировать шум высоты дважды.
static func biome_at_height(x: float, z: float, h: float) -> String:
	if h < SAND_MIN:
		return "water"
	if h <= SAND_HEIGHT:
		return "sand"
	if h >= SNOW_HEIGHT:
		return "snow"
	if h >= STONE_HEIGHT:
		return "stone"
	var m: float = moisture_at(x, z)
	if m > MOIST_FOREST:
		return "forest"
	if m < MOIST_DIRT:
		return "dirt"
	return "grass"


## Перепад высот на площадке радиуса radius: max − min по центру и 16 точкам (8 на радиусе, 8 на половине).
static func flat_delta(x: float, z: float, radius: float) -> float:
	var h: float = height_at(x, z)
	var h_min: float = h
	var h_max: float = h
	for i in 8:
		var ang: float = float(i) * TAU / 8.0
		var dx: float = cos(ang) * radius
		var dz: float = sin(ang) * radius
		h = height_at(x + dx, z + dz)
		h_min = minf(h_min, h)
		h_max = maxf(h_max, h)
		h = height_at(x + dx * 0.5, z + dz * 0.5)
		h_min = minf(h_min, h)
		h_max = maxf(h_max, h)
	return h_max - h_min


## Ровная и сухая площадка: центр выше уровня воды и перепад меньше max_delta.
static func is_flat(x: float, z: float, radius: float, max_delta: float = 1.0) -> bool:
	var h: float = height_at(x, z)
	if h < SEA_LEVEL:
		return false
	return flat_delta(x, z, radius) < max_delta


## Ближайшая ровная сухая точка: сначала сама (x, z), затем кольца до search_radius с шагом 4 м по 12 направлений.
## Если не нашли — Vector3.INF.
static func find_flat_spot(x: float, z: float, radius: float, max_delta: float = 1.0, search_radius: float = 40.0) -> Vector3:
	if is_flat(x, z, radius, max_delta):
		return Vector3(x, height_at(x, z), z)
	var ring: float = 4.0
	while ring <= search_radius:
		for i in 12:
			var ang: float = float(i) * TAU / 12.0
			var px: float = x + cos(ang) * ring
			var pz: float = z + sin(ang) * ring
			if is_flat(px, pz, radius, max_delta):
				return Vector3(px, height_at(px, pz), pz)
		ring += 4.0
	return Vector3.INF


static func biome_material(biome: String) -> StandardMaterial3D:
	if _biome_materials.has(biome):
		return _biome_materials[biome] as StandardMaterial3D
	var base_key: String = "grass" if biome == "forest" else biome
	var tint: Color = Color(1.0, 1.0, 1.0, 1.0)
	if biome == "forest":
		tint = Color(0.72, 0.86, 0.66, 1.0)
	if not SurfaceTextures.has_surface(base_key):
		tint = GRASS_COLOR
		if biome == "forest":
			tint = Color(0.24, 0.42, 0.14, 1.0)
		elif biome == "dirt":
			tint = Color(0.45, 0.34, 0.22, 1.0)
		elif biome == "sand":
			tint = Color(0.82, 0.74, 0.52, 1.0)
		elif biome == "stone":
			tint = Color(0.55, 0.55, 0.55, 1.0)
		elif biome == "snow":
			tint = Color(0.92, 0.94, 0.97, 1.0)
		elif biome == "water":
			tint = Color(0.16, 0.36, 0.52, 1.0)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	var tile: float = 102.0 if biome == "sand" else 107.0
	SurfaceTextures.apply_to_material(mat, base_key, tile, tile, 0.8, tint)
	mat = SurfaceTextures.make_matte(mat)
	_biome_materials[biome] = mat
	return mat
