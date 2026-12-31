class_name BeastVisual
extends RefCounted
## Фигурка зверя: low-poly модель .glb из assets/models/animals по виду (species),
## масштаб и посадка на землю — по AABB; если файла нет — примитив из боксов.

const MODEL_DIR: String = "res://assets/models/animals/"
const DINO_MODEL_DIR: String = "res://assets/models/dinosaurs/"
const DINO_MODELS: Array = [
	"triceratops", "stegosaurus", "brachiosaurus", "parasaurolophus",
	"raptor", "tyrannosaurus", "compsognathus", "pteranodon",
]
const MODEL_FILES: Dictionary = {
	"deer": "deer.glb",
	"boar": "boar.glb",
	"boar_angry": "boar.glb",
	"mammoth": "mammoth.glb",
	"wolf": "wolf.glb",
	"fox": "fox.glb",
	"goose": "goose.glb",
	"rabbit": "rabbit.glb",
	"bear": "bear.glb",
	"cave_bear": "bear.glb",
	"triceratops": "triceratops.fbx",
	"stegosaurus": "stegosaurus.fbx",
	"brachiosaurus": "apatosaurus.fbx",
	"parasaurolophus": "parasaurolophus.fbx",
	"raptor": "raptor.fbx",
	"tyrannosaurus": "tyrannosaurus.fbx",
	"compsognathus": "raptor.fbx",
}
const MODEL_HEIGHTS: Dictionary = {
	"deer": 1.6,
	"boar": 0.9,
	"boar_angry": 0.9,
	"mammoth": 2.2,
	"wolf": 1.2,
	"fox": 0.7,
	"goose": 0.6,
	"rabbit": 0.45,
	"bear": 1.2,
	"cave_bear": 1.4,
	"triceratops": 3.2,
	"stegosaurus": 3.8,
	"brachiosaurus": 4.2,
	"parasaurolophus": 2.1,
	"raptor": 1.4,
	"tyrannosaurus": 4.9,
	"compsognathus": 0.32,
	"pteranodon": 0.84,
}
const MODEL_ROT_Y: Dictionary = {"mammoth": -90.0}
const MODEL_TINTS: Dictionary = {"boar_angry": Color(0.9, 0.55, 0.45), "cave_bear": Color(0.55, 0.5, 0.48)}
const MODEL_ANIM: Dictionary = {
	"rabbit": {"Idle": "Basic", "Walk": "Jump", "Gallop": "Run"},
	"triceratops": {"Idle": "Triceratops_Idle", "Walk": "Triceratops_Walk", "Gallop": "Triceratops_Run", "Attack": "Triceratops_Attack"},
	"stegosaurus": {"Idle": "Stegosaurus_Idle", "Walk": "Stegosaurus_Walk", "Gallop": "Stegosaurus_Run", "Attack": "Stegosaurus_Attack"},
	"parasaurolophus": {"Idle": "Parasaurolophus_Idle", "Walk": "Parasaurolophus_Walk", "Gallop": "Parasaurolophus_Run", "Attack": "Parasaurolophus_Attack"},
	"raptor": {"Idle": "Velociraptor_Idle", "Walk": "Velociraptor_Walk", "Gallop": "Velociraptor_Run", "Attack": "Velociraptor_Attack"},
	"tyrannosaurus": {"Idle": "TRex_Idle", "Walk": "TRex_Walk", "Gallop": "TRex_Run", "Attack": "TRex_Attack"},
	"brachiosaurus": {"Idle": "Apatosaurus_Idle", "Walk": "Apatosaurus_Walk", "Gallop": "Apatosaurus_Run", "Attack": "Apatosaurus_Attack"},
	"compsognathus": {"Idle": "Velociraptor_Idle", "Walk": "Velociraptor_Walk", "Gallop": "Velociraptor_Run", "Attack": "Velociraptor_Attack"},
}

static func build(
	parent: Node3D,
	body_color: Color,
	species: String = "",
	length: float = 0.9,
	height: float = 0.5,
	width: float = 0.45,
	horn_color: Color = Color("#D9CDB8")
) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Model"
	parent.add_child(root)

	if _add_model(root, species, height, body_color):
		return root

	var body_mat: StandardMaterial3D = _mat(body_color)
	var dark_mat: StandardMaterial3D = _mat(body_color.darkened(0.25))
	var horn_mat: StandardMaterial3D = _mat(horn_color)

	# Туловище.
	var body_h: float = height * 0.62
	var body_y: float = height * 0.62
	_add_box(root, Vector3(width, body_h, length), Vector3(0.0, body_y, 0.0), body_mat)

	# Голова спереди (+Z) и морда.
	var head_y: float = body_y + body_h * 0.30
	_add_box(root, Vector3(width * 0.62, body_h * 0.62, length * 0.30),
		Vector3(0.0, head_y, length * 0.52), body_mat)
	_add_box(root, Vector3(width * 0.34, body_h * 0.28, length * 0.16),
		Vector3(0.0, head_y - body_h * 0.10, length * 0.70), dark_mat)

	# Уши или рога — зависит от размера.
	if height > 1.0:
		_add_box(root, Vector3(width * 0.16, length * 0.16, width * 0.16),
			Vector3(-width * 0.42, head_y + body_h * 0.42, length * 0.44), horn_mat)
		_add_box(root, Vector3(width * 0.16, length * 0.16, width * 0.16),
			Vector3(width * 0.42, head_y + body_h * 0.42, length * 0.44), horn_mat)
	else:
		_add_box(root, Vector3(width * 0.12, height * 0.22, width * 0.10),
			Vector3(-width * 0.26, head_y + body_h * 0.34, length * 0.48), dark_mat)
		_add_box(root, Vector3(width * 0.12, height * 0.22, width * 0.10),
			Vector3(width * 0.26, head_y + body_h * 0.34, length * 0.48), dark_mat)

	# Ноги.
	var leg_h: float = height * 0.62
	var leg_size: Vector3 = Vector3(width * 0.22, leg_h, width * 0.22)
	var lx: float = width * 0.36
	var lz: float = length * 0.34
	for x in [-lx, lx]:
		for z in [-lz, lz]:
			_add_box(root, leg_size, Vector3(x, leg_h * 0.5, z), dark_mat)

	# Хвост.
	_add_box(root, Vector3(width * 0.14, width * 0.14, length * 0.28),
		Vector3(0.0, body_y + body_h * 0.20, -length * 0.60), dark_mat)

	return root


static func model_height(species: String) -> float:
	return float(MODEL_HEIGHTS.get(species, 0.0))


static func _add_model(root: Node3D, species: String, height: float, body_color: Color) -> bool:
	var file: String = String(MODEL_FILES.get(species, ""))
	if file == "":
		return false
	var path: String = (DINO_MODEL_DIR if species in DINO_MODELS else MODEL_DIR) + file
	if not ResourceLoader.exists(path):
		return false
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return false
	var inst: Node3D = packed.instantiate() as Node3D
	if inst == null:
		return false
	inst.rotation_degrees = Vector3(0.0, float(MODEL_ROT_Y.get(species, 0.0)), 0.0)
	var hide_plane: bool = species == "rabbit"
	for n in _mesh_instances(inst):
		if n is MeshInstance3D and (String((n as MeshInstance3D).name) == "Carrot" or (hide_plane and String((n as MeshInstance3D).name) == "Plane")):
			(n as MeshInstance3D).visible = false
	var is_dino: bool = species in DINO_MODELS
	var box: AABB = _skinned_aabb(inst) if is_dino else _aabb_of(inst)
	if box.size.y <= 0.0001:
		inst.free()
		return false
	var target: float = float(MODEL_HEIGHTS.get(species, 0.0))
	if target <= 0.0 and not is_dino:
		target = height * 2.0
	var k: float = target / box.size.y if target > 0.0 else 1.0
	var tint: Color = MODEL_TINTS.get(species, Color.WHITE)
	var dino_tint: Color = body_color.lightened(0.18)
	inst.scale = Vector3.ONE * k
	inst.position = Vector3(-(box.position.x + box.size.x * 0.5) * k, -box.position.y * k, -(box.position.z + box.size.z * 0.5) * k)
	inst.name = "Animal"
	for n in _mesh_instances(inst):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.visible:
			continue
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mi.material_override is StandardMaterial3D:
			var ov: StandardMaterial3D = (mi.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
			SurfaceTextures.make_matte(ov)
			if ov.albedo_texture == null and not is_dino:
				ov.albedo_color = ov.albedo_color * body_color * tint
			if is_dino:
				ov.vertex_color_use_as_albedo = false
				SurfaceTextures.apply_to_material(ov, "hide", 1.5, 1.5, 0.7, dino_tint)
			mi.material_override = ov
		for i in mi.mesh.get_surface_count():
			var mat: Material = mi.mesh.surface_get_material(i)
			if mat is StandardMaterial3D:
				var src: StandardMaterial3D = mat as StandardMaterial3D
				var st: StandardMaterial3D = _copy_matte(src) if is_dino else src.duplicate() as StandardMaterial3D
				SurfaceTextures.make_matte(st)
				if st.albedo_texture == null and not is_dino:
					st.albedo_color = st.albedo_color * body_color * tint
				if is_dino:
					SurfaceTextures.apply_to_material(st, "hide", 1.5, 1.5, 0.7, dino_tint)
				mi.set_surface_override_material(i, st)
	root.add_child(inst)
	var ap: AnimationPlayer = find_anim(inst)
	if ap != null:
		root.set_meta("anim", ap)
	else:
		_split_legs(root, inst)
	root.set_meta("has_skeleton", inst.find_children("*", "Skeleton3D", true, false).size() > 0)
	var amap: Dictionary = MODEL_ANIM.get(species, {})
	if not amap.is_empty():
		root.set_meta("anim_map", amap)
	return true


static func _copy_matte(src: StandardMaterial3D) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = src.albedo_color
	m.albedo_texture = src.albedo_texture
	m.vertex_color_use_as_albedo = false
	m.cull_mode = src.cull_mode
	m.shading_mode = src.shading_mode
	m.metallic = src.metallic
	m.roughness = src.roughness
	return SurfaceTextures.make_matte(m)


static func _is_leg_surface(mi: MeshInstance3D, s: int) -> bool:
	var m: Material = mi.mesh.surface_get_material(s)
	if m != null and String(m.resource_name).to_lower().contains("ivory"):
		return false
	return true


static func _tri_index(src: Array) -> PackedInt32Array:
	if src.size() > Mesh.ARRAY_INDEX and src[Mesh.ARRAY_INDEX] != null:
		return src[Mesh.ARRAY_INDEX]
	var verts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
	var out: PackedInt32Array = PackedInt32Array()
	out.resize(verts.size())
	for i in verts.size():
		out[i] = i
	return out


static func _build_arrays(src: Array, idx: PackedInt32Array, tris: Array, xf: Transform3D, offset: Vector3) -> Array:
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	var verts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
	var has_n: bool = src.size() > Mesh.ARRAY_NORMAL and src[Mesh.ARRAY_NORMAL] != null
	var has_u: bool = src.size() > Mesh.ARRAY_TEX_UV and src[Mesh.ARRAY_TEX_UV] != null
	var nrm: PackedVector3Array = src[Mesh.ARRAY_NORMAL] if has_n else PackedVector3Array()
	var uv: PackedVector2Array = src[Mesh.ARRAY_TEX_UV] if has_u else PackedVector2Array()
	var vs: PackedVector3Array = PackedVector3Array()
	var ns: PackedVector3Array = PackedVector3Array()
	var us: PackedVector2Array = PackedVector2Array()
	var seq_ok: bool = true
	for t in tris:
		for k in 3:
			var vi: int = idx[int(t) * 3 + k]
			if vi != vs.size():
				seq_ok = false
			vs.append(xf * verts[vi] + offset)
			if has_n:
				ns.append(nrm[vi])
			if has_u:
				us.append(uv[vi])
	out[Mesh.ARRAY_VERTEX] = vs
	if has_n:
		out[Mesh.ARRAY_NORMAL] = ns
	if has_u:
		out[Mesh.ARRAY_TEX_UV] = us
	if seq_ok and src.size() > Mesh.ARRAY_COLOR and src[Mesh.ARRAY_COLOR] != null and src[Mesh.ARRAY_COLOR].size() == vs.size():
		out[Mesh.ARRAY_COLOR] = src[Mesh.ARRAY_COLOR]
	if seq_ok and src.size() > Mesh.ARRAY_TANGENT and src[Mesh.ARRAY_TANGENT] != null and src[Mesh.ARRAY_TANGENT].size() == vs.size() * 4:
		out[Mesh.ARRAY_TANGENT] = src[Mesh.ARRAY_TANGENT]
	return out


static func _zone_of(ctr: Vector3, fwd_z: bool, mid_fwd: float, mid_lat: float, use4: bool) -> int:
	var fwd: float = ctr.z if fwd_z else ctr.x
	var lat: float = ctr.x if fwd_z else ctr.z
	var f: int = 1 if fwd >= mid_fwd else 0
	var l: int = 1 if lat >= mid_lat else 0
	return (f * 2 + l) if use4 else l


static func _split_legs(root: Node3D, inst: Node3D) -> void:
	var sources: Array = []
	for n in _mesh_instances(inst):
		var mi0: MeshInstance3D = n as MeshInstance3D
		if mi0 == null or mi0.mesh == null or not mi0.visible:
			continue
		sources.append(mi0)
	if sources.is_empty():
		return
	var first: bool = true
	var box: AABB = AABB()
	for mi in sources:
		var xf: Transform3D = _rel(mi, inst)
		for s in mi.mesh.get_surface_count():
			if not _is_leg_surface(mi, s):
				continue
			var src: Array = mi.mesh.surface_get_arrays(s)
			var idx: PackedInt32Array = _tri_index(src)
			var verts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
			for i in range(0, idx.size(), 3):
				for k in 3:
					var p: Vector3 = xf * verts[idx[i + k]]
					if first:
						box = AABB(p, Vector3.ZERO)
						first = false
					else:
						box = box.expand(p)
	if first or box.size.y <= 0.0001:
		return
	var leg_top: float = box.position.y + box.size.y * 0.42
	var fwd_z: bool = box.size.z >= box.size.x
	var mid_fwd: float = (box.position.z + box.size.z * 0.5) if fwd_z else (box.position.x + box.size.x * 0.5)
	var mid_lat: float = (box.position.x + box.size.x * 0.5) if fwd_z else (box.position.z + box.size.z * 0.5)
	var cnt4: Array = [0, 0, 0, 0]
	var cnt2: Array = [0, 0]
	for mi in sources:
		var xf: Transform3D = _rel(mi, inst)
		for s in mi.mesh.get_surface_count():
			if not _is_leg_surface(mi, s):
				continue
			var src: Array = mi.mesh.surface_get_arrays(s)
			var idx: PackedInt32Array = _tri_index(src)
			var verts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
			for i in range(0, idx.size(), 3):
				var a: Vector3 = xf * verts[idx[i]]
				var b: Vector3 = xf * verts[idx[i + 1]]
				var c: Vector3 = xf * verts[idx[i + 2]]
				if a.y >= leg_top or b.y >= leg_top or c.y >= leg_top:
					continue
				var ctr: Vector3 = (a + b + c) / 3.0
				var fwd: float = ctr.z if fwd_z else ctr.x
				var lat: float = ctr.x if fwd_z else ctr.z
				var f: int = 1 if fwd >= mid_fwd else 0
				var l: int = 1 if lat >= mid_lat else 0
				cnt4[f * 2 + l] += 1
				cnt2[l] += 1
	var zones4: int = 0
	for c4 in cnt4:
		if int(c4) >= 2:
			zones4 += 1
	var use4: bool = zones4 >= 4
	var nzones: int = 4 if use4 else 2
	var valid: Array = []
	var any_valid: bool = false
	for z in nzones:
		var ok: bool = int(cnt4[z]) >= 2 if use4 else int(cnt2[z]) >= 2
		valid.append(ok)
		if ok:
			any_valid = true
	if not any_valid:
		return
	var zmin: Array = []
	var zmax: Array = []
	var ztris: Array = []
	for z in nzones:
		zmin.append(Vector3(1e9, 1e9, 1e9))
		zmax.append(Vector3(-1e9, -1e9, -1e9))
		ztris.append([])
	var body_tris: Dictionary = {}
	var leg_total: int = 0
	var body_total: int = 0
	var mats: Dictionary = {}
	for mi_idx in sources.size():
		var mi: MeshInstance3D = sources[mi_idx]
		var xf: Transform3D = _rel(mi, inst)
		for s in mi.mesh.get_surface_count():
			if not _is_leg_surface(mi, s):
				continue
			var key: String = "%d:%d" % [mi_idx, s]
			mats[key] = mi.get_active_material(s)
			var src: Array = mi.mesh.surface_get_arrays(s)
			var idx: PackedInt32Array = _tri_index(src)
			var verts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
			var body: Array = []
			for i in range(0, idx.size(), 3):
				var a: Vector3 = xf * verts[idx[i]]
				var b: Vector3 = xf * verts[idx[i + 1]]
				var c: Vector3 = xf * verts[idx[i + 2]]
				var zone: int = -1
				if a.y < leg_top and b.y < leg_top and c.y < leg_top:
					var zid: int = _zone_of((a + b + c) / 3.0, fwd_z, mid_fwd, mid_lat, use4)
					if bool(valid[zid]):
						zone = zid
				if zone < 0:
					body.append(i / 3)
					body_total += 1
				else:
					ztris[zone].append([mi_idx, s, i / 3])
					leg_total += 1
					zmin[zone] = (zmin[zone] as Vector3).min(a).min(b).min(c)
					zmax[zone] = (zmax[zone] as Vector3).max(a).max(b).max(c)
			body_tris[key] = body
	if leg_total == 0 or body_total == 0:
		return
	var body_meshes: Array = []
	for mi_idx2 in sources.size():
		var mi2: MeshInstance3D = sources[mi_idx2]
		var nm: ArrayMesh = ArrayMesh.new()
		for s2 in mi2.mesh.get_surface_count():
			var key2: String = "%d:%d" % [mi_idx2, s2]
			var src2: Array = mi2.mesh.surface_get_arrays(s2)
			var idx2: PackedInt32Array = _tri_index(src2)
			var tris2: Array = []
			if body_tris.has(key2):
				tris2 = body_tris[key2]
			else:
				for t2 in range(0, idx2.size(), 3):
					tris2.append(t2 / 3)
			if tris2.is_empty():
				continue
			var arr2: Array = _build_arrays(src2, idx2, tris2, Transform3D.IDENTITY, Vector3.ZERO)
			nm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr2)
			nm.surface_set_material(nm.get_surface_count() - 1, mi2.get_active_material(s2))
		if nm.get_surface_count() == 0:
			return
		body_meshes.append(nm)
	var leg_list: Array = []
	for z2 in nzones:
		if not bool(valid[z2]) or (ztris[z2] as Array).is_empty():
			continue
		var mn: Vector3 = zmin[z2]
		var mx: Vector3 = zmax[z2]
		var pivot: Vector3 = Vector3((mn.x + mx.x) * 0.5, mx.y, (mn.z + mx.z) * 0.5)
		var by_src: Dictionary = {}
		for item in ztris[z2]:
			var k2: String = "%d:%d" % [int(item[0]), int(item[1])]
			if not by_src.has(k2):
				by_src[k2] = []
			(by_src[k2] as Array).append(int(item[2]))
		var leg_mesh: ArrayMesh = ArrayMesh.new()
		for k3 in by_src.keys():
			var parts: PackedStringArray = String(k3).split(":")
			var mi3: MeshInstance3D = sources[int(parts[0])]
			var s3: int = int(parts[1])
			var src3: Array = mi3.mesh.surface_get_arrays(s3)
			var idx3: PackedInt32Array = _tri_index(src3)
			var arr3: Array = _build_arrays(src3, idx3, by_src[k3], _rel(mi3, inst), -pivot)
			leg_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr3)
			leg_mesh.surface_set_material(leg_mesh.get_surface_count() - 1, mats.get(k3))
		var leg: MeshInstance3D = MeshInstance3D.new()
		leg.name = "Leg%d" % z2
		leg.mesh = leg_mesh
		leg.position = pivot
		leg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		inst.add_child(leg)
		var front: bool = (z2 >= 2) if use4 else false
		var left: bool = (z2 % 2 == 1) if use4 else (z2 == 1)
		leg_list.append({"node": leg, "front": front, "left": left, "axis": ("x" if fwd_z else "z")})
	for mi_idx3 in sources.size():
		var mi4: MeshInstance3D = sources[mi_idx3]
		for s4 in mi4.mesh.get_surface_count():
			mi4.set_surface_override_material(s4, null)
		mi4.material_override = null
		mi4.mesh = body_meshes[mi_idx3] as ArrayMesh
	if not leg_list.is_empty():
		root.set_meta("legs", leg_list)


static func _skinned_aabb(inst: Node3D) -> AABB:
	var first: bool = true
	var skinned: bool = false
	var box: AABB = AABB()
	for n in _mesh_instances(inst):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.visible:
			continue
		var sk: Skeleton3D = null
		for p in mi.find_children("*", "Skeleton3D", true, false):
			sk = p as Skeleton3D
		if sk == null:
			var cur: Node = mi.get_parent()
			while cur != null and cur != inst and sk == null:
				if cur is Skeleton3D:
					sk = cur as Skeleton3D
				cur = cur.get_parent()
		var skin: Skin = mi.skin
		if sk == null or skin == null:
			var ab: AABB = _aabb_of(inst)
			return ab if first else box.merge(ab)
		var mats: Array = []
		for b in skin.get_bind_count():
			var bone_idx: int = skin.get_bind_bone(b)
			if bone_idx < 0:
				bone_idx = sk.find_bone(skin.get_bind_name(b))
			if bone_idx < 0:
				continue
			mats.append(sk.get_bone_global_pose(bone_idx) * skin.get_bind_pose(b))
		if mats.is_empty():
			var ab_m: AABB = _aabb_of(inst)
			return ab_m if first else box.merge(ab_m)
		var sk_rel: Transform3D = inst.transform * _rel(sk, inst)
		for s in mi.mesh.get_surface_count():
			var arr: Array = mi.mesh.surface_get_arrays(s)
			if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
				continue
			if not (arr[Mesh.ARRAY_BONES] is PackedInt32Array) or not (arr[Mesh.ARRAY_WEIGHTS] is PackedFloat32Array):
				continue
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			if verts.is_empty() or bones.is_empty() or weights.is_empty():
				continue
			var per: int = bones.size() / verts.size()
			if weights.size() / verts.size() < per:
				per = weights.size() / verts.size()
			if per <= 0:
				continue
			skinned = true
			for i in verts.size():
				var v: Vector3 = verts[i]
				var acc: Vector3 = Vector3.ZERO
				for k in per:
					var bi: int = bones[i * per + k]
					var w: float = weights[i * per + k]
					if w <= 0.0 or bi < 0 or bi >= mats.size():
						continue
					acc += (mats[bi] as Transform3D) * v * w
				var p: Vector3 = sk_rel * acc
				if first:
					box = AABB(p, Vector3.ZERO)
					first = false
				else:
					box = box.expand(p)
	if not skinned:
		return _aabb_of(inst)
	return box


static func find_anim(root: Node3D) -> AnimationPlayer:
	if root == null:
		return null
	for n in root.find_children("*", "AnimationPlayer", true, false):
		if n is AnimationPlayer:
			return n as AnimationPlayer
	return null


static func _mesh_instances(inst: Node3D) -> Array:
	var list: Array = []
	if inst is MeshInstance3D:
		list.append(inst)
	for n in inst.find_children("*", "MeshInstance3D", true, false):
		list.append(n)
	return list


static func _aabb_of(inst: Node3D) -> AABB:
	var first: bool = true
	var box: AABB = AABB()
	for n in _mesh_instances(inst):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.visible:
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


static func _mat(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)
	return mat


static func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi
