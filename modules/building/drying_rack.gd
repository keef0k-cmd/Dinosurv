class_name DryingRack
extends Interactable
## Сушилка каменного века: четыре жерди с перекладинами, на которых вялится добыча.
## ПКМ — положить то, что лежит в руке или в инвентаре первым подходящим:
##   hide → dried_hide (1 шт. за 1 шкуру), meat → dried_meat, berry → dried_berries, herb → dried_herb_early.
## Всё сушится мгновенно (как «первая эпоха — всё просто»), но требует, чтобы сушилка стояла
## под открытым небом (день). Ночью сушить нельзя — роса портит.
## Также на сушилке можно просто повесить шкуру для вида (визуал).

@export var dry_hide_to: StringName = &"dried_hide"
@export var dry_meat_to: StringName = &"dried_meat"
@export var dry_berry_to: StringName = &"dried_berries"
@export var dry_herb_to: StringName = &"dried_herb_early"

var _hide_mesh: MeshInstance3D = null
var _meat_mesh: MeshInstance3D = null
var _berry_mesh: MeshInstance3D = null
var _herb_mesh: MeshInstance3D = null


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Сушилка"
	super._ready()
	add_to_group("drying_rack")
	_build_visual()
	_update_visual()
	SurfaceTextures.apply_auto(self, 1.4, 0.6)


func can_interact() -> bool:
	return true


func get_interaction_prompt(actor: Node = null) -> String:
	var what: String = _what_can_dry(actor)
	if what == "":
		return "ПКМ — сушить: нужны шкуры, мясо, ягоды или трава"
	if WorldClock != null and WorldClock.is_night():
		return "Сушилка: ночью роса — сушите днём (%s)" % what
	return "ПКМ — высушить: %s" % what


func _what_can_dry(actor: Node) -> String:
	if actor == null:
		return ""
	var inv: Variant = actor.get("inventory")
	if inv == null:
		return ""
	if int(inv.get_count(&"hide")) > 0:
		return "шкура → высушенная шкура"
	if int(inv.get_count(&"meat")) > 0:
		return "мясо → вяленое мясо"
	if int(inv.get_count(&"berry")) > 0:
		return "ягоды → сушёные ягоды"
	if int(inv.get_count(&"herb")) > 0:
		return "трава → сушёная трава"
	return ""


func _on_interact(actor: Node) -> void:
	if actor == null:
		return
	var inv: Variant = actor.get("inventory")
	if inv == null:
		return
	if WorldClock != null and WorldClock.is_night():
		Events.action_failed.emit("Ночью роса — сушите днём")
		return
	var done: bool = false
	if int(inv.get_count(&"hide")) > 0 and inv.remove_item(&"hide", 1):
		inv.add_item(dry_hide_to, 1)
		_show_visual(_hide_mesh)
		Events.notice.emit("Шкура высушена")
		done = true
	elif int(inv.get_count(&"meat")) > 0 and inv.remove_item(&"meat", 1):
		inv.add_item(dry_meat_to, 1)
		_show_visual(_meat_mesh)
		Events.notice.emit("Мясо провялено")
		done = true
	elif int(inv.get_count(&"berry")) > 0 and inv.remove_item(&"berry", 1):
		inv.add_item(dry_berry_to, 1)
		_show_visual(_berry_mesh)
		Events.notice.emit("Ягоды высушены")
		done = true
	elif int(inv.get_count(&"herb")) > 0 and inv.remove_item(&"herb", 1):
		inv.add_item(dry_herb_to, 1)
		_show_visual(_herb_mesh)
		Events.notice.emit("Трава высушена")
		done = true
	if not done:
		Events.action_failed.emit("Нечего сушить")
		return
	if actor.has_method("add_xp"):
		actor.add_xp(&"survival", 1.0)


func _show_visual(which: MeshInstance3D) -> void:
	if which != null:
		which.visible = true


func _update_visual() -> void:
	# Пока ничего не сохло — на пустой сушилке ничего не висит.
	if _hide_mesh != null:
		_hide_mesh.visible = false
	if _meat_mesh != null:
		_meat_mesh.visible = false
	if _berry_mesh != null:
		_berry_mesh.visible = false
	if _herb_mesh != null:
		_herb_mesh.visible = false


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


func _add_cyl(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color, rot_deg: Vector3 = Vector3.ZERO, segments: int = 7) -> MeshInstance3D:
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

	var wood: Color = Color("#7A4B22")
	var dark: Color = Color("#4E2E18")

	# Четыре жерди.
	_add_cyl(visual, Vector3(-0.85, 0.7, -0.35), 0.05, 1.4, dark, Vector3(0.0, 0.0, -10.0))
	_add_cyl(visual, Vector3(0.85, 0.7, -0.35), 0.05, 1.4, dark, Vector3(0.0, 0.0, 10.0))
	_add_cyl(visual, Vector3(-0.85, 0.7, 0.35), 0.05, 1.4, dark, Vector3(10.0, 0.0, 0.0))
	_add_cyl(visual, Vector3(0.85, 0.7, 0.35), 0.05, 1.4, dark, Vector3(-10.0, 0.0, 0.0))
	# Перекладины.
	_add_cyl(visual, Vector3(0.0, 1.3, -0.35), 0.04, 1.8, wood, Vector3(0.0, 0.0, 90.0))
	_add_cyl(visual, Vector3(0.0, 1.3, 0.35), 0.04, 1.8, wood, Vector3(0.0, 0.0, 90.0))
	_add_cyl(visual, Vector3(0.0, 1.05, 0.0), 0.03, 1.7, wood, Vector3(0.0, 0.0, 90.0))

	# Шкура, мясо, ягоды, трава появятся на жердях, когда начнёте сушить.
	_hide_mesh = _add_box(visual, Vector3(-0.25, 1.05, 0.0), Vector3(0.7, 0.75, 0.05), Color("#C49A6C"))
	_meat_mesh = _add_box(visual, Vector3(0.45, 0.95, 0.0), Vector3(0.35, 0.45, 0.08), Color("#9E3B2E"))
	_berry_mesh = _add_box(visual, Vector3(-0.55, 1.15, 0.0), Vector3(0.3, 0.2, 0.15), Color("#C8382F"))
	_herb_mesh = _add_box(visual, Vector3(0.55, 1.15, 0.0), Vector3(0.25, 0.3, 0.2), Color("#6B9C42"))

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(1.9, 1.3, 0.9)
	col.shape = shape
	col.position = Vector3(0.0, 0.65, 0.0)
	add_child(col)


func get_save_data() -> Dictionary:
	return {"hide": _hide_mesh.visible if _hide_mesh != null else false,
		"meat": _meat_mesh.visible if _meat_mesh != null else false,
		"berry": _berry_mesh.visible if _berry_mesh != null else false,
		"herb": _herb_mesh.visible if _herb_mesh != null else false}


func load_save_data(data: Dictionary) -> void:
	if _hide_mesh != null:
		_hide_mesh.visible = bool(data.get("hide", false))
	if _meat_mesh != null:
		_meat_mesh.visible = bool(data.get("meat", false))
	if _berry_mesh != null:
		_berry_mesh.visible = bool(data.get("berry", false))
	if _herb_mesh != null:
		_herb_mesh.visible = bool(data.get("herb", false))
