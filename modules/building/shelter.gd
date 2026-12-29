class_name Shelter
extends Interactable
## Шалаш из жердей и травы. Греет днём и ночью, ночью можно поспать до утра.

const BuildData := preload("res://data/build/build_data.gd")
const RepairHelper = preload("res://core/scripts/repair_helper.gd")

@export var heat_radius: float = 4.0

var hp: float = 0.0
var max_hp: float = 0.0

var _visual: Node3D = null
var _mats: Array = []


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Шалаш"
	super._ready()
	add_to_group("shelter")
	add_to_group("build_piece")
	var element: Dictionary = BuildData.get_element(&"shalash")
	if not element.is_empty():
		hp = float(element.get("hp", 0.0))
		max_hp = hp
	_build_visual()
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


func repair(actor: Node = null) -> void:
	var cost: Dictionary = BuildData.get_element(&"shalash").get("cost", {})
	var new_hp: float = RepairHelper.try_repair(actor, cost, hp, max_hp)
	if new_hp >= 0.0:
		set_hp(new_hp)
		Events.interact_target_changed.emit(self)


func _collect_mats() -> void:
	_mats.clear()
	if _visual == null:
		return
	for node in _visual.get_children():
		if node is MeshInstance3D:
			var mat: StandardMaterial3D = (node as MeshInstance3D).material_override as StandardMaterial3D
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


func get_save_data() -> Dictionary:
	return {"hp": hp}


func load_save_data(data: Dictionary) -> void:
	if data.has("hp"):
		var hp_raw: Variant = data.get("hp")
		if hp_raw is float or hp_raw is int:
			set_hp(float(hp_raw))


func get_heat_radius() -> float:
	return heat_radius


## Можно ли сейчас поспать: только ночью, дрова шалашу не нужны.
func can_sleep_here() -> bool:
	if WorldClock == null or not WorldClock.is_night():
		return false
	return true


func get_interaction_prompt(actor: Node = null) -> String:
	var cost: Dictionary = BuildData.get_element(&"shalash").get("cost", {})
	var hint: String = RepairHelper.hint(hp, max_hp, cost)
	if can_sleep_here():
		return "ПКМ — спать до утра в шалаше (%s)%s" % [WorldClock.get_time_text(), hint]
	return "Шалаш. Спать в нём можно ночью%s" % hint


func _on_interact(actor: Node) -> void:
	if actor == null or not actor.is_in_group("player"):
		return
	if WorldClock == null:
		return
	if not can_sleep_here():
		Events.action_failed.emit("Ещё рано спать")
		return
	_sleep_until_morning(actor)


## Сон в шалаше: время летит до 7 утра, здоровье и силы восстанавливаются.
func _sleep_until_morning(actor: Node) -> void:
	if WorldClock == null:
		return
	var hours: int = WorldClock.sleep_until_morning()
	if hours <= 0:
		Events.action_failed.emit("Ещё рано спать")
		return
	if actor.get("needs") != null:
		var n = actor.get("needs")
		n.heal(n.max_health)
		n.hunger = clampf(n.hunger - 12.0, 0.0, n.max_hunger)
		n.warmth = clampf(n.max_warmth, 0.0, n.max_warmth)
	if actor.has_method("add_xp"):
		actor.add_xp(&"survival", 6.0)
	Events.player_slept.emit(hours)
	Events.notice.emit("Вы поспали в шалаше %d ч. Здоровье восстановлено." % hours)


func _make_material(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)
	return mat


func _add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = _make_material(color)
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_pole(parent: Node3D, base: Vector3, top: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = (top - base).length()
	mesh.radial_segments = 6
	mesh.rings = 1
	mi.mesh = mesh
	mi.material_override = _make_material(color)
	mi.position = (base + top) * 0.5
	mi.quaternion = Quaternion(Vector3.UP, (top - base).normalized())
	parent.add_child(mi)
	return mi


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	_visual = visual

	var ridge: MeshInstance3D = MeshInstance3D.new()
	var ridge_mesh: CylinderMesh = CylinderMesh.new()
	ridge_mesh.top_radius = 0.07
	ridge_mesh.bottom_radius = 0.07
	ridge_mesh.height = 2.8
	ridge_mesh.radial_segments = 6
	ridge_mesh.rings = 1
	ridge.mesh = ridge_mesh
	ridge.material_override = _make_material(Color("#7A4B22"))
	ridge.position = Vector3(0.0, 2.0, 0.0)
	ridge.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	visual.add_child(ridge)

	var xs: Array = [-1.05, 0.0, 1.05]
	for x in xs:
		for side in [1.0, -1.0]:
			var base: Vector3 = Vector3(float(x), 0.0, 1.15 * float(side))
			var top: Vector3 = Vector3(float(x) * 0.85, 2.0, 0.0)
			_add_pole(visual, base, top, 0.055, Color("#8B5A2B") if float(side) > 0.0 else Color("#7A4B22"))

	var slope: float = atan2(2.0, 1.15)
	var roof_pos: MeshInstance3D = _add_box(visual, Vector3(0.0, 1.025, 0.618), Vector3(2.7, 0.08, 2.31), Color("#5E6B3A"))
	roof_pos.rotation.x = slope
	var roof_neg: MeshInstance3D = _add_box(visual, Vector3(0.0, 1.025, -0.618), Vector3(2.7, 0.08, 2.31), Color("#5E6B3A"))
	roof_neg.rotation.x = -slope

	_add_box(visual, Vector3(0.0, 2.07, 0.0), Vector3(2.8, 0.1, 0.36), Color("#6B6F3A"))
	_add_box(visual, Vector3(0.0, 0.03, 0.0), Vector3(2.1, 0.06, 1.1), Color("#8A7A3D"))

	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(2.7, 0.12, 2.31)
	col.shape = shape
	col.position = Vector3(0.0, 1.0, 0.618)
	col.rotation.x = slope
	add_child(col)

	var col2: CollisionShape3D = CollisionShape3D.new()
	var shape2: BoxShape3D = BoxShape3D.new()
	shape2.size = Vector3(2.7, 0.12, 2.31)
	col2.shape = shape2
	col2.position = Vector3(0.0, 1.0, -0.618)
	col2.rotation.x = -slope
	add_child(col2)
