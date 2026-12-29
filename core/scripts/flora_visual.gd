extends RefCounted

static var _scene_cache: Dictionary = {}
static var _geometry_cache: Dictionary = {}

const FloraSway := preload("res://core/scripts/flora_sway.gd")

static func add(root: Node3D, file_path: String, node_name: String, height: float, rot_y: float, sway: float = 0.0) -> Node3D:
	if root == null or file_path == "" or node_name == "" or height <= 0.0:
		return null
	var geo: Dictionary = _geometry(file_path, node_name)
	if geo.is_empty():
		return null
	var box: AABB = geo["aabb"]
	if box.size.y <= 0.0001:
		return null
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = geo["mesh"]
	mi.transform = geo["xform"]
	_apply_materials(mi, geo["materials"])
	var model: Node3D = Node3D.new()
	model.name = "Model"
	model.add_child(mi)
	var k: float = height / box.size.y
	var center: Vector3 = box.position + box.size * 0.5
	var r: Basis = Basis(Vector3.UP, deg_to_rad(rot_y))
	model.scale = Vector3.ONE * k
	model.rotation_degrees = Vector3(0.0, rot_y, 0.0)
	model.position = r * Vector3(-center.x, 0.0, -center.z) * k + Vector3(0.0, -box.position.y * k, 0.0)
	if sway > 0.0:
		model.set_script(FloraSway)
		model.set("amplitude", sway)
	root.add_child(model)
	return model


static func mesh_for(file_path: String, node_name: String, height: float) -> Dictionary:
	if file_path == "" or node_name == "" or height <= 0.0:
		return {}
	var geo: Dictionary = _geometry(file_path, node_name)
	if geo.is_empty():
		return {}
	var box: AABB = geo["aabb"]
	if box.size.y <= 0.0001:
		return {}
	var k: float = height / box.size.y
	var center: Vector3 = box.position + box.size * 0.5
	var offset: Vector3 = Vector3(-center.x * k, -box.position.y * k, -center.z * k)
	var xf: Transform3D = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * k), offset) * (geo["xform"] as Transform3D)
	return {"mesh": geo["mesh"], "xform": xf, "materials": geo["materials"]}


static func _geometry(file_path: String, node_name: String) -> Dictionary:
	var key: String = file_path + "|" + node_name
	if _geometry_cache.has(key):
		return _geometry_cache[key]
	var path: String = file_path if file_path.begins_with("res://") else "res://" + file_path
	if not ResourceLoader.exists(path):
		return {}
	var packed: PackedScene = null
	if _scene_cache.has(path):
		packed = _scene_cache[path]
	else:
		packed = load(path) as PackedScene
		if packed != null:
			_scene_cache[path] = packed
	if packed == null:
		return {}
	var inst: Node3D = packed.instantiate() as Node3D
	if inst == null:
		return {}
	var src: MeshInstance3D = _find_mesh(inst, node_name)
	if src == null or src.mesh == null:
		inst.free()
		return {}
	var xform: Transform3D = _rel_xform(src, inst)
	var mesh: Mesh = src.mesh
	var materials: Array = _build_materials(mesh)
	inst.free()
	var holder: MeshInstance3D = MeshInstance3D.new()
	holder.mesh = mesh
	holder.transform = xform
	var box: AABB = _exact_box(holder, xform)
	holder.free()
	if box.size.y <= 0.0001:
		return {}
	var geo: Dictionary = {"mesh": mesh, "xform": xform, "aabb": box, "materials": materials}
	_geometry_cache[key] = geo
	return geo


static func _exact_box(mi: MeshInstance3D, xf: Transform3D) -> AABB:
	var out: AABB = AABB()
	var first: bool = true
	var mesh: Mesh = mi.mesh
	if mesh is ArrayMesh:
		var am: ArrayMesh = mesh as ArrayMesh
		for i in range(am.get_surface_count()):
			var arr: Array = am.surface_get_arrays(i)
			if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
				continue
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for v in verts:
				var p: Vector3 = xf * v
				if first:
					out = AABB(p, Vector3.ZERO)
					first = false
				else:
					out = out.expand(p)
	if first:
		out = xf * mi.get_aabb()
	return out


static func _find_mesh(node: Node, target: String) -> MeshInstance3D:
	if node is MeshInstance3D and String(node.name) == target:
		return node as MeshInstance3D
	for child in node.get_children():
		var found: MeshInstance3D = _find_mesh(child, target)
		if found != null:
			return found
	return null


static func _rel_xform(node: Node3D, root: Node3D) -> Transform3D:
	var xf: Transform3D = Transform3D.IDENTITY
	var cur: Node = node
	while cur != null:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		if cur == root:
			break
		cur = cur.get_parent()
	return xf


static func _apply_materials(mi: MeshInstance3D, materials: Array) -> void:
	if mi == null:
		return
	for i in range(materials.size()):
		var mat: Material = materials[i]
		if mat != null:
			mi.set_surface_override_material(i, mat)


static func _build_materials(mesh: Mesh) -> Array:
	var out: Array = []
	if mesh == null:
		return out
	for i in range(mesh.get_surface_count()):
		var src: StandardMaterial3D = mesh.surface_get_material(i) as StandardMaterial3D
		var mat: StandardMaterial3D = src.duplicate() as StandardMaterial3D if src != null else StandardMaterial3D.new()
		SurfaceTextures.make_matte(mat)
		if src != null and src.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			mat.alpha_scissor_threshold = 0.45
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			mat.vertex_color_use_as_albedo = src.vertex_color_use_as_albedo
		out.append(mat)
	return out
