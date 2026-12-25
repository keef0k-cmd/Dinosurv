class_name Sawmill
extends Interactable
## Пилорама — первая производственная станция.
## ПКМ рядом — открывает меню крафта в режиме станции "sawmill" (рецепт «Доски»).
## Ставится из инвентаря клавишей B, как костёр. Сохраняется автоматически
## (SaveManager сохраняет поставленные объекты по метке origin_dynamic).

@export var station_id: String = "sawmill"
@export var blade_spin_speed: float = 9.0

var _blade_pivot: Node3D = null


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Пилорама"
	super._ready()
	add_to_group("station")
	_build_visual()
	SurfaceTextures.apply_auto(self, 1.4, 0.6)


func _process(delta: float) -> void:
	if _blade_pivot == null:
		return
	if _is_station_menu_open():
		_blade_pivot.rotate_object_local(Vector3.UP, delta * blade_spin_speed)


func get_station_id() -> String:
	return station_id


func can_interact() -> bool:
	return true


func get_interaction_prompt(_actor: Node = null) -> String:
	return "ПКМ — работать: %s" % display_name


func _on_interact(_actor: Node) -> void:
	var menu: Node = get_tree().get_first_node_in_group("crafting_menu")
	if menu == null:
		Events.action_failed.emit("Меню крафта не найдено")
		return
	if menu.has_method("open_at_station"):
		menu.call("open_at_station", station_id)


func _is_station_menu_open() -> bool:
	var menu: Node = get_tree().get_first_node_in_group("crafting_menu")
	if menu == null:
		return false
	if not menu.has_method("is_open_at"):
		return false
	return bool(menu.call("is_open_at", station_id))


# ---------------------------------------------------------------- Модель

func _make_material(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)
	return mat


func _add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = _make_material(color)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color, rot_deg: Vector3 = Vector3.ZERO, segments: int = 8) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	mi.mesh = mesh
	mi.material_override = _make_material(color)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)

	var wood_dark: Color = Color("#6B4423")
	var wood_light: Color = Color("#8B5A2B")
	var metal: Color = Color("#9AA3AD")
	var log_color: Color = Color("#A5723F")

	# Станина (стол).
	_add_box(visual, Vector3(0.0, 1.0, 0.0), Vector3(2.2, 0.18, 1.2), wood_light)

	# Четыре ножки.
	_add_box(visual, Vector3(0.95, 0.5, 0.5), Vector3(0.16, 1.0, 0.16), wood_dark)
	_add_box(visual, Vector3(-0.95, 0.5, 0.5), Vector3(0.16, 1.0, 0.16), wood_dark)
	_add_box(visual, Vector3(0.95, 0.5, -0.5), Vector3(0.16, 1.0, 0.16), wood_dark)
	_add_box(visual, Vector3(-0.95, 0.5, -0.5), Vector3(0.16, 1.0, 0.16), wood_dark)

	# Поперечные балки под столом.
	_add_box(visual, Vector3(0.0, 0.35, 0.5), Vector3(1.9, 0.12, 0.14), wood_dark)
	_add_box(visual, Vector3(0.0, 0.35, -0.5), Vector3(1.9, 0.12, 0.14), wood_dark)

	# Бревно на столе (лежит вдоль оси X).
	_add_cylinder(visual, Vector3(0.0, 1.32, 0.0), 0.22, 1.8, log_color, Vector3(0.0, 0.0, 90.0), 10)

	# Направляющие для бревна.
	_add_box(visual, Vector3(0.0, 1.14, 0.34), Vector3(2.0, 0.06, 0.12), wood_dark)
	_add_box(visual, Vector3(0.0, 1.14, -0.34), Vector3(2.0, 0.06, 0.12), wood_dark)

	# Узел с диском: ось вращения — локальная Y.
	_blade_pivot = Node3D.new()
	_blade_pivot.name = "BladePivot"
	_blade_pivot.position = Vector3(0.2, 1.36, 0.0)
	_blade_pivot.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	visual.add_child(_blade_pivot)

	# Сам диск (плоский цилиндр).
	var blade: MeshInstance3D = _add_cylinder(_blade_pivot, Vector3.ZERO, 0.42, 0.05, metal, Vector3.ZERO, 16)
	blade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Засечка на диске, чтобы вращение было видно.
	_add_box(_blade_pivot, Vector3(0.0, 0.0, 0.30), Vector3(0.10, 0.07, 0.16), Color("#E7E7E7"))

	# Опора/кожух диска.
	_add_box(visual, Vector3(0.2, 1.36, -0.62), Vector3(0.20, 0.9, 0.20), wood_dark)
	_add_box(visual, Vector3(0.2, 1.85, -0.55), Vector3(0.24, 0.16, 0.40), wood_dark)

	# Рычаг сбоку.
	_add_box(visual, Vector3(-0.9, 1.25, 0.62), Vector3(0.10, 0.10, 0.5), wood_dark)

	# Коллизия станка.
	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(2.4, 1.8, 1.4)
	col.shape = shape
	col.position = Vector3(0.0, 0.9, 0.0)
	add_child(col)


func get_save_data() -> Dictionary:
	return {"station": station_id}


func load_save_data(data: Dictionary) -> void:
	if data.has("station"):
		station_id = String(data["station"])
