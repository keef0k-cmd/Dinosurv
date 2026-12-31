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
const HILL2_HEIGHT: float = WorldGenConfig.HILL2_HEIGHT
const HILLS2_FREQ: float = WorldGenConfig.HILLS2_FREQ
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
const RIVER_FREQ: float = WorldGenConfig.RIVER_FREQ
const RIVER_WIDTH: float = WorldGenConfig.RIVER_WIDTH
const RIVER_DEPTH: float = WorldGenConfig.RIVER_DEPTH
const RIVER_WATER_DEPTH: float = WorldGenConfig.RIVER_WATER_DEPTH
const RIVER_CONT_LO: float = WorldGenConfig.RIVER_CONT_LO
const RIVER_CONT_HI: float = WorldGenConfig.RIVER_CONT_HI
const RIVER_SPAWN_FROM: float = WorldGenConfig.RIVER_SPAWN_FROM
const RIVER_SPAWN_FULL: float = WorldGenConfig.RIVER_SPAWN_FULL
const BIOME_ORDER: Array[String] = ["grass", "forest", "dirt", "sand", "stone", "snow", "water", "river"]
const CHUNK_SIZE: float = WorldGenConfig.CHUNK_SIZE
const LOAD_RADIUS: int = WorldGenConfig.LOAD_RADIUS
const UNLOAD_RADIUS: int = WorldGenConfig.UNLOAD_RADIUS
const CHUNKS_PER_FRAME: int = WorldGenConfig.CHUNKS_PER_FRAME
const CHUNK_BUDGET_US: int = WorldGenConfig.CHUNK_BUDGET_US
const SPIKE_LOG_INTERVAL_MS: int = 5000

static var world_seed: int = WorldGenConfig.DEFAULT_SEED
static var spawn_center: Vector3 = Vector3.ZERO

static var _noise_seed: int = -1
static var _continent: FastNoiseLite = null
static var _hills: FastNoiseLite = null
static var _hills2: FastNoiseLite = null
static var _mountains: FastNoiseLite = null
static var _moisture: FastNoiseLite = null
static var _river: FastNoiseLite = null
static var _biome_materials: Dictionary = {}

const TERRAIN_SHADER_PATH: String = "res://core/shaders/terrain.gdshader"
const TERRAIN_KEYS: Array[String] = ["grass", "dirt", "sand", "stone", "snow"]
static var _terrain_shader: Shader = null
static var _terrain_material: ShaderMaterial = null
static var _wetness: float = 0.0
const RIVER_SHADER_PATH: String = "res://core/shaders/sea.gdshader"
static var _river_material: ShaderMaterial = null

const GRASS_COLOR: Color = Color(0.34, 0.58, 0.2, 1.0)
const GRASS_BIOME_COLORS: Dictionary = {
	"grass": Color(0.34, 0.58, 0.2, 1.0),
	"forest": Color(0.24, 0.42, 0.14, 1.0),
	"dirt": Color(0.42, 0.52, 0.22, 1.0),
	"stone": Color(0.42, 0.48, 0.36, 1.0),
	"sand": Color(0.55, 0.5, 0.25, 1.0),
	"snow": Color(0.52, 0.64, 0.52, 1.0),
}


static func grass_color(biome: String, moisture: float = 0.0) -> Color:
	var base: Color = GRASS_BIOME_COLORS.get(biome, GRASS_COLOR) as Color
	var wet: float = clampf((moisture - MOIST_DIRT) / maxf(MOIST_FOREST - MOIST_DIRT, 0.001), 0.0, 1.0)
	var deep: Color = Color(base.r * 0.8, base.g * 0.95, base.b * 0.78, base.a)
	return base.lerp(deep, wet * 0.35)

var _chunks: Dictionary = {}
var _pending: Array[Vector2i] = []
var _center_coord: Vector2i = Vector2i(1 << 30, 1 << 30)
var _player: Node3D = null
var _player_lookup_ms: int = -1000
var _built_total: int = 0
var _spike_log_ms: int = -100000


static func set_world(seed_value: int, spawn: Vector3) -> void:
	world_seed = seed_value
	spawn_center = spawn
	_noise_seed = -1
	_continent = null
	_hills = null
	_hills2 = null
	_mountains = null
	_moisture = null
	_river = null
	set_wetness(0.0)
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


const RIVER_WATER_SCRIPT: Script = preload("res://modules/world/river_water_volume.gd")

func _ready() -> void:
	_ensure_noise()
	_prewarm_materials()
	_ensure_river_water()


func _ensure_river_water() -> void:
	if not WorldGenConfig.RIVERS_ENABLED:
		return
	if get_node_or_null("RiverWater") != null:
		return
	var rw: Node3D = RIVER_WATER_SCRIPT.new() as Node3D
	if rw == null:
		return
	rw.name = "RiverWater"
	add_child(rw)


func _prewarm_materials() -> void:
	for biome in BIOME_ORDER:
		if not _biome_materials.has(biome):
			biome_material(biome)


func _process(_delta: float) -> void:
	if not is_inside_tree():
		return
	if _player == null or not is_instance_valid(_player):
		_player = null
		var now_ms: int = Time.get_ticks_msec()
		if now_ms - _player_lookup_ms >= 500:
			_player_lookup_ms = now_ms
			_player = get_tree().get_first_node_in_group("player") as Node3D
	var p: Vector3 = spawn_center
	if _player != null:
		p = _player.global_position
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
	if _pending.is_empty():
		return
	var built: int = 0
	var spent_us: int = 0
	var t0: int = Time.get_ticks_usec()
	while built < CHUNKS_PER_FRAME and not _pending.is_empty():
		if built > 0 and Time.get_ticks_usec() - t0 >= CHUNK_BUDGET_US:
			break
		var coord: Vector2i = _pending.pop_front()
		if _chunks.has(coord):
			continue
		var tb: int = Time.get_ticks_usec()
		var chunk: TerrainChunk = TerrainChunk.build(coord)
		spent_us += Time.get_ticks_usec() - tb
		add_child(chunk)
		_chunks[coord] = chunk
		built += 1
		chunk_loaded.emit(coord)
	if built > 0:
		_built_total += built
	if built > 1 and spent_us > 150000:
		var now_ms: int = Time.get_ticks_msec()
		if now_ms - _spike_log_ms >= SPIKE_LOG_INTERVAL_MS:
			_spike_log_ms = now_ms
			var frame: int = Engine.get_process_frames()
			print("Terrain: построено %d чанков за %d us в кадре %d (всего %d, в очереди %d)" % [built, spent_us, frame, _built_total, _pending.size()])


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
static func base_height_at(x: float, z: float) -> float:
	_ensure_noise()
	var cont: float = _continent.get_noise_2d(x, z) * WorldGenConfig.CONTINENT_AMPLITUDE
	var hills: float = _hills.get_noise_2d(x, z) * HILL_HEIGHT + _hills2.get_noise_2d(x, z) * HILL2_HEIGHT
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


static func river_mask_at(x: float, z: float) -> float:
	if not WorldGenConfig.RIVERS_ENABLED:
		return 0.0
	_ensure_noise()
	var m: float = absf(_river.get_noise_2d(x, z))
	if m >= RIVER_WIDTH:
		return 0.0
	var cf: float = _continent.get_noise_2d(x, z)
	if cf >= RIVER_CONT_HI:
		return 0.0
	var d: float = Vector2(x - spawn_center.x, z - spawn_center.z).length()
	if d <= RIVER_SPAWN_FROM:
		return 0.0
	var fade: float = (1.0 - smoothstep(RIVER_CONT_LO, RIVER_CONT_HI, cf)) * smoothstep(RIVER_SPAWN_FROM, RIVER_SPAWN_FULL, d)
	return (1.0 - m / RIVER_WIDTH) * fade


static func height_at(x: float, z: float) -> float:
	var h: float = base_height_at(x, z)
	var mask: float = river_mask_at(x, z)
	if mask <= 0.0:
		return h
	return h - RIVER_DEPTH * mask


static func height_with_mask(x: float, z: float, mask: float) -> float:
	return base_height_at(x, z) - RIVER_DEPTH * mask


static func river_axis_point(x: float, z: float) -> Vector2:
	_ensure_noise()
	var px: float = x
	var pz: float = z
	for k in 3:
		var n: float = _river.get_noise_2d(px, pz)
		var gx: float = (_river.get_noise_2d(px + 0.5, pz) - _river.get_noise_2d(px - 0.5, pz))
		var gz: float = (_river.get_noise_2d(px, pz + 0.5) - _river.get_noise_2d(px, pz - 0.5))
		var gl: float = gx * gx + gz * gz
		if gl < 0.000001:
			break
		var step: Vector2 = Vector2(gx, gz) * (n / gl)
		var sl: float = step.length()
		if sl > 8.0:
			step *= 8.0 / sl
		px -= step.x
		pz -= step.y
	return Vector2(px, pz)


static func river_water_level(x: float, z: float) -> float:
	var mask: float = river_mask_at(x, z)
	if mask <= 0.0:
		return base_height_at(x, z)
	var axis: Vector2 = river_axis_point(x, z)
	var level: float = _river_level_base(axis) - RIVER_DEPTH * mask + RIVER_WATER_DEPTH * mask
	return lerpf(base_height_at(x, z), level, clampf(mask / 0.1, 0.0, 1.0))


static func _river_level_base(axis: Vector2) -> float:
	_ensure_noise()
	var gx: float = _river.get_noise_2d(axis.x + 0.5, axis.y) - _river.get_noise_2d(axis.x - 0.5, axis.y)
	var gz: float = _river.get_noise_2d(axis.x, axis.y + 0.5) - _river.get_noise_2d(axis.x, axis.y - 0.5)
	var gl: float = gx * gx + gz * gz
	if gl < 0.000001:
		return base_height_at(axis.x, axis.y)
	var t: Vector2 = Vector2(-gz, gx).normalized()
	var span: float = 24.0
	var b: float = (base_height_at(axis.x - t.x * span, axis.y - t.y * span) + 2.0 * base_height_at(axis.x, axis.y) + base_height_at(axis.x + t.x * span, axis.y + t.y * span)) * 0.25
	return b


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
	_hills2 = FastNoiseLite.new()
	_hills2.seed = world_seed + 404
	_hills2.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_hills2.frequency = HILLS2_FREQ
	_hills2.fractal_type = FastNoiseLite.FRACTAL_FBM
	_hills2.fractal_octaves = 3
	_hills2.fractal_gain = 0.5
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
	_river = FastNoiseLite.new()
	_river.seed = world_seed + 505
	_river.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_river.frequency = RIVER_FREQ
	_river.fractal_type = FastNoiseLite.FRACTAL_FBM
	_river.fractal_octaves = 2
	_river.fractal_gain = 0.25


static func moisture_at(x: float, z: float) -> float:
	_ensure_noise()
	return _moisture.get_noise_2d(x, z)


static func biome_at(x: float, z: float) -> String:
	return biome_at_height(x, z, height_at(x, z))


## Биом по готовой высоте h — чтобы не сэмплировать шум высоты дважды.
static func biome_at_height(x: float, z: float, h: float) -> String:
	return biome_at_moisture(x, z, h, moisture_at(x, z))


static func biome_at_moisture(x: float, z: float, h: float, m: float) -> String:
	if h <= SEA_LEVEL:
		return "water"
	if h < SAND_MIN:
		return "water"
	if h > SAND_HEIGHT and river_mask_at(x, z) > 0.5:
		return "river"
	if h <= SAND_HEIGHT:
		return "sand"
	if h >= SNOW_HEIGHT:
		return "snow"
	if h >= STONE_HEIGHT:
		return "stone"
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
	if river_mask_at(x, z) > 0.1:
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
	var base_key: String = biome
	if biome == "water":
		base_key = "sand"
	elif biome == "forest":
		base_key = "grass"
	elif biome == "river":
		base_key = "dirt"
	var tint: Color = Color(1.0, 1.0, 1.0, 1.0)
	if biome == "forest":
		tint = Color(0.72, 0.86, 0.66, 1.0)
	if biome == "water":
		tint = Color(0.55, 0.55, 0.55, 1.0)
	if not SurfaceTextures.has_surface(base_key):
		tint = GRASS_COLOR
		if biome == "forest":
			tint = grass_color("forest", MOIST_FOREST * 0.5)
		elif biome == "grass":
			tint = grass_color("grass", 0.0)
		elif biome == "dirt":
			tint = Color(0.45, 0.34, 0.22, 1.0)
		elif biome == "river":
			tint = Color(0.45, 0.34, 0.22, 1.0)
		elif biome == "sand":
			tint = Color(0.82, 0.74, 0.52, 1.0)
		elif biome == "stone":
			tint = Color(0.55, 0.55, 0.55, 1.0)
		elif biome == "snow":
			tint = Color(0.92, 0.94, 0.97, 1.0)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	var tile: float = 102.0 if (biome == "sand" or biome == "water") else 107.0
	if not SurfaceTextures.apply_to_material(mat, base_key, tile, tile, 0.8, tint):
		SurfaceTextures.make_matte(mat)
	_biome_materials[biome] = mat
	return mat


static func terrain_material() -> ShaderMaterial:
	if _terrain_material != null:
		return _terrain_material
	if _terrain_shader == null:
		_terrain_shader = load(TERRAIN_SHADER_PATH) as Shader
	if _terrain_shader == null:
		return null
	for key in TERRAIN_KEYS:
		if SurfaceTextures.get_albedo(key) == null or SurfaceTextures.get_normal(key) == null:
			return null
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = _terrain_shader
	for key in TERRAIN_KEYS:
		mat.set_shader_parameter(key + "_albedo", SurfaceTextures.get_albedo(key))
		mat.set_shader_parameter(key + "_normal", SurfaceTextures.get_normal(key))
	for key in TERRAIN_KEYS:
		var rough: Texture2D = SurfaceTextures.get_roughness(key)
		if rough != null:
			mat.set_shader_parameter(key + "_rough", rough)
		var ao: Texture2D = SurfaceTextures.get_ao(key)
		if ao != null:
			mat.set_shader_parameter(key + "_ao", ao)
	mat.set_shader_parameter("uv_scale", 102.0)
	mat.set_shader_parameter("normal_strength", 0.8)
	mat.set_shader_parameter("forest_tint", Color(0.72, 0.86, 0.66))
	mat.set_shader_parameter("wet_tint", 0.62)
	mat.set_shader_parameter("sea_level", SEA_LEVEL)
	mat.set_shader_parameter("pbr_strength", 0.85)
	mat.set_shader_parameter("ao_strength", 0.75)
	mat.set_shader_parameter("wetness", _wetness)
	_terrain_material = mat
	return mat


static func set_wetness(w: float) -> void:
	_wetness = clampf(w, 0.0, 1.0)
	if _terrain_material != null:
		_terrain_material.set_shader_parameter("wetness", _wetness)
	SurfaceTextures.set_wetness(_wetness)


static func river_material() -> ShaderMaterial:
	if _river_material != null:
		return _river_material
	var shader_res: Shader = load(RIVER_SHADER_PATH) as Shader
	if shader_res == null:
		return null
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader_res
	mat.set_shader_parameter("shallow_color", Color(0.15, 0.42, 0.40))
	mat.set_shader_parameter("deep_color", Color(0.04, 0.18, 0.20))
	mat.set_shader_parameter("wave_scale", 0.12)
	mat.set_shader_parameter("wave_speed", 0.9)
	mat.set_shader_parameter("wave_height", 0.08)
	mat.set_shader_parameter("alpha_shallow", 0.32)
	mat.set_shader_parameter("alpha_deep", 0.72)
	mat.set_shader_parameter("foam_depth", 0.25)
	mat.set_shader_parameter("water_roughness", 0.12)
	mat.set_shader_parameter("water_specular", 0.55)
	mat.set_shader_parameter("reflection_strength", 0.0)
	_river_material = mat
	return mat
