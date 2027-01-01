extends Node3D

const MIN_DEPTH: float = 2.0
const MAX_KELP: int = 14
const MAX_CORAL: int = 16
const MAX_SHELL: int = 14
const FISH_PER_SCHOOL: int = 12
const MAX_SCHOOLS: int = 3
const FILTER_ALPHA: float = 0.38
const UW_DIR: String = "res://assets/models/underwater/"
const UW_KELP_FILES: Array[String] = ["seaweed_1.glb", "seaweed_2.glb", "seagrass_1.glb", "seagrass_2.glb"]
const UW_CORAL_FILES: Array[String] = ["coral_1.glb", "coral_2.glb", "rock_1.glb", "rock_2.glb", "rock_3.glb", "rock_4.glb"]
const UW_SHELL_FILES: Array[String] = ["shell_1.glb", "starfish_1.glb", "urchin_1.glb"]
const UW_FISH_FILES: Array[String] = ["fish_1.glb", "fish_2.glb", "fish_3.glb", "fish_4.glb"]
const UW_HEIGHTS: Dictionary = {"kelp": 2.0, "coral": 0.8, "shell": 0.4, "fish": 0.35}
const GATHER_SCENE: PackedScene = preload("res://modules/resources/gatherable.tscn")
const MAX_GATHER_KELP: int = 2
const MAX_GATHER_SHELL: int = 2
const GATHER_CHANCE: float = 0.025
const UW_GATHER_SHELL_FILES: Array[String] = ["shell_1.glb", "starfish_1.glb"]

var _terrain: Node = null
var _chunks: Dictionary = {}
var _schools: Array[Node3D] = []
var _school_base_y: Array[float] = []
var _filter_rect: ColorRect = null
var _player: Node3D = null
var _submerged: float = 0.0
var _mats: Dictionary = {}
var _seed: int = 0
var _waters: Array[Node] = []
var _depth_calls: Array[Callable] = []
var _bind_timer: float = 0.0
var _depth_timer: float = 0.0
var _valid_timer: float = 0.0
var _water_depth: float = 0.0
var _kelp_mesh_ref: Mesh = null
var _coral_mesh_ref: Mesh = null
var _shell_mesh_ref: Mesh = null
var _fish_mesh: BoxMesh = null
var _model_cache: Dictionary = {}
var _variant_cache: Dictionary = {}

func _enter_tree() -> void:
	_bind_terrain()

func _bind_terrain() -> void:
	if _terrain != null and is_instance_valid(_terrain):
		return
	_terrain = get_tree().get_first_node_in_group("terrain")
	if _terrain == null:
		return
	if not _terrain.is_connected("chunk_loaded", Callable(self, "_on_chunk_loaded")):
		_terrain.connect("chunk_loaded", Callable(self, "_on_chunk_loaded"))
	if not _terrain.is_connected("chunk_unloaded", Callable(self, "_on_chunk_unloaded")):
		_terrain.connect("chunk_unloaded", Callable(self, "_on_chunk_unloaded"))
	_reset_world()

func _reset_world() -> void:
	_seed = Terrain.world_seed
	for coord in _chunks:
		for node in _chunks[coord]:
			if is_instance_valid(node):
				node.queue_free()
	_chunks.clear()
	_variant_cache.clear()
	for school in _schools:
		if is_instance_valid(school):
			school.queue_free()
	_schools.clear()
	_school_base_y.clear()
	if _terrain != null and is_instance_valid(_terrain):
		for coord in _terrain.loaded_coords():
			_on_chunk_loaded(coord)

func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	add_child(layer)
	_filter_rect = ColorRect.new()
	_filter_rect.color = Color(0.05, 0.25, 0.35, 0.0)
	_filter_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_filter_rect)
	_filter_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_filter_rect.visible = false
	if _terrain == null or not is_instance_valid(_terrain):
		_bind_terrain()
	set_process(true)

func _mat(key: String, color: Color, vertex_color: bool = false) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.vertex_color_use_as_albedo = vertex_color
	mat = SurfaceTextures.make_matte(mat)
	_mats[key] = mat
	return mat

func _model_meshes(path: String) -> Array:
	if _model_cache.has(path):
		return _model_cache[path]
	var out: Array = []
	if ResourceLoader.exists(path):
		var packed: PackedScene = load(path) as PackedScene
		if packed != null:
			var inst: Node = packed.instantiate()
			_collect_meshes(inst, Transform3D.IDENTITY, out)
			inst.free()
	_model_cache[path] = out
	return out

func _collect_meshes(node: Node, xf: Transform3D, out: Array) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		var mi: MeshInstance3D = node as MeshInstance3D
		var mesh: Mesh = mi.mesh.duplicate()
		for i in range(mesh.get_surface_count()):
			var m: Material = mi.get_active_material(i)
			if m is StandardMaterial3D:
				mesh.surface_set_material(i, SurfaceTextures.make_matte((m as StandardMaterial3D).duplicate()))
		out.append({"mesh": mesh, "xf": xf * mi.transform})
	for c in node.get_children():
		_collect_meshes(c, xf * ((c as Node3D).transform if c is Node3D else Transform3D.IDENTITY), out)

func _variant(kind: String, rng: RandomNumberGenerator) -> Dictionary:
	var file: String = _pick_file(kind, rng)
	var key: String = kind + "_" + file
	if _variant_cache.has(key):
		return _variant_cache[key]
	var parts: Array = _model_meshes(UW_DIR + file) if file != "" else []
	var built: Dictionary = {}
	if not parts.is_empty():
		var idx: int = 0
		if kind == "coral" and parts.size() > 1:
			idx = absi(hash(file)) % parts.size()
		built = _build_variant(kind, parts[idx])
	if built.is_empty():
		built = _fallback_variant(kind)
	_variant_cache[key] = built
	return built

func _pick_file(kind: String, rng: RandomNumberGenerator) -> String:
	var files: Array = []
	match kind:
		"kelp":
			files = UW_KELP_FILES
		"coral":
			files = UW_CORAL_FILES
		"shell":
			files = UW_SHELL_FILES
		_:
			files = UW_FISH_FILES
	var i: int = rng.randi_range(0, files.size() - 1)
	return str(files[i])

func _gather_variant(type: String, rng: RandomNumberGenerator) -> Dictionary:
	var files: Array = UW_KELP_FILES if type == "seaweed" else UW_GATHER_SHELL_FILES
	var file: String = str(files[rng.randi_range(0, files.size() - 1)])
	var key: String = "gather_" + type + "_" + file
	if _variant_cache.has(key):
		return _variant_cache[key]
	var parts: Array = _model_meshes(UW_DIR + file)
	var built: Dictionary = {}
	if not parts.is_empty():
		built = _build_variant("kelp" if type == "seaweed" else "shell", parts[0])
	if built.is_empty() or bool(built.get("primitive", false)):
		built = {}
	_variant_cache[key] = built
	return built

func _build_variant(kind: String, part: Dictionary) -> Dictionary:
	var mesh: Mesh = part["mesh"]
	var base: Transform3D = part["xf"]
	var box: AABB = base * mesh.get_aabb()
	if box.size.y <= 0.0001:
		return {}
	var k: float = float(UW_HEIGHTS[kind]) / box.size.y
	var scale: Basis = Basis.IDENTITY.scaled(Vector3(k, k, k))
	var anchor: Vector3 = box.get_center() if kind == "fish" else Vector3(box.get_center().x, box.position.y, box.get_center().z)
	var off: Vector3 = -(scale * anchor)
	var xf: Transform3D = Transform3D(scale, off) * base
	return {"mesh": mesh, "xf": xf, "primitive": false, "mat": null}

func _fallback_variant(kind: String) -> Dictionary:
	var mesh: Mesh = null
	var mat: Material = _mat("kelp", Color(0.12, 0.32, 0.16))
	match kind:
		"kelp":
			mesh = _kelp_mesh()
		"coral":
			mesh = _coral_mesh()
			mat = _mat("coral", Color(1.0, 1.0, 1.0), true)
		"shell":
			mesh = _shell_mesh()
			mat = _mat("shell", Color(0.70, 0.68, 0.60))
		_:
			if _fish_mesh == null:
				_fish_mesh = BoxMesh.new()
				_fish_mesh.size = Vector3(0.14, 0.12, 0.42)
			mesh = _fish_mesh
	var box: AABB = mesh.get_aabb()
	var lift: Vector3 = Vector3(0.0, -box.position.y, 0.0)
	return {"mesh": mesh, "xf": Transform3D(Basis.IDENTITY, lift), "primitive": true, "mat": mat}

func _kelp_mesh() -> Mesh:
	if _kelp_mesh_ref != null:
		return _kelp_mesh_ref
	var m := CylinderMesh.new()
	m.top_radius = 0.06
	m.bottom_radius = 0.03
	m.height = 2.4
	m.radial_segments = 5
	m.rings = 1
	_kelp_mesh_ref = m
	return m

func _coral_mesh() -> Mesh:
	if _coral_mesh_ref != null:
		return _coral_mesh_ref
	var m := SphereMesh.new()
	m.radius = 0.32
	m.height = 0.6
	m.radial_segments = 8
	m.rings = 4
	_coral_mesh_ref = m
	return m

func _shell_mesh() -> Mesh:
	if _shell_mesh_ref != null:
		return _shell_mesh_ref
	var m := CylinderMesh.new()
	m.top_radius = 0.18
	m.bottom_radius = 0.24
	m.height = 0.08
	m.radial_segments = 8
	m.rings = 1
	_shell_mesh_ref = m
	return m

func _coral_color(idx: int) -> Color:
	match idx:
		0:
			return Color(0.86, 0.36, 0.42)
		1:
			return Color(0.93, 0.62, 0.28)
		2:
			return Color(0.58, 0.42, 0.82)
		_:
			return Color(0.86, 0.78, 0.52)

func _make_mmi(mesh: Mesh, mat: Material, xforms: Array[Transform3D], colors: Array[Color], aabb: AABB) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not colors.is_empty()
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
		if mm.use_colors:
			mm.set_instance_color(i, colors[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.custom_aabb = aabb
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mmi

func _spawn_pool(kind: String, rng: RandomNumberGenerator, local: Array[Transform3D], colors: Array[Color]) -> MultiMeshInstance3D:
	var v: Dictionary = _variant(kind, rng)
	var vxf: Transform3D = v["xf"]
	var mesh: Mesh = v["mesh"]
	var raw: AABB = mesh.get_aabb()
	var xforms: Array[Transform3D] = []
	var bounds: AABB = AABB()
	var first: bool = true
	for t in local:
		var x: Transform3D = t * vxf
		xforms.append(x)
		var b: AABB = x * raw
		if first:
			bounds = b
			first = false
		else:
			bounds = bounds.merge(b)
	var use_colors: Array[Color] = []
	if bool(v["primitive"]):
		use_colors = colors
	var mmi: MultiMeshInstance3D = _make_mmi(mesh, v["mat"], xforms, use_colors, bounds)
	mmi.name = "UW_" + kind
	mmi.set_meta("uw_kind", kind)
	return mmi

func _on_chunk_loaded(coord: Vector2i) -> void:
	if _chunks.has(coord) or _terrain == null:
		return
	var step: float = float(WorldGenConfig.CHUNK_CELLS) * WorldGenConfig.CELL
	var origin_x: float = float(coord.x) * step
	var origin_z: float = float(coord.y) * step
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([coord.x, coord.y, Terrain.world_seed, 17])
	var rng_g := RandomNumberGenerator.new()
	rng_g.seed = hash([coord.x, coord.y, Terrain.world_seed, 23])
	var kelp: Array[Transform3D] = []
	var coral: Array[Transform3D] = []
	var coral_colors: Array[Color] = []
	var shells: Array[Transform3D] = []
	var best := Vector3.ZERO
	var best_depth: float = 0.0
	var n: int = WorldGenConfig.CHUNK_CELLS
	for i in range(n):
		for j in range(n):
			var x: float = origin_x + (float(i) + 0.5) * WorldGenConfig.CELL
			var z: float = origin_z + (float(j) + 0.5) * WorldGenConfig.CELL
			var h: float = Terrain.height_at(x, z)
			var depth: float = WorldGenConfig.SEA_LEVEL - h
			if depth > best_depth:
				best_depth = depth
				best = Vector3(x, h, z)
			if depth < MIN_DEPTH:
				continue
			var r: float = rng.randf()
			if r < 0.07 and kelp.size() < MAX_KELP:
				var s: float = rng.randf_range(0.8, 1.5)
				kelp.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s, s)), Vector3(x, h, z)))
			elif r < 0.14 and coral.size() < MAX_CORAL:
				var cs: float = rng.randf_range(0.7, 1.6)
				coral.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(cs, cs, cs)), Vector3(x, h, z)))
				coral_colors.append(_coral_color(rng.randi_range(0, 3)))
			elif r < 0.20 and shells.size() < MAX_SHELL:
				var ss: float = rng.randf_range(0.7, 1.4)
				shells.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(ss, ss, ss)), Vector3(x, h, z)))
	var nodes: Array[Node3D] = []
	if not kelp.is_empty():
		nodes.append(_spawn_pool("kelp", rng, kelp, []))
	if not coral.is_empty():
		nodes.append(_spawn_pool("coral", rng, coral, coral_colors))
	if not shells.is_empty():
		nodes.append(_spawn_pool("shell", rng, shells, []))
	for node in nodes:
		node.name = "UW_%s_%d_%d" % [String(node.get_meta("uw_kind")), coord.x, coord.y]
		node.set_meta("uw_chunk", coord)
		add_child(node)
	for gnode in _spawn_gather(coord, rng_g, origin_x, origin_z, n):
		nodes.append(gnode)
	_chunks[coord] = nodes
	if _schools.size() < MAX_SCHOOLS and best_depth >= 3.0:
		_add_school(best + Vector3(0.0, -minf(best_depth * 0.5, 3.0), 0.0), coord)

func _spawn_gather(coord: Vector2i, rng: RandomNumberGenerator, origin_x: float, origin_z: float, n: int) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var count_kelp: int = 0
	var count_shell: int = 0
	var idx: int = 0
	for i in range(n):
		for j in range(n):
			if count_kelp >= MAX_GATHER_KELP and count_shell >= MAX_GATHER_SHELL:
				return out
			var x: float = origin_x + (float(i) + 0.5) * WorldGenConfig.CELL
			var z: float = origin_z + (float(j) + 0.5) * WorldGenConfig.CELL
			var h: float = Terrain.height_at(x, z)
			if WorldGenConfig.SEA_LEVEL - h < MIN_DEPTH:
				continue
			if rng.randf() >= GATHER_CHANCE:
				continue
			var type: String = "seaweed" if rng.randf() < 0.5 else "shell"
			if type == "seaweed" and count_kelp >= MAX_GATHER_KELP:
				type = "shell"
			elif type == "shell" and count_shell >= MAX_GATHER_SHELL:
				type = "seaweed"
			if type == "seaweed" and count_kelp >= MAX_GATHER_KELP:
				continue
			if type == "shell" and count_shell >= MAX_GATHER_SHELL:
				continue
			var v: Dictionary = _gather_variant(type, rng)
			if v.is_empty():
				continue
			var mesh: Mesh = v["mesh"]
			var body: Variant = GATHER_SCENE.instantiate()
			if body == null or not (body is Node3D):
				continue
			var node: Node3D = body as Node3D
			if type == "seaweed":
				node.set("resource_id", &"seaweed")
				node.set("amount", 3)
				count_kelp += 1
			else:
				node.set("resource_id", &"shell")
				node.set("amount", 2)
				count_shell += 1
			node.name = "UW_gather_%s_%d_%d_%d" % [type, coord.x, coord.y, idx]
			idx += 1
			node.set_meta("uw_chunk", coord)
			node.set_meta("origin_chunk", [coord.x, coord.y])
			node.set_meta("uw_kind", type)
			var vis := Node3D.new()
			vis.name = "Visual"
			var mi := MeshInstance3D.new()
			mi.mesh = mesh
			mi.material_override = v["mat"]
			mi.transform = v["xf"]
			vis.add_child(mi)
			node.add_child(vis)
			node.set("visual", vis)
			node.rotation.y = rng.randf() * TAU
			node.position = Vector3(x, h, z)
			add_child(node)
			out.append(node)
	return out

func _on_chunk_unloaded(coord: Vector2i) -> void:
	if not _chunks.has(coord):
		return
	for node in _chunks[coord]:
		if is_instance_valid(node):
			node.queue_free()
	_chunks.erase(coord)

func _add_school(center: Vector3, coord: Vector2i) -> void:
	var school := Node3D.new()
	school.name = "FishSchool"
	school.position = center
	school.set_meta("base_y", center.y)
	if _fish_mesh == null:
		_fish_mesh = BoxMesh.new()
		_fish_mesh.size = Vector3(0.14, 0.12, 0.42)
	var fish_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	fish_rng.seed = hash([int(center.x), int(center.z), 31])
	var pool_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	pool_rng.seed = hash([int(center.x), int(center.z), 31])
	var xforms: Array[Transform3D] = []
	for i in range(FISH_PER_SCHOOL):
		var off: Vector3 = Vector3(fish_rng.randf_range(-2.2, 2.2), fish_rng.randf_range(-0.5, 0.5), fish_rng.randf_range(-2.2, 2.2))
		xforms.append(Transform3D(Basis(Vector3.UP, fish_rng.randf_range(0.0, TAU)), off))
	var fish_mmi: MultiMeshInstance3D = _spawn_pool("fish", pool_rng, xforms, [])
	fish_mmi.set_meta("uw_chunk", coord)
	school.add_child(fish_mmi)
	add_child(school)
	_schools.append(school)
	_school_base_y.append(center.y)

func _bind_waters() -> void:
	for node in get_tree().get_nodes_in_group("water"):
		if node != null and is_instance_valid(node) and node.has_method("depth_at"):
			_waters.append(node)
			_depth_calls.append(Callable(node, "depth_at"))

func _process(delta: float) -> void:
	if _terrain != null and not is_instance_valid(_terrain):
		_terrain = null
		_bind_terrain()
	if _terrain != null and Terrain.world_seed != _seed:
		_reset_world()
	var t: float = float(Time.get_ticks_msec()) * 0.001
	for i in range(_schools.size()):
		var s: Node3D = _schools[i]
		if not is_instance_valid(s):
			continue
		s.rotate_y(delta * 0.35)
		var base_y: float = _school_base_y[i] if i < _school_base_y.size() else s.position.y
		s.position.y = base_y + sin(t * 0.8 + float(i)) * 0.35
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	_bind_timer -= delta
	if _waters.is_empty():
		if _bind_timer <= 0.0:
			_bind_timer = 1.0
			_bind_waters()
	else:
		_valid_timer -= delta
		if _valid_timer <= 0.0:
			_valid_timer = 1.0
			for i in range(_waters.size() - 1, -1, -1):
				var n: Node = _waters[i]
				if n == null or not is_instance_valid(n):
					_waters.remove_at(i)
					if i < _depth_calls.size():
						_depth_calls.remove_at(i)
	_depth_timer -= delta
	if _depth_timer <= 0.0:
		_depth_timer = 0.2
		var depth: float = 0.0
		if _player != null and is_instance_valid(_player):
			var ppos: Vector3 = _player.global_position
			for i in range(_waters.size()):
				var node: Node = _waters[i]
				if node == null or not is_instance_valid(node):
					continue
				if i >= _depth_calls.size():
					continue
				if not _depth_calls[i].is_valid():
					continue
				depth = maxf(depth, float(_depth_calls[i].call(ppos)))
		_water_depth = depth
	var target: float = clampf(_water_depth / 5.0, 0.0, 1.0)
	_submerged = move_toward(_submerged, target, delta * 1.6)
	if _filter_rect == null:
		return
	if _submerged <= 0.01:
		if _filter_rect.visible:
			_filter_rect.visible = false
		return
	_filter_rect.visible = true
	_filter_rect.color = Color(0.05, 0.25, 0.35, _submerged * FILTER_ALPHA)
