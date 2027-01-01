extends Node3D

const VIS_BEGIN: float = 68.0
const VIS_END: float = 180.0
const VIS_BEGIN_MARGIN: float = 6.0
const VIS_END_MARGIN: float = 12.0
const CROWN_SEGMENTS: int = 8
const CROWN_COLOR: Color = Color(0.16, 0.30, 0.14)
const CROWN_COLORS: Dictionary = {
	"pine_": Color(0.16, 0.30, 0.14),
	"birch_": Color(0.30, 0.44, 0.20),
	"normal_": Color(0.27, 0.41, 0.18),
	"maple_": Color(0.33, 0.39, 0.16),
	"palm_": Color(0.42, 0.50, 0.20),
	"dead_": Color(0.34, 0.30, 0.24),
}
const CACHE_LIMIT: int = 256
const DEPLETED_SCALE: float = 0.5

var _chunks: Dictionary = {}
var _crown_mesh: ArrayMesh = null
var _height_cache: Dictionary = {}
var _prefix_cache: Dictionary = {}


func on_chunk_spawned(coord: Vector2i, nodes: Array) -> void:
	on_chunk_despawned(coord)
	var spots: Array = []
	var colors: Array = []
	for raw in nodes:
		if raw == null or not is_instance_valid(raw):
			continue
		var node: Node = raw as Node
		if not (node is Node3D) or not node.is_inside_tree():
			continue
		var key: String = _tree_key(node)
		if key == "":
			continue
		var h: float = _tree_height(key) * _instance_scale(node)
		if h <= 0.0:
			continue
		spots.append([to_local((node as Node3D).global_position), h])
		colors.append(CROWN_COLORS.get(_crown_prefix(key), CROWN_COLOR))
	if spots.is_empty():
		return
	_ensure_crown()
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _crown_mesh
	mm.instance_count = spots.size()
	for i in range(spots.size()):
		var row: Array = spots[i] as Array
		var pos: Vector3 = row[0] as Vector3
		var h: float = float(row[1])
		var b: Basis = Basis.IDENTITY.scaled(Vector3(h * 0.42, h, h * 0.42))
		mm.set_instance_transform(i, Transform3D(b, pos))
		mm.set_instance_color(i, colors[i] as Color)
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = "ForestFar_%d_%d" % [coord.x, coord.y]
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_begin = VIS_BEGIN
	mmi.visibility_range_end = VIS_END
	mmi.visibility_range_begin_margin = VIS_BEGIN_MARGIN
	mmi.visibility_range_end_margin = VIS_END_MARGIN
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	add_child(mmi)
	_chunks[coord] = mmi


func on_chunk_despawned(coord: Vector2i) -> void:
	if not _chunks.has(coord):
		return
	var old: Variant = _chunks[coord]
	_chunks.erase(coord)
	if old != null and is_instance_valid(old):
		var old_node: Node = old as Node
		if old_node.get_parent() != null:
			old_node.get_parent().remove_child(old_node)
		old_node.queue_free()


func _instance_scale(node: Node) -> float:
	var vis: Variant = node.get("visual")
	if vis == null or not (vis is Node3D):
		return 1.0
	var s: float = (vis as Node3D).scale.y
	return 1.0 if s < DEPLETED_SCALE else s


func _crown_prefix(key: String) -> String:
	var head: String = key.get_slice("_", 0) + "_"
	return head if CROWN_COLORS.has(head) else ""


func _tree_height(key: String) -> float:
	if key == "":
		return 0.0
	if _height_cache.has(key):
		return float(_height_cache[key])
	var h: float = 0.0
	var rec: Variant = FloraModels.get_model(key)
	if rec is Dictionary:
		h = float((rec as Dictionary).get("height", 0.0))
	if h > 0.0:
		if _height_cache.size() > CACHE_LIMIT:
			_height_cache.clear()
		_height_cache[key] = h
	return h


func _tree_key(node: Node) -> String:
	var raw_key: Variant = node.get("flora_key")
	if raw_key != null and String(raw_key) != "":
		var rec: Variant = FloraModels.get_model(String(raw_key))
		if rec is Dictionary and String((rec as Dictionary).get("category", "")) == "tree":
			return String(raw_key)
		return ""
	var raw_foliage: Variant = node.get("foliage_key")
	if raw_foliage == null:
		return ""
	var foliage: String = String(raw_foliage)
	if foliage == "":
		return ""
	var seed_value: int = _tree_seed(node)
	if foliage == "needles":
		return _resolve_tree_key("pine_tree_", 5, seed_value)
	var biome: String = ""
	if node is Node3D:
		var gp: Vector3 = (node as Node3D).global_position
		biome = Terrain.biome_at_height(gp.x, gp.z, gp.y)
	if biome == "sand":
		return _resolve_tree_key("palm_tree_", 5, seed_value)
	if biome == "stone" or biome == "snow":
		return _resolve_tree_key("dead_tree_", 10, seed_value)
	if biome == "forest" or biome == "grass":
		var r: int = seed_value % 3
		if r == 0:
			return _resolve_tree_key("birch_tree_", 5, seed_value)
		if r == 1:
			return _resolve_tree_key("normal_tree_", 5, seed_value)
		return _resolve_tree_key("maple_tree_", 5, seed_value)
	return _resolve_tree_key("normal_tree_", 5, seed_value)


func _resolve_tree_key(prefix: String, count: int, seed_value: int) -> String:
	var v: int = 1 + absi(seed_value) % maxi(1, count)
	while v >= 1:
		var key: String = "%s%d" % [prefix, v]
		if FloraModels.has(key):
			return key
		v -= 1
	return _first_key_with_prefix(prefix)


func _first_key_with_prefix(prefix: String) -> String:
	if _prefix_cache.has(prefix):
		return String(_prefix_cache[prefix])
	var found: String = ""
	for raw in FloraModels.keys():
		var key: String = String(raw)
		if key.begins_with(prefix):
			found = key
			break
	if found != "" and FloraModels.has(found):
		if _prefix_cache.size() > CACHE_LIMIT:
			_prefix_cache.clear()
		_prefix_cache[prefix] = found
		return found
	if _prefix_cache.size() > CACHE_LIMIT:
		_prefix_cache.clear()
	_prefix_cache[prefix] = ""
	return ""


func _tree_seed(node: Node) -> int:
	if not (node is Node3D):
		return 0
	var n3: Node3D = node as Node3D
	var s: int = int(absf(n3.position.x) * 13.0 + absf(n3.position.z) * 17.0) + int(absf(n3.rotation.y) * 100.0)
	if s == 0 and node.has_meta("origin_point_id"):
		s = int(node.get_meta("origin_point_id")) * 31 + 7
		if node.has_meta("origin_chunk"):
			var ch: Variant = node.get_meta("origin_chunk")
			if ch is Array and (ch as Array).size() >= 2:
				s += int((ch as Array)[0]) * 131 + int((ch as Array)[1]) * 197
	if s == 0:
		s = hash(String(node.name)) if String(node.name) != "" else 1337
	return absi(s)


func _ensure_crown() -> void:
	if _crown_mesh != null:
		return
	var mat: StandardMaterial3D = SurfaceTextures.make_matte(StandardMaterial3D.new())
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color.WHITE
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color.WHITE)
	var apex: Vector3 = Vector3(0.0, 1.0, 0.0)
	for i in range(CROWN_SEGMENTS):
		var a0: float = TAU * float(i) / float(CROWN_SEGMENTS)
		var a1: float = TAU * float(i + 1) / float(CROWN_SEGMENTS)
		var am: float = (a0 + a1) * 0.5
		var n: Vector3 = Vector3(cos(am), 1.0, sin(am)).normalized()
		var p0: Vector3 = Vector3(cos(a0), 0.0, sin(a0))
		var p1: Vector3 = Vector3(cos(a1), 0.0, sin(a1))
		st.set_normal(n)
		st.add_vertex(p0)
		st.set_normal(n)
		st.add_vertex(apex)
		st.set_normal(n)
		st.add_vertex(p1)
	st.set_material(mat)
	_crown_mesh = st.commit()
