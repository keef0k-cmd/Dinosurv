class_name WeaponVisual
extends RefCounted
## Модели оружия и инструментов, которые держат в руке: low-poly .glb из assets/models/weapons
## (club, spear, knife, axe, pickaxe, bow, fishing_rod), при отсутствии файла — примитив.
##
## Вид оружия берётся из поля "weapon_kind" в items_data.gd:
##   "club" (дубина), "spear" (копьё), "knife" (нож), "axe" (топор), "pickaxe" (кирка), "bow" (лук).
## Если weapon_kind нет — смотрится tool_class (у кирок и топоров он совпадает, у удочки — "rod").
##
## Точка (0, 0, 0) — это место хвата рукой. Древко идёт вверх по +Y,
## лезвие/наконечник — по +Y (у топора лезвие смотрит в +Z — вперёд по удару).
##
## У «Грубого топора» (crude_axe) есть готовая модель из Blender (axe_low.fbx):
## у игрока (for_player = true) — она, у NPC — .glb по словарю (kind "axe") или примитив.

const WEAPON_MODEL_DIR: String = "res://assets/models/weapons/"
const WEAPON_MODELS: Dictionary = {
	"club": {"file": "club.glb", "length": 0.8, "rot": Vector3(0.0, 0.0, 90.0)},
	"spear": {"file": "spear.glb", "length": 1.2, "rot": Vector3.ZERO},
	"knife": {"file": "knife.glb", "length": 0.35, "rot": Vector3(-90.0, 0.0, 0.0)},
	"axe": {"file": "axe.glb", "length": 0.7, "rot": Vector3.ZERO},
	"pickaxe": {"file": "pickaxe.glb", "length": 0.7, "rot": Vector3.ZERO},
	"bow": {"file": "bow.glb", "length": 0.9, "rot": Vector3.ZERO},
	"rod": {"file": "fishing_rod.glb", "length": 1.4, "rot": Vector3.ZERO},
	"rod_2": {"file": "FishingRod_Lvl2.fbx", "length": 1.5, "rot": Vector3.ZERO},
	"rod_3": {"file": "FishingRod_Lvl3.fbx", "length": 1.6, "rot": Vector3.ZERO},
	"rod_4": {"file": "FishingRod_Lvl4.fbx", "length": 1.7, "rot": Vector3.ZERO},
	"rod_5": {"file": "FishingRod_Lvl5.fbx", "length": 1.8, "rot": Vector3.ZERO},
}
const CRUDE_AXE_MODEL_PATH: String = "res://assets/models/stone_axe/source/axe_low.fbx"
const CRUDE_AXE_ALBEDO_PATH: String = "res://assets/models/stone_axe/textures/axe_low_Material.001_BaseColor.png"
const CRUDE_AXE_NORMAL_PATH: String = "res://assets/models/stone_axe/textures/axe_low_Material.001_Normal.png"
## Модель: рукоять ~2.2 ед. вдоль Y, лезвие смотрит в -Z (клин сходит на нет).
## Масштаб 0.27 даёт топор ~0.6 м (как у примитивного), хват — на 0.81 ниже центра.
## Поворот на 180° вокруг Y разворачивает лезвие вперёд по +Z.
const CRUDE_AXE_MODEL_SCALE: float = 0.27
const CRUDE_AXE_HOLD_Y: float = 0.81


static func build(item_id: StringName, parent: Node3D, scale_factor: float = 1.0, for_player: bool = false) -> Node3D:
	if parent == null:
		return null
	var root: Node3D = Node3D.new()
	root.name = "Weapon_%s" % String(item_id)
	parent.add_child(root)

	# Грубый топор игроку — готовая модель; если файла нет — рисуем примитив.
	if for_player and item_id == &"crude_axe" and _build_crude_axe_model(root):
		if not is_equal_approx(scale_factor, 1.0):
			root.scale = Vector3.ONE * scale_factor
		return root

	var data: Dictionary = ItemDB.get_item(item_id) if ItemDB != null else {}
	var kind: String = String(data.get("weapon_kind", ""))
	if kind == "":
		kind = String(data.get("tool_class", ""))
	var tier: int = int(data.get("tier", 1))
	var metal_color: Color = _metal_color(item_id, tier)
	if _try_build_model(root, kind, item_id):
		if not is_equal_approx(scale_factor, 1.0):
			root.scale = Vector3.ONE * scale_factor
		return root

	match kind:
		"club":
			_build_club(root)
		"spear":
			_build_spear(root, metal_color)
		"knife":
			_build_knife(root, metal_color)
		"axe":
			_build_axe(root, metal_color)
		"pickaxe":
			_build_pickaxe(root, metal_color)
		"bow":
			_build_bow(root)
		_:
			_build_club(root)

	if not is_equal_approx(scale_factor, 1.0):
		root.scale = Vector3.ONE * scale_factor
	return root


## Готовая модель грубого топора (axe_low.fbx): один матовый материал с текстурой
## цвета и картой рельефа; металл/шероховатость из файла не берём — бликов нет.
## Возвращает true, если модель удалось поставить.
static func _build_crude_axe_model(root: Node3D) -> bool:
	if not ResourceLoader.exists(CRUDE_AXE_MODEL_PATH):
		return false
	var packed: PackedScene = load(CRUDE_AXE_MODEL_PATH) as PackedScene
	if packed == null:
		return false
	var inst: Node3D = packed.instantiate() as Node3D
	if inst == null:
		return false
	inst.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	inst.scale = Vector3.ONE * CRUDE_AXE_MODEL_SCALE
	inst.position = Vector3(0.0, CRUDE_AXE_HOLD_Y * CRUDE_AXE_MODEL_SCALE, 0.0)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 1.0, 1.0)
	if ResourceLoader.exists(CRUDE_AXE_ALBEDO_PATH):
		mat.albedo_texture = load(CRUDE_AXE_ALBEDO_PATH) as Texture2D
	if ResourceLoader.exists(CRUDE_AXE_NORMAL_PATH):
		mat.normal_enabled = true
		mat.normal_texture = load(CRUDE_AXE_NORMAL_PATH) as Texture2D
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	SurfaceTextures.make_matte(mat)
	for n in inst.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi != null:
			mi.material_override = mat
	root.add_child(inst)
	return true


static func _try_build_model(root: Node3D, kind: String, item_id: StringName) -> bool:
	var key: String = kind
	if kind == "rod":
		var suffix: String = String(item_id).trim_prefix("fishing_rod")
		key = "rod" + suffix if suffix.begins_with("_") else "rod"
	var spec: Dictionary = WEAPON_MODELS.get(key, {})
	if spec.is_empty():
		return false
	var path: String = WEAPON_MODEL_DIR + String(spec.get("file", ""))
	if not ResourceLoader.exists(path):
		return false
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		return false
	var inst: Node3D = packed.instantiate() as Node3D
	if inst == null:
		return false
	inst.rotation_degrees = spec.get("rot", Vector3.ZERO) as Vector3
	var box: AABB = _model_aabb(inst)
	var longest: float = maxf(box.size.x, maxf(box.size.y, box.size.z))
	if longest <= 0.0001:
		inst.free()
		return false
	var target: float = float(spec.get("length", 0.8))
	var k: float = target / longest
	var drop: float = 0.0 if key == "bow" or key.begins_with("rod") else 0.15
	inst.scale = Vector3.ONE * k
	inst.position = Vector3(-(box.position.x + box.size.x * 0.5) * k, -box.position.y * k - target * drop, -(box.position.z + box.size.z * 0.5) * k)
	inst.name = "WeaponModel"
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
	root.add_child(inst)
	return true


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


static func _metal_color(item_id: StringName, tier: int) -> Color:
	var id_text: String = String(item_id)
	if tier >= 3 or id_text.begins_with("iron"):
		return Color("#9AA3AD")
	if tier <= 1 or id_text.begins_with("crude"):
		return Color("#7C7A72")
	return Color("#B0A58F")


static func _mat(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	SurfaceTextures.make_matte(m)
	return m


static func _box(parent: Node3D, pos: Vector3, size: Vector3, mat: StandardMaterial3D, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func _cyl(parent: Node3D, pos: Vector3, radius: float, height: float, mat: StandardMaterial3D, segments: int = 7) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


## Дубина: толстая палка с утолщением на конце и каменной обвязкой.
static func _build_club(root: Node3D) -> void:
	var wood: StandardMaterial3D = _mat(Color("#7A4B22"))
	var dark: StandardMaterial3D = _mat(Color("#5E3B1E"))
	var stone: StandardMaterial3D = _mat(Color("#8A8C8F"))
	_cyl(root, Vector3(0.0, 0.20, 0.0), 0.045, 0.50, wood)
	_cyl(root, Vector3(0.0, 0.55, 0.0), 0.075, 0.42, wood)
	_cyl(root, Vector3(0.0, 0.36, 0.0), 0.06, 0.12, dark)
	_box(root, Vector3(0.0, 0.74, 0.0), Vector3(0.24, 0.2, 0.24), stone)
	_box(root, Vector3(0.0, 0.74, 0.0), Vector3(0.16, 0.26, 0.16), stone)


## Копьё: длинное древко, обмотка и каменный наконечник.
static func _build_spear(root: Node3D, tip_color: Color) -> void:
	var wood: StandardMaterial3D = _mat(Color("#8B5A2B"))
	var dark: StandardMaterial3D = _mat(Color("#5E3B1E"))
	var tip: StandardMaterial3D = _mat(tip_color)
	_cyl(root, Vector3(0.0, 0.55, 0.0), 0.028, 1.5, wood)
	_box(root, Vector3(0.0, 1.32, 0.0), Vector3(0.075, 0.26, 0.05), tip)
	_box(root, Vector3(0.0, 1.46, 0.0), Vector3(0.04, 0.12, 0.04), tip)
	_cyl(root, Vector3(0.0, 1.16, 0.0), 0.045, 0.08, dark)
	_cyl(root, Vector3(0.0, 0.05, 0.0), 0.05, 0.1, dark)


## Нож: короткая рукоять и каменное лезвие.
static func _build_knife(root: Node3D, blade_color: Color) -> void:
	var handle: StandardMaterial3D = _mat(Color("#6B4423"))
	var blade: StandardMaterial3D = _mat(blade_color)
	_cyl(root, Vector3(0.0, 0.08, 0.0), 0.035, 0.18, handle)
	_box(root, Vector3(0.0, 0.19, 0.0), Vector3(0.09, 0.03, 0.06), handle)
	_box(root, Vector3(0.0, 0.33, 0.0), Vector3(0.07, 0.26, 0.035), blade)
	_box(root, Vector3(0.0, 0.48, 0.0), Vector3(0.035, 0.1, 0.028), blade)


## Топор: рукоять и широкое лезвие сбоку.
static func _build_axe(root: Node3D, blade_color: Color) -> void:
	var wood: StandardMaterial3D = _mat(Color("#8B5A2B"))
	var dark: StandardMaterial3D = _mat(Color("#5E3B1E"))
	var blade: StandardMaterial3D = _mat(blade_color)
	_cyl(root, Vector3(0.0, 0.28, 0.0), 0.04, 0.6, wood)
	_box(root, Vector3(0.0, 0.50, 0.06), Vector3(0.09, 0.16, 0.14), dark)
	_box(root, Vector3(0.0, 0.50, 0.17), Vector3(0.06, 0.28, 0.2), blade)
	_box(root, Vector3(0.0, 0.50, 0.28), Vector3(0.035, 0.32, 0.04), dark)


## Кирка: рукоять и загнутая голова с двумя остриями.
static func _build_pickaxe(root: Node3D, head_color: Color) -> void:
	var wood: StandardMaterial3D = _mat(Color("#8B5A2B"))
	var dark: StandardMaterial3D = _mat(Color("#5E3B1E"))
	var head: StandardMaterial3D = _mat(head_color)
	_cyl(root, Vector3(0.0, 0.28, 0.0), 0.04, 0.6, wood)
	_box(root, Vector3(0.0, 0.56, 0.0), Vector3(0.07, 0.09, 0.22), dark)
	_box(root, Vector3(0.0, 0.52, 0.18), Vector3(0.06, 0.09, 0.24), head, Vector3(24.0, 0.0, 0.0))
	_box(root, Vector3(0.0, 0.52, -0.18), Vector3(0.06, 0.09, 0.24), head, Vector3(-24.0, 0.0, 0.0))


## Лук: рукоять в центре, дуга из коротких боксов по сторонам и тонкая тетива.
static func _build_bow(root: Node3D) -> void:
	var wood := _mat(Color("#7a5230"))
	var wood_dark := _mat(Color("#5c3d22"))
	var string_mat := _mat(Color("#d8cfb8"))
	_cyl(root, Vector3(0.0, 0.0, 0.0), 0.022, 0.22, wood_dark, 6)
	for i in 4:
		var side := -1.0 if i % 2 == 0 else 1.0
		var y := -0.26 + 0.17 * float(i / 2)
		var x := side * (0.10 + 0.04 * float(i % 2))
		_box(root, Vector3(x, y, 0.0), Vector3(0.28, 0.035, 0.03), wood, Vector3(0.0, 0.0, side * 18.0))
	_box(root, Vector3(0.0, 0.0, 0.0), Vector3(0.012, 0.86, 0.012), string_mat)
