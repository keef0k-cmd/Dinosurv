class_name Workbench
extends Interactable
## Верстак — станция "workbench".
## ПКМ рядом — открывает меню крафта в режиме этой станции (рецепт «Факел» и будущие механизмы).
## Ставится из инвентаря клавишей B, сохраняется автоматически.

@export var station_id: String = "workbench"

var _tools_pivot: Node3D = null


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Верстак"
	super._ready()
	add_to_group("station")
	_build_visual()
	SurfaceTextures.apply_auto(self, 1.4, 0.6)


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

	var wood: Color = Color("#8B5A2B")
	var wood_dark: Color = Color("#6B4423")
	var metal: Color = Color("#9AA3AD")

	# Столешница.
	_add_box(visual, Vector3(0.0, 1.0, 0.0), Vector3(2.0, 0.16, 1.1), wood)

	# Ножки.
	_add_box(visual, Vector3(0.85, 0.5, 0.45), Vector3(0.16, 1.0, 0.16), wood_dark)
	_add_box(visual, Vector3(-0.85, 0.5, 0.45), Vector3(0.16, 1.0, 0.16), wood_dark)
	_add_box(visual, Vector3(0.85, 0.5, -0.45), Vector3(0.16, 1.0, 0.16), wood_dark)
	_add_box(visual, Vector3(-0.85, 0.5, -0.45), Vector3(0.16, 1.0, 0.16), wood_dark)

	# Полка под столешницей.
	_add_box(visual, Vector3(0.0, 0.42, 0.0), Vector3(1.7, 0.08, 0.8), wood_dark)

	# Задний щит с инструментами (стойка).
	_add_box(visual, Vector3(0.0, 1.55, -0.5), Vector3(2.0, 1.0, 0.10), wood_dark)
	_add_box(visual, Vector3(0.70, 1.05, -0.5), Vector3(0.14, 0.9, 0.14), wood_dark)
	_add_box(visual, Vector3(-0.70, 1.05, -0.5), Vector3(0.14, 0.9, 0.14), wood_dark)

	# Молоток на щите.
	_add_box(visual, Vector3(-0.45, 1.55, -0.42), Vector3(0.08, 0.55, 0.08), Color("#7A4B22"))
	_add_box(visual, Vector3(-0.45, 1.86, -0.42), Vector3(0.34, 0.16, 0.14), metal)

	# Клещи-подобие.
	_add_box(visual, Vector3(0.35, 1.6, -0.42), Vector3(0.06, 0.6, 0.06), metal, Vector3(0.0, 0.0, 8.0))
	_add_box(visual, Vector3(0.45, 1.6, -0.42), Vector3(0.06, 0.6, 0.06), metal, Vector3(0.0, 0.0, -8.0))

	# Тиски на столешнице.
	_add_box(visual, Vector3(0.55, 1.14, 0.25), Vector3(0.3, 0.16, 0.22), metal)
	_add_box(visual, Vector3(0.55, 1.24, 0.25), Vector3(0.12, 0.12, 0.26), metal)

	# Угольник/линейка.
	_add_box(visual, Vector3(-0.3, 1.10, 0.3), Vector3(0.7, 0.04, 0.10), Color("#D8C08A"))

	# Коллизия.
	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(2.2, 1.9, 1.3)
	col.shape = shape
	col.position = Vector3(0.0, 0.95, 0.0)
	add_child(col)


func get_save_data() -> Dictionary:
	return {"station": station_id}


func load_save_data(data: Dictionary) -> void:
	if data.has("station"):
		station_id = String(data["station"])
