class_name ItemVisual
extends RefCounted

const MODEL_DIR: String = "res://assets/models/fish/"
const ITEM_MODELS: Dictionary = {
	"fish_perch": {"file": "RedSnapper.fbx", "length": 0.35, "rot": Vector3.ZERO},
	"fish_carp": {"file": "Koi.fbx", "length": 0.45, "rot": Vector3.ZERO},
	"fish_pike": {"file": "Swordfish.fbx", "length": 0.6, "rot": Vector3.ZERO},
	"fish_catfish": {"file": "ArmoredCatfish.fbx", "length": 0.5, "rot": Vector3.ZERO},
	"fish_anglerfish": {"file": "Anglerfish.fbx", "length": 0.4, "rot": Vector3.ZERO},
	"fish_tuna": {"file": "Tuna.fbx", "length": 0.7, "rot": Vector3.ZERO},
}


static func build(item_id: StringName, parent: Node3D, scale_factor: float = 1.0) -> Node3D:
	if parent == null:
		return null
	var spec: Dictionary = ITEM_MODELS.get(String(item_id), {})
	if spec.is_empty():
		return null
	var path: String = MODEL_DIR + String(spec.get("file", ""))
	if not ResourceLoader.exists(path):
		return null
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return null
	var inst: Node3D = packed.instantiate() as Node3D
	if inst == null:
		return null
	inst.rotation_degrees = spec.get("rot", Vector3.ZERO) as Vector3
	var box: AABB = _model_aabb(inst)
	var longest: float = maxf(box.size.x, maxf(box.size.y, box.size.z))
	if longest <= 0.0001:
		inst.free()
		return null
	var target: float = float(spec.get("length", 0.4))
	var k: float = target / longest
	inst.scale = Vector3.ONE * k
	inst.position = Vector3(-(box.position.x + box.size.x * 0.5) * k, -box.position.y * k, -(box.position.z + box.size.z * 0.5) * k)
	inst.name = "ItemModel"
	for n in _mesh_instances(inst):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mi.material_override is StandardMaterial3D:
			var ov: StandardMaterial3D = (mi.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
			SurfaceTextures.make_matte(ov)
			mi.material_override = ov
		for i in mi.mesh.get_surface_count():
			var mat: Material = mi.mesh.surface_get_material(i)
			if mat is StandardMaterial3D:
				var dup: StandardMaterial3D = (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				SurfaceTextures.make_matte(dup)
				mi.set_surface_override_material(i, dup)
	var root: Node3D = Node3D.new()
	root.name = "Item_%s" % String(item_id)
	root.add_child(inst)
	if not is_equal_approx(scale_factor, 1.0):
		root.scale = Vector3.ONE * scale_factor
	parent.add_child(root)
	return root


static func _mesh_instances(inst: Node3D) -> Array:
	var list: Array = []
	if inst is MeshInstance3D:
		list.append(inst)
	for n in inst.find_children("*", "MeshInstance3D", true, false):
		list.append(n)
	return list


static func _model_aabb(inst: Node3D) -> AABB:
	var first: bool = true
	var box: AABB = AABB()
	for n in _mesh_instances(inst):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var xf: Transform3D = inst.transform * _rel(mi, inst)
		var empty: bool = true
		for s in mi.mesh.get_surface_count():
			var arr: Array = mi.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for i in verts.size():
				var v: Vector3 = xf * verts[i]
				if first:
					box = AABB(v, Vector3.ZERO)
					first = false
				else:
					box = box.expand(v)
				empty = false
		if empty:
			var ab: AABB = xf * mi.get_aabb()
			if first:
				box = ab
				first = false
			else:
				box = box.merge(ab)
	return box


static func _rel(node: Node, root: Node) -> Transform3D:
	var t: Transform3D = Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != root:
		if cur is Node3D:
			t = (cur as Node3D).transform * t
		cur = cur.get_parent()
	return t
