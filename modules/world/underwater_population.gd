extends Node3D

const MIN_DEPTH: float = 2.0
const MAX_KELP: int = 14
const MAX_CORAL: int = 16
const MAX_SHELL: int = 14
const FISH_PER_SCHOOL: int = 12
const MAX_SCHOOLS: int = 3
const FILTER_ALPHA: float = 0.38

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
var _kelp_mesh_ref: Mesh = null
var _coral_mesh_ref: Mesh = null
var _shell_mesh_ref: Mesh = null
var _fish_mesh: BoxMesh = null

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

func _make_mmi(mesh: Mesh, mat: Material, xforms: Array[Transform3D], colors: Array[Color]) -> MultiMeshInstance3D:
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
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mmi

func _on_chunk_loaded(coord: Vector2i) -> void:
	if _chunks.has(coord) or _terrain == null:
		return
	var step: float = float(WorldGenConfig.CHUNK_CELLS) * WorldGenConfig.CELL
	var origin_x: float = float(coord.x) * step
	var origin_z: float = float(coord.y) * step
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([coord.x, coord.y, Terrain.world_seed, 17])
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
				kelp.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s, s)), Vector3(x, h + 1.2 * s, z)))
			elif r < 0.14 and coral.size() < MAX_CORAL:
				var cs: float = rng.randf_range(0.7, 1.6)
				coral.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(cs, cs, cs)), Vector3(x, h + 0.3 * cs, z)))
				coral_colors.append(_coral_color(rng.randi_range(0, 3)))
			elif r < 0.20 and shells.size() < MAX_SHELL:
				var ss: float = rng.randf_range(0.7, 1.4)
				shells.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(ss, 0.6 * ss, ss)), Vector3(x, h + 0.05, z)))
	var nodes: Array[Node3D] = []
	if not kelp.is_empty():
		nodes.append(_make_mmi(_kelp_mesh(), _mat("kelp", Color(0.12, 0.32, 0.16)), kelp, []))
	if not coral.is_empty():
		nodes.append(_make_mmi(_coral_mesh(), _mat("coral", Color(1.0, 1.0, 1.0), true), coral, coral_colors))
	if not shells.is_empty():
		nodes.append(_make_mmi(_shell_mesh(), _mat("shell", Color(0.70, 0.68, 0.60)), shells, []))
	for node in nodes:
		node.set_meta("uw_chunk", coord)
		add_child(node)
	_chunks[coord] = nodes
	if _schools.size() < MAX_SCHOOLS and best_depth >= 3.0:
		_add_school(best + Vector3(0.0, -minf(best_depth * 0.5, 3.0), 0.0))

func _on_chunk_unloaded(coord: Vector2i) -> void:
	if not _chunks.has(coord):
		return
	for node in _chunks[coord]:
		if is_instance_valid(node):
			node.queue_free()
	_chunks.erase(coord)

func _add_school(center: Vector3) -> void:
	var school := Node3D.new()
	school.name = "FishSchool"
	school.position = center
	school.set_meta("base_y", center.y)
	if _fish_mesh == null:
		_fish_mesh = BoxMesh.new()
		_fish_mesh.size = Vector3(0.14, 0.12, 0.42)
	var mesh: BoxMesh = _fish_mesh
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([int(center.x), int(center.z), 31])
	var xforms: Array[Transform3D] = []
	for i in range(FISH_PER_SCHOOL):
		var off := Vector3(rng.randf_range(-2.2, 2.2), rng.randf_range(-0.5, 0.5), rng.randf_range(-2.2, 2.2))
		xforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)), off))
	school.add_child(_make_mmi(mesh, _mat("fish", Color(0.62, 0.70, 0.76)), xforms, []))
	add_child(school)
	_schools.append(school)
	_school_base_y.append(center.y)

func _bind_waters() -> void:
	for node in get_tree().get_nodes_in_group("water"):
		if node != null and is_instance_valid(node) and node.has_method("depth_at"):
			_waters.append(node)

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
	if _waters.is_empty():
		_bind_waters()
	var target: float = 0.0
	if _player != null:
		var depth: float = 0.0
		for i in range(_waters.size() - 1, -1, -1):
			var node: Node = _waters[i]
			if node == null or not is_instance_valid(node):
				_waters.remove_at(i)
				continue
			depth = maxf(depth, float(node.call("depth_at", _player.global_position)))
		target = clampf(depth / 5.0, 0.0, 1.0)
	_submerged = move_toward(_submerged, target, delta * 1.6)
	if _filter_rect == null:
		return
	if _submerged <= 0.01:
		if _filter_rect.visible:
			_filter_rect.visible = false
		return
	_filter_rect.visible = true
	_filter_rect.color = Color(0.05, 0.25, 0.35, _submerged * FILTER_ALPHA)
