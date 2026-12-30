class_name Workbench
extends Interactable
## Верстак — станция "workbench".
## ПКМ рядом — открывает меню крафта в режиме этой станции (рецепт «Факел» и будущие механизмы).
## Ставится из инвентаря клавишей B, сохраняется автоматически.

const BuildData := preload("res://data/build/build_data.gd")

@export var station_id: String = "workbench"

var hp: float = 0.0
var max_hp: float = 0.0

var _tools_pivot: Node3D = null
var _visual: Node3D = null
var _mats: Array = []


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Верстак"
	super._ready()
	add_to_group("station")
	add_to_group("build_piece")
	var element: Dictionary = BuildData.get_element(&"workbench")
	if not element.is_empty():
		hp = float(element.get("hp", 0.0))
		max_hp = hp
	_build_visual()
	SurfaceTextures.apply_auto(self, 1.4, 0.6)
	_collect_mats()
	_apply_damage_visual()


func take_damage(amount: float, _source: Node = null) -> void:
	if amount <= 0.0 or hp <= 0.0:
		return
	hp = maxf(0.0, hp - amount)
	_apply_damage_visual()
	if hp <= 0.0:
		_break()


func is_alive() -> bool:
	return hp > 0.0


func get_hp() -> float:
	return hp


func set_hp(value: float) -> void:
	hp = clampf(value, 0.0, max_hp) if max_hp > 0.0 else maxf(0.0, value)
	_apply_damage_visual()


func _collect_mats() -> void:
	_mats.clear()
	if _visual == null:
		return
	var meshes: Array = []
	if _visual is MeshInstance3D:
		meshes.append(_visual)
	for node in _visual.find_children("*", "MeshInstance3D", true, false):
		meshes.append(node)
	for node in meshes:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var ov: StandardMaterial3D = mi.material_override as StandardMaterial3D
		if ov != null:
			_mats.append({"mat": ov, "color": ov.albedo_color})
			continue
		for i in range(mi.mesh.get_surface_count()):
			var mat: StandardMaterial3D = mi.get_surface_override_material(i) as StandardMaterial3D
			if mat != null:
				_mats.append({"mat": mat, "color": mat.albedo_color})


func _apply_damage_visual() -> void:
	if _mats.is_empty():
		return
	var ratio: float = clampf(hp / max_hp, 0.0, 1.0) if max_hp > 0.0 else 1.0
	var k: float = 0.64 + 0.36 * ratio
	for entry in _mats:
		var mat: StandardMaterial3D = entry["mat"] as StandardMaterial3D
		var c: Color = entry["color"] as Color
		mat.albedo_color = Color(c.r * k, c.g * k, c.b * k, c.a)


func _break() -> void:
	var manager: Node = get_tree().get_first_node_in_group("build_manager") if is_inside_tree() else null
	if manager != null and is_instance_valid(manager) and manager.has_method("destroy_piece"):
		manager.call("destroy_piece", self)
		return
	Events.building_removed.emit(self)
	queue_free()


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


func _model_bounds(node: Node, xf: Transform3D, acc: AABB, has: bool) -> Array:
	var out_aabb: AABB = acc
	var out_has: bool = has
	if node is Node3D:
		xf = xf * (node as Node3D).transform
	if node is MeshInstance3D:
		var box: AABB = xf * (node as MeshInstance3D).get_aabb()
		out_aabb = out_aabb.merge(box) if out_has else box
		out_has = true
	for child in node.get_children():
		var r: Array = _model_bounds(child, xf, out_aabb, out_has)
		out_aabb = r[0]
		out_has = r[1]
	return [out_aabb, out_has]


func _model_meshes(model: Node3D) -> Array:
	var list: Array = []
	if model is MeshInstance3D:
		list.append(model)
	for node in model.find_children("*", "MeshInstance3D", true, false):
		list.append(node)
	return list


func _add_model(visual: Node3D) -> bool:
	var file: String = "workbench.glb"
	var path: String = "res://assets/models/props/%s" % file
	if not ResourceLoader.exists(path):
		return false
	var scene: PackedScene = load(path) as PackedScene
	if scene == null:
		return false
	var raw: Node = scene.instantiate()
	if not (raw is Node3D):
		raw.free()
		return false
	var model: Node3D = raw as Node3D
	for node in _model_meshes(model):
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		mi.set_meta("model_mesh", true)
		for i in range(mi.mesh.get_surface_count()):
			var src_mat: Material = mi.get_active_material(i)
			if src_mat is StandardMaterial3D:
				var mat: StandardMaterial3D = src_mat.duplicate() as StandardMaterial3D
				SurfaceTextures.make_matte(mat)
				mi.set_surface_override_material(i, mat)
	var b: Array = _model_bounds(model, Transform3D.IDENTITY, AABB(), false)
	if not bool(b[1]):
		model.free()
		return false
	var box: AABB = b[0]
	var k: float = 0.95 / maxf(box.size.y, 0.001)
	var center: Vector3 = box.position + box.size * 0.5
	var holder: Node3D = Node3D.new()
	holder.name = "Model"
	holder.scale = Vector3.ONE * k
	holder.position = Vector3(-center.x * k, -box.position.y * k, -center.z * k)
	holder.set_meta("model_source", file)
	holder.add_child(model)
	visual.add_child(holder)
	return true


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	_visual = visual
	if _add_model(visual):
		var col_m: CollisionShape3D = CollisionShape3D.new()
		col_m.name = "CollisionShape3D"
		var shape_m: BoxShape3D = BoxShape3D.new()
		shape_m.size = Vector3(2.2, 1.9, 1.3)
		col_m.shape = shape_m
		col_m.position = Vector3(0.0, 0.95, 0.0)
		add_child(col_m)
		return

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
	return {"station": station_id, "hp": hp}


func load_save_data(data: Dictionary) -> void:
	if data.has("station"):
		station_id = String(data["station"])
	if data.has("hp"):
		var hp_raw: Variant = data.get("hp")
		if hp_raw is float or hp_raw is int:
			set_hp(float(hp_raw))
