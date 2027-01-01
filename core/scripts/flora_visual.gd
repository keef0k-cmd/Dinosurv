extends RefCounted

static var _scene_cache: Dictionary = {}
static var _geometry_cache: Dictionary = {}
static var _wind_cache: Dictionary = {}

const FloraSway := preload("res://core/scripts/flora_sway.gd")
const FloraWind := preload("res://core/shaders/flora_wind.gdshader")

static func add(root: Node3D, file_path: String, node_name: String, height: float, rot_y: float, sway: float = 0.0, wind: bool = false, card: bool = false) -> Node3D:
	return add_tinted(root, file_path, node_name, height, rot_y, sway, Color(-1.0, -1.0, -1.0, 0.0), wind, card)


static func add_tinted(root: Node3D, file_path: String, node_name: String, height: float, rot_y: float, sway: float, tint: Color, wind: bool = false, card: bool = false) -> Node3D:
	if root == null or file_path == "" or node_name == "" or height <= 0.0:
		return null
	var geo: Dictionary = _geometry_tinted(file_path, node_name, tint, card)
	if geo.is_empty():
		return null
	var box: AABB = geo["aabb"]
	if box.size.y <= 0.0001:
		return null
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = geo["mesh"]
	mi.transform = geo["xform"]
	if card:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if wind:
		_apply_materials(mi, _wind_materials(file_path + "|" + node_name + "|" + tint.to_html(true) + "|" + ("1" if card else "0"), geo, card))
	else:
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
	if sway > 0.0 and not wind:
		model.set_script(FloraSway)
		model.set("amplitude", sway)
	root.add_child(model)
	return model


static func _wind_materials(key: String, geo: Dictionary, card: bool = false) -> Array:
	if _wind_cache.has(key):
		return _wind_cache[key] as Array
	var out: Array = []
	var xform: Transform3D = geo["xform"]
	var box: AABB = geo["aabb"]
	var mats: Array = geo["materials"]
	for m in mats:
		var src: StandardMaterial3D = m as StandardMaterial3D
		if src == null or src.albedo_texture == null:
			out.append(m)
			continue
		var sm: ShaderMaterial = ShaderMaterial.new()
		sm.shader = FloraWind
		sm.set_shader_parameter("albedo_tex", src.albedo_texture)
		sm.set_shader_parameter("albedo_col", src.albedo_color)
		var cut: bool = src.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or card
		sm.set_shader_parameter("alpha_scissor", 0.45 if cut else 0.0)
		sm.set_shader_parameter("use_vcolor", 1.0 if (src.vertex_color_use_as_albedo or card) else 0.0)
		sm.set_shader_parameter("amp", 0.015)
		sm.set_shader_parameter("freq", 1.1)
		sm.set_shader_parameter("height", box.size.y)
		sm.set_shader_parameter("weight_start", 0.2)
		sm.set_shader_parameter("y_base", box.position.y)
		sm.set_shader_parameter("mesh_to_model", Projection(xform))
		sm.set_shader_parameter("model_to_mesh", Projection(xform.affine_inverse()))
		out.append(sm)
	_wind_cache[key] = out
	return out


static func mesh_for(file_path: String, node_name: String, height: float, card: bool = false) -> Dictionary:
	if file_path == "" or node_name == "" or height <= 0.0:
		return {}
	var geo: Dictionary = _geometry(file_path, node_name, card)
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


static func mesh_for_wind(file_path: String, node_name: String, height: float, card: bool = false) -> Dictionary:
	if file_path == "" or node_name == "" or height <= 0.0:
		return {}
	var geo: Dictionary = _geometry(file_path, node_name, card)
	if geo.is_empty():
		return {}
	var box: AABB = geo["aabb"]
	if box.size.y <= 0.0001:
		return {}
	var k: float = height / box.size.y
	var center: Vector3 = box.position + box.size * 0.5
	var offset: Vector3 = Vector3(-center.x * k, -box.position.y * k, -center.z * k)
	var xf: Transform3D = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * k), offset) * (geo["xform"] as Transform3D)
	var wkey: String = file_path + "|" + node_name + "|" + Color(-1.0, -1.0, -1.0, 0.0).to_html(true) + "|" + ("1" if card else "0")
	return {"mesh": geo["mesh"], "xform": xf, "materials": _wind_materials(wkey, geo, card)}


static func _geometry(file_path: String, node_name: String, card: bool = false) -> Dictionary:
	return _geometry_tinted(file_path, node_name, Color(-1.0, -1.0, -1.0, 0.0), card)


## geo для модели с цветом травы (tint) вместо текстуры: кэш ключуется цветом.
static func mesh_for_tinted(file_path: String, node_name: String, height: float, tint: Color, card: bool = false) -> Dictionary:
	var geo: Dictionary = _geometry_tinted(file_path, node_name, tint, card)
	if geo.is_empty():
		return {}
	var box: AABB = geo["aabb"]
	if box.size.y <= 0.0001:
		return {}
	var k: float = height / box.size.y
	var offset: Vector3 = Vector3(-(box.position.x + box.size.x * 0.5) * k, -box.position.y * k, -(box.position.z + box.size.z * 0.5) * k)
	var xf: Transform3D = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * k), offset) * (geo["xform"] as Transform3D)
	return {"mesh": geo["mesh"], "xform": xf, "materials": geo["materials"]}


static func _geometry_tinted(file_path: String, node_name: String, tint: Color, card: bool = false) -> Dictionary:
	var key: String = file_path + "|" + node_name + "|" + tint.to_html(true) + "|" + ("1" if card else "0")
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
	var card_tex: Texture2D = _card_texture(path, node_name) if card else null
	var materials: Array = _build_materials(mesh, tint, card, card_tex)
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


static func _card_texture(path: String, node_name: String = "") -> Texture2D:
	var dir: String = path.get_base_dir()
	var names: Array = ["grass_0.png", "flowers_0.png", "flowers_1.png"]
	if node_name.contains("_2"):
		names = ["grass_0.png", "flowers_1.png", "flowers_0.png"]
	var folder: String = dir.get_file()
	names.append(folder + "_0.png")
	names.append(folder + "_1.png")
	for n in names:
		var p: String = dir + "/" + n
		if ResourceLoader.exists(p):
			var res: Resource = load(p)
			if res is Texture2D:
				return res as Texture2D
	return null


static func _build_materials(mesh: Mesh, tint: Color = Color(-1.0, -1.0, -1.0, 0.0), card: bool = false, card_tex: Texture2D = null) -> Array:
	var out: Array = []
	if mesh == null:
		return out
	for i in range(mesh.get_surface_count()):
		var src: StandardMaterial3D = mesh.surface_get_material(i) as StandardMaterial3D
		var mat: StandardMaterial3D = src.duplicate() as StandardMaterial3D if src != null else StandardMaterial3D.new()
		SurfaceTextures.make_matte(mat)
		var has_tex: bool = (src != null and src.albedo_texture != null) or mat.albedo_texture != null
		if tint.a > 0.0 and not has_tex:
			mat.albedo_color = tint
		if src != null and src.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			mat.alpha_scissor_threshold = 0.45
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			mat.vertex_color_use_as_albedo = src.vertex_color_use_as_albedo
		if card:
			if mat.albedo_texture == null and card_tex != null:
				mat.albedo_texture = card_tex
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			mat.alpha_scissor_threshold = 0.45
			mat.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
			mat.alpha_antialiasing_edge = 0.45
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			mat.vertex_color_use_as_albedo = true
		out.append(mat)
	return out
