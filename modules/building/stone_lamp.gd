class_name StoneLamp
extends Interactable
## Каменная лампа — первый переносной свет каменного века.
## Модель — stone_lamp.glb (запасной вариант — примитивы: каменная чаша, жир и фитиль из травы).
## ПКМ — зажечь или погасить. Горит fuel_time секунд (жир), светит дальше факела.
## Сохраняется автоматически (saveable, origin_dynamic).

@export var burn_time: float = 900.0
@export var light_energy: float = 1.6
@export var light_range: float = 6.0

const BuildData := preload("res://data/build/build_data.gd")
const RepairHelper = preload("res://core/scripts/repair_helper.gd")

var lit: bool = true
var fuel_left: float = 900.0
var hp: float = 0.0
var max_hp: float = 0.0

var _flame: MeshInstance3D = null
var _light: OmniLight3D = null
var _flame_mat: StandardMaterial3D = null
var _model_height: float = 0.0


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Каменная лампа"
	super._ready()
	add_to_group("lamp")
	fuel_left = burn_time
	max_hp = maxf(1.0, BuildData.get_item_hp(&"stone_lamp"))
	hp = max_hp
	_build_visual()
	_update_visual()


func _process(delta: float) -> void:
	if not lit:
		return
	fuel_left = maxf(0.0, fuel_left - delta)
	if fuel_left <= 0.0:
		lit = false
		_update_visual()
		Events.notice.emit("Каменная лампа погасла — нужен жир")


func can_interact() -> bool:
	return is_alive()


func take_damage(amount: float, _source: Node = null) -> void:
	if hp <= 0.0:
		return
	hp = maxf(0.0, hp - amount)
	if hp <= 0.0:
		_break()


func is_alive() -> bool:
	return hp > 0.0


func get_hp() -> float:
	return hp


func set_hp(value: float) -> void:
	hp = clampf(value, 0.0, max_hp)


func _break() -> void:
	var manager: Node = get_tree().get_first_node_in_group("build_manager") if is_inside_tree() else null
	if manager != null and is_instance_valid(manager) and manager.has_method("destroy_piece"):
		manager.call("destroy_piece", self)
		return
	Events.building_removed.emit(self)
	queue_free()


func repair(actor: Node = null) -> void:
	var cost: Dictionary = _cost()
	var new_hp: float = RepairHelper.try_repair(actor, cost, hp, max_hp)
	if new_hp >= 0.0:
		set_hp(new_hp)
		Events.interact_target_changed.emit(self)


func _cost() -> Dictionary:
	var recipe: Variant = RecipeDB.get_recipe(&"stone_lamp")
	var cost_raw: Variant = recipe.get("inputs", {}) if recipe is Dictionary else {}
	return cost_raw if cost_raw is Dictionary else {}


func get_interaction_prompt(_actor: Node = null) -> String:
	var hint: String = RepairHelper.hint(hp, max_hp, _cost())
	if lit:
		return "ПКМ — погасить лампу (осталось %d с)%s" % [int(ceil(fuel_left)), hint]
	if _has_fat(_actor):
		return "ПКМ — заправить и зажечь лампу (жир есть)%s" % hint
	return "Нужен жир, чтобы зажечь лампу%s" % hint


func _has_fat(actor: Node) -> bool:
	if actor == null:
		return false
	var inv: Variant = actor.get("inventory")
	if inv == null:
		return false
	return int(inv.get_count(&"fat")) > 0


func _on_interact(actor: Node) -> void:
	if lit:
		lit = false
		_update_visual()
		Events.notice.emit("Лампа погашена")
		return
	if not _has_fat(actor):
		Events.action_failed.emit("Нужен жир для лампы (топлёный жир с охоты)")
		return
	var inv: Variant = actor.get("inventory")
	if inv != null and int(inv.get_count(&"fat")) > 0:
		inv.remove_item(&"fat", 1)
	lit = true
	fuel_left = burn_time
	_update_visual()
	Events.notice.emit("Лампа заправлена и зажжена")


func is_lit() -> bool:
	return lit


func _update_visual() -> void:
	if _flame != null:
		_flame.visible = lit
	if _light != null:
		_light.light_energy = light_energy if lit else 0.0
	if _flame_mat != null:
		_flame_mat.emission_energy_multiplier = 2.0 if lit else 0.0


func _make_material(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)
	return mat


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
	var file: String = "stone_lamp.glb"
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
	var k: float = 1.2 / maxf(box.size.y, 0.001)
	var center: Vector3 = box.position + box.size * 0.5
	var holder: Node3D = Node3D.new()
	holder.name = "Model"
	holder.scale = Vector3.ONE * k
	holder.position = Vector3(-center.x * k, -box.position.y * k, -center.z * k)
	holder.set_meta("model_source", file)
	holder.add_child(model)
	visual.add_child(holder)
	_model_height = box.size.y * k
	return true


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)

	if not _add_model(visual):
		# Каменная чаша: круг из камней и дно.
		var stone: Color = Color("#8B8F94")
		var stone_dark: Color = Color("#6E737A")
		for i in range(8):
			var ang: float = TAU * float(i) / 8.0
			var block: MeshInstance3D = MeshInstance3D.new()
			var mesh: BoxMesh = BoxMesh.new()
			mesh.size = Vector3(0.2, 0.22, 0.14)
			block.mesh = mesh
			block.material_override = _make_material(stone if i % 2 == 0 else stone_dark)
			block.position = Vector3(cos(ang) * 0.2, 0.11 + 0.05 * float(i % 2), sin(ang) * 0.2)
			block.rotation.y = -ang
			visual.add_child(block)
		var base: MeshInstance3D = MeshInstance3D.new()
		var base_mesh: CylinderMesh = CylinderMesh.new()
		base_mesh.top_radius = 0.2
		base_mesh.bottom_radius = 0.24
		base_mesh.height = 0.1
		base_mesh.radial_segments = 10
		base.mesh = base_mesh
		base.material_override = _make_material(stone_dark)
		base.position = Vector3(0.0, 0.05, 0.0)
		visual.add_child(base)

		# Жир в чаше.
		var fat: MeshInstance3D = MeshInstance3D.new()
		var fat_mesh: CylinderMesh = CylinderMesh.new()
		fat_mesh.top_radius = 0.16
		fat_mesh.bottom_radius = 0.16
		fat_mesh.height = 0.04
		fat_mesh.radial_segments = 10
		fat.mesh = fat_mesh
		fat.material_override = _make_material(Color("#D9B96A"))
		fat.position = Vector3(0.0, 0.22, 0.0)
		visual.add_child(fat)

		# Фитиль.
		var wick: MeshInstance3D = MeshInstance3D.new()
		var wick_mesh: CylinderMesh = CylinderMesh.new()
		wick_mesh.top_radius = 0.012
		wick_mesh.bottom_radius = 0.02
		wick_mesh.height = 0.12
		wick_mesh.radial_segments = 5
		wick.mesh = wick_mesh
		wick.material_override = _make_material(Color("#4A3A28"))
		wick.position = Vector3(0.0, 0.29, 0.0)
		visual.add_child(wick)

	# Пламя.
	var flame_y: float = 0.42 if _model_height <= 0.0 else _model_height + 0.08
	_flame = MeshInstance3D.new()
	var flame_mesh: CylinderMesh = CylinderMesh.new()
	flame_mesh.top_radius = 0.0
	flame_mesh.bottom_radius = 0.06
	flame_mesh.height = 0.2
	flame_mesh.radial_segments = 7
	_flame.mesh = flame_mesh
	_flame_mat = StandardMaterial3D.new()
	_flame_mat.albedo_color = Color("#FFC066")
	_flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flame_mat.emission_enabled = true
	_flame_mat.emission = Color("#FF9A3C")
	SurfaceTextures.make_matte(_flame_mat)
	_flame_mat.emission_energy_multiplier = 2.0
	_flame.material_override = _flame_mat
	_flame.position = Vector3(0.0, flame_y, 0.0)
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.add_child(_flame)

	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, flame_y + 0.08, 0.0)
	_light.light_color = Color("#FFB86A")
	_light.light_energy = light_energy
	_light.omni_range = light_range
	_light.omni_attenuation = 1.6
	_light.shadow_enabled = false
	visual.add_child(_light)

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = 0.26
	shape.height = 0.3
	col.shape = shape
	col.position = Vector3(0.0, 0.15, 0.0)
	add_child(col)


func get_save_data() -> Dictionary:
	return {"lit": lit, "fuel_left": fuel_left, "hp": hp}


func load_save_data(data: Dictionary) -> void:
	lit = bool(data.get("lit", true))
	fuel_left = float(data.get("fuel_left", burn_time))
	if data.has("hp") and (data["hp"] is float or data["hp"] is int):
		set_hp(float(data["hp"]))
	_update_visual()
