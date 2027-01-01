extends Node3D

const GRASS_PER_CHUNK: int = 400
const FLOWER_PER_CHUNK: int = 80
const BUSH_PER_CHUNK: int = 16
const BUSH_DECOR_KEYS: Array[String] = ["bush_plant_1", "flower_bush_plant_2", "flower_bush_petals_1"]
const BUSH_BIOME_DENSITY: Dictionary = {
	"forest": 1.0,
	"grass": 0.8,
	"dirt": 0.4,
	"stone": 0.15,
	"sand": 0.1,
}
const GRASS_BIOME_DENSITY: Dictionary = {
	"forest": 1.0,
	"grass": 1.0,
	"dirt": 0.7,
	"stone": 0.3,
	"sand": 0.25,
	"snow": 0.15,
	"river": 0.7,
}
const FLOWER_BIOME_DENSITY: Dictionary = {
	"forest": 1.0,
	"grass": 1.0,
	"dirt": 0.5,
	"river": 0.5,
	"stone": 0.15,
	"sand": 0.2,
}
const MIN_HEIGHT: float = 0.05
const MAX_HEIGHT: float = 11.0
const MIN_MOISTURE: float = -0.08
const MAX_SLOPE: float = 0.55
const SEED_SALT: int = 71
const SETTINGS_PATH: String = UiTheme.SETTINGS_PATH
const SETTINGS_SECTION: String = "video"
const SETTINGS_KEY: String = "quality_preset"
const QUALITY_SCALES: Array[float] = [0.5, 0.75, 1.0, 1.0]
const Q_CHECK_INTERVAL: float = 1.0
const LOD_FULL_DIST: float = 45.0
const LOD_HALF_DIST: float = 70.0
const LOD_FULL_BACK: float = 39.0
const LOD_HALF_BACK: float = 63.0
const LOD_INTERVAL: float = 0.2

const FloraVisual := preload("res://core/scripts/flora_visual.gd")

var _terrain: Node = null
var _assets: Dictionary = {}
var _grass_keys: Array = []
var _flower_keys: Array = []
var _bush_keys: Array = []
var _tint_mats: Dictionary = {}
var _biome_keys: Dictionary = {}
var _chunks: Dictionary = {}
var _q_preset: int = 2
var _q_mtime: int = -1
var _q_timer: float = 0.0
var _lod_timer: float = 0.0


func _enter_tree() -> void:
	_unbind_terrain()
	_bind_terrain()
	_terrain = get_tree().get_first_node_in_group("terrain")
	_reset_world()


func _exit_tree() -> void:
	_unbind_terrain()


func _ready() -> void:
	if _terrain == null:
		_bind_terrain()
	_refresh_quality_preset()
	_refresh_loaded()


func _bind_terrain() -> void:
	var t: Node = get_tree().get_first_node_in_group("terrain")
	if t == null:
		return
	_terrain = t
	if not t.is_connected("chunk_loaded", Callable(self, "_on_chunk_loaded")):
		t.connect("chunk_loaded", Callable(self, "_on_chunk_loaded"))
	if not t.is_connected("chunk_unloaded", Callable(self, "_on_chunk_unloaded")):
		t.connect("chunk_unloaded", Callable(self, "_on_chunk_unloaded"))


func _unbind_terrain() -> void:
	if _terrain == null or not is_instance_valid(_terrain):
		_terrain = null
		return
	if _terrain.is_connected("chunk_loaded", Callable(self, "_on_chunk_loaded")):
		_terrain.disconnect("chunk_loaded", Callable(self, "_on_chunk_loaded"))
	if _terrain.is_connected("chunk_unloaded", Callable(self, "_on_chunk_unloaded")):
		_terrain.disconnect("chunk_unloaded", Callable(self, "_on_chunk_unloaded"))
	_terrain = null


func _reset_world() -> void:
	for key in _chunks.keys():
		var item: Variant = _chunks[key]
		_chunks.erase(key)
		if item is Array:
			for n in item as Array:
				if n != null and is_instance_valid(n):
					(n as Node).queue_free()
	_chunks.clear()
	_refresh_loaded()


func _refresh_loaded() -> void:
	if _terrain == null or not is_instance_valid(_terrain):
		return
	var coords: Array = _terrain.call("loaded_coords")
	for c in coords:
		if c is Vector2i:
			_on_chunk_loaded(c as Vector2i)


func _ensure_assets() -> void:
	if not _assets.is_empty():
		return
	var groups: Dictionary = {"grass": [], "flower": [], "bush": []}
	for cat in groups.keys():
		for key in FloraModels.by_category(String(cat)):
			if cat == "flower" and not String(key).contains("_clump"):
				continue
			if cat == "bush" and not BUSH_DECOR_KEYS.has(String(key)):
				continue
			var rec: Variant = FloraModels.get_model(key)
			if not (rec is Dictionary):
				continue
			var info: Dictionary = FloraVisual.mesh_for_wind(String((rec as Dictionary)["file"]), String((rec as Dictionary)["node"]), float((rec as Dictionary)["height"]), bool((rec as Dictionary).get("card", false)) or cat == "grass" or cat == "flower")
			if info.is_empty():
				continue
			var mesh: Mesh = (info["mesh"] as Mesh).duplicate() as Mesh
			var mats: Array = info["materials"] as Array
			for i in range(mats.size()):
				if mats[i] != null:
					mesh.surface_set_material(i, mats[i] as Material)
			info["mesh"] = mesh
			_assets[String(key)] = info
			(groups[cat] as Array).append(String(key))
	_grass_keys = groups["grass"] as Array
	_flower_keys = groups["flower"] as Array
	_bush_keys = groups["bush"] as Array


func _chunk_biome(cx: float, cz: float) -> String:
	var chunk_size: float = float(WorldGenConfig.CHUNK_CELLS) * WorldGenConfig.CELL
	var q: float = chunk_size * 0.25
	var counts: Dictionary = {}
	for ox in [-q, q]:
		for oz in [-q, q]:
			var x: float = cx + float(ox)
			var z: float = cz + float(oz)
			var b: String = Terrain.biome_at(x, z)
			counts[b] = int(counts.get(b, 0)) + 1
	var best: String = ""
	var best_n: int = 0
	for b in counts.keys():
		if int(counts[b]) > best_n:
			best_n = int(counts[b])
			best = String(b)
	if best_n >= 3 or best == "":
		return best
	return Terrain.biome_at(cx, cz)


func _biome_keys_for(base_keys: Array, biome: String) -> Array:
	var cache_key: String = "%s|%s" % [biome, str(base_keys)]
	if _biome_keys.has(cache_key):
		return _biome_keys[cache_key] as Array
	var out: Array = []
	for key in FloraModels.for_biome(biome):
		if base_keys.has(key):
			out.append(String(key))
	if out.is_empty():
		out = base_keys
	_biome_keys[cache_key] = out
	return out


func _tint_for(key: String, biome: String, info: Dictionary) -> Material:
	if not _grass_keys.has(key):
		return null
	var mesh: Mesh = info["mesh"] as Mesh
	if mesh == null or mesh.get_surface_count() != 1:
		return null
	var ck: String = "%s|%s" % [key, biome]
	if _tint_mats.has(ck):
		return _tint_mats[ck] as Material
	var mats: Array = info["materials"] as Array
	if mats.is_empty():
		return null
	var tint: Color = Terrain.grass_color(biome, 0.0)
	var sh: ShaderMaterial = mats[0] as ShaderMaterial
	if sh != null:
		var smat: ShaderMaterial = sh.duplicate() as ShaderMaterial
		var scol: Variant = sh.get_shader_parameter("albedo_col")
		var col: Color = scol as Color if scol is Color else Color(1.0, 1.0, 1.0, 1.0)
		smat.set_shader_parameter("albedo_col", Color(col.r * tint.r, col.g * tint.g, col.b * tint.b, col.a))
		_tint_mats[ck] = smat
		return smat
	var base: StandardMaterial3D = mats[0] as StandardMaterial3D
	if base == null:
		return null
	var mat: StandardMaterial3D = base.duplicate() as StandardMaterial3D
	mat.albedo_color = Color(base.albedo_color.r * tint.r, base.albedo_color.g * tint.g, base.albedo_color.b * tint.b, base.albedo_color.a)
	_tint_mats[ck] = mat
	return mat


func _pick_keys(keys: Array, rng: RandomNumberGenerator) -> String:
	if keys.is_empty():
		return ""
	return String(keys[rng.randi_range(0, keys.size() - 1)])


func _read_quality_preset() -> int:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return 2
	return clampi(int(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY, 2)), 0, QUALITY_SCALES.size() - 1)


func _refresh_quality_preset() -> void:
	var mtime: int = FileAccess.get_modified_time(SETTINGS_PATH)
	if mtime == _q_mtime:
		return
	_q_mtime = mtime
	_q_preset = _read_quality_preset()


func _quality_scale() -> float:
	if _q_preset < 0 or _q_preset >= QUALITY_SCALES.size():
		return 1.0
	return QUALITY_SCALES[_q_preset]


func _update_lod() -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return
	var cam_pos: Vector3 = cam.global_position
	for key in _chunks.keys():
		var item: Variant = _chunks[key]
		if not (item is Array):
			continue
		for n in item as Array:
			if n == null or not is_instance_valid(n) or not (n is MultiMeshInstance3D):
				continue
			var mmi: MultiMeshInstance3D = n as MultiMeshInstance3D
			var mm: MultiMesh = mmi.multimesh
			if mm == null:
				continue
			var total: int = mm.instance_count
			if total <= 0:
				continue
			var dist: float = cam_pos.distance_to(mmi.global_transform * mmi.custom_aabb.get_center())
			var cur: int = int(mmi.get_meta("lod_tier", -1))
			var tier: int = _lod_tier_for(dist, cur)
			if tier != cur:
				mmi.set_meta("lod_tier", tier)
			var vis: int = total if tier == 2 else (total >> 1 if tier == 1 else 0)
			mm.visible_instance_count = vis
			mmi.visible = vis > 0


func _lod_tier_for(dist: float, cur: int) -> int:
	if cur < 0:
		return 2 if dist <= LOD_FULL_DIST else (1 if dist <= LOD_HALF_DIST else 0)
	if cur == 2:
		if dist <= LOD_FULL_DIST:
			return 2
		return 1 if dist <= LOD_HALF_DIST else 0
	if cur == 1:
		if dist < LOD_FULL_BACK:
			return 2
		return 1 if dist <= LOD_HALF_DIST else 0
	if dist < LOD_FULL_BACK:
		return 2
	return 1 if dist < LOD_HALF_BACK else 0


func _on_chunk_loaded(coord: Vector2i) -> void:
	if _chunks.has(coord):
		return
	_ensure_assets()
	if _assets.is_empty():
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([coord.x, coord.y, Terrain.world_seed, SEED_SALT])
	var chunk_size: float = float(WorldGenConfig.CHUNK_CELLS) * WorldGenConfig.CELL
	var origin_x: float = float(coord.x) * chunk_size
	var origin_z: float = float(coord.y) * chunk_size
	var biome: String = _chunk_biome(origin_x + chunk_size * 0.5, origin_z + chunk_size * 0.5)
	var grass_density: float = float(GRASS_BIOME_DENSITY.get(biome, 0.0))
	var flower_density: float = float(FLOWER_BIOME_DENSITY.get(biome, 0.0))
	var bush_density: float = float(BUSH_BIOME_DENSITY.get(biome, 0.0))
	var q: float = _quality_scale()
	var batches: Array = [
		[_biome_keys_for(_grass_keys, biome), 0 if q <= 0.0 else int(round(float(GRASS_PER_CHUNK) * grass_density * q))],
		[_biome_keys_for(_flower_keys, biome), 0 if q <= 0.0 else int(round(float(FLOWER_PER_CHUNK) * flower_density * q))],
		[_biome_keys_for(_bush_keys, biome), 0 if q <= 0.0 else int(round(float(BUSH_PER_CHUNK) * bush_density * q))],
	]
	var nodes: Array = []
	for batch in batches:
		var keys: Array = batch[0] as Array
		var want: int = int(batch[1])
		var picked: Dictionary = {}
		var placed: int = 0
		var attempts: int = 0
		while want > 0 and placed < want and attempts < want * 4:
			attempts += 1
			var x: float = origin_x + rng.randf_range(0.5, chunk_size - 0.5)
			var z: float = origin_z + rng.randf_range(0.5, chunk_size - 0.5)
			var h: float = Terrain.height_at(x, z)
			if h <= Terrain.SEA_LEVEL or h < MIN_HEIGHT or h > MAX_HEIGHT:
				continue
			if Terrain.river_mask_at(x, z) > 0.1:
				continue
			if Terrain.moisture_at(x, z) < MIN_MOISTURE:
				continue
			var hx: float = Terrain.height_at(x + 2.0, z)
			var hz: float = Terrain.height_at(x, z + 2.0)
			if absf(hx - h) > MAX_SLOPE or absf(hz - h) > MAX_SLOPE:
				continue
			var key: String = _pick_keys(keys, rng)
			if key == "":
				continue
			var yaw: float = rng.randf_range(0.0, TAU)
			var s: float = rng.randf_range(0.7, 1.3)
			var b: Basis = Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s)
			if not picked.has(key):
				picked[key] = []
			(picked[key] as Array).append(Transform3D(b, Vector3(x, h, z)))
			placed += 1
		for key in picked.keys():
			var arr: Array = picked[key] as Array
			if arr.is_empty():
				continue
			var info: Dictionary = _assets[key] as Dictionary
			var mm: MultiMesh = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = info["mesh"] as Mesh
			mm.instance_count = arr.size()
			var box: AABB = AABB()
			var base_xf: Transform3D = info["xform"] as Transform3D
			var mesh_box: AABB = (info["mesh"] as Mesh).get_aabb()
			for i in arr.size():
				var xf_i: Transform3D = (arr[i] as Transform3D) * base_xf
				mm.set_instance_transform(i, xf_i)
				if i == 0:
					box = xf_i * mesh_box
				else:
					box = box.merge(xf_i * mesh_box)
			var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
			mmi.multimesh = mm
			mmi.custom_aabb = box.grow(0.5)
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.name = "Decor_%s_%d_%d" % [String(key), coord.x, coord.y]
			var tint_mat: Material = _tint_for(String(key), biome, info)
			if tint_mat != null:
				mmi.material_override = tint_mat
			add_child(mmi)
			nodes.append(mmi)
	if not nodes.is_empty():
		_chunks[coord] = nodes


func _on_chunk_unloaded(coord: Vector2i) -> void:
	if not _chunks.has(coord):
		return
	var nodes: Array = _chunks[coord] as Array
	_chunks.erase(coord)
	for n in nodes:
		if n != null and is_instance_valid(n):
			(n as Node).queue_free()


func _process(_delta: float) -> void:
	if _terrain != null and not is_instance_valid(_terrain):
		_unbind_terrain()
		_bind_terrain()
	_q_timer += _delta
	if _q_timer >= Q_CHECK_INTERVAL:
		_q_timer -= Q_CHECK_INTERVAL
		_refresh_quality_preset()
	_lod_timer += _delta
	if _lod_timer >= LOD_INTERVAL:
		_lod_timer -= LOD_INTERVAL
		_update_lod()
