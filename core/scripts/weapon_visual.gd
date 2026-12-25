class_name WeaponVisual
extends RefCounted
## Модели оружия и инструментов, которые держат в руке (low-poly, из примитивов).
##
## Вид оружия берётся из поля "weapon_kind" в items_data.gd:
##   "club" (дубина), "spear" (копьё), "knife" (нож), "axe" (топор), "pickaxe" (кирка).
## Если weapon_kind нет — смотрится tool_class (у кирок и топоров он совпадает).
##
## Точка (0, 0, 0) — это место хвата рукой. Древко идёт вверх по +Y,
## лезвие/наконечник — по +Y (у топора лезвие смотрит в +Z — вперёд по удару).


static func build(item_id: StringName, parent: Node3D, scale_factor: float = 1.0) -> Node3D:
	if parent == null:
		return null
	var root: Node3D = Node3D.new()
	root.name = "Weapon_%s" % String(item_id)
	parent.add_child(root)

	var data: Dictionary = ItemDB.get_item(item_id) if ItemDB != null else {}
	var kind: String = String(data.get("weapon_kind", ""))
	if kind == "":
		kind = String(data.get("tool_class", ""))
	var tier: int = int(data.get("tier", 1))
	var metal_color: Color = _metal_color(item_id, tier)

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
		_:
			_build_club(root)

	if not is_equal_approx(scale_factor, 1.0):
		root.scale = Vector3.ONE * scale_factor
	return root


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
