class_name Torch
extends Interactable
## Факел — переносной источник света. Горит burn_time секунд, потом гаснет.
## Не взаимодействует (ПКМ не нужна): ставится клавишей B и просто светит.
## Сохраняется автоматически вместе с остальным миром.

@export var burn_time: float = 600.0
@export var light_energy: float = 1.8
@export var light_range: float = 7.0

const BuildData := preload("res://data/build/build_data.gd")
const RepairHelper = preload("res://core/scripts/repair_helper.gd")

var lit: bool = true
var time_left: float = 600.0
var hp: float = 0.0
var max_hp: float = 0.0

var _flame: MeshInstance3D = null
var _light: OmniLight3D = null
var _flame_mat: StandardMaterial3D = null
var _model_height: float = 0.0


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Факел"
	super._ready()
	add_to_group("torch")
	time_left = burn_time
	max_hp = maxf(1.0, BuildData.get_item_hp(&"torch"))
	hp = max_hp
	_build_visual()
	_update_visual()


func _process(delta: float) -> void:
	if not lit:
		return
	time_left = maxf(0.0, time_left - delta)
	if time_left <= 0.0:
		lit = false
		_update_visual()


func can_interact() -> bool:
	return is_alive() and hp < max_hp - 0.01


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
		if can_interact():
			Events.interact_target_changed.emit(self)


func get_interaction_prompt(_actor: Node = null) -> String:
	if hp >= max_hp - 0.01:
		return ""
	return "Факел · R — починить (%s)" % RepairHelper.cost_text(RepairHelper.step_cost(_cost(), hp, max_hp))


func _cost() -> Dictionary:
	var recipe: Variant = RecipeDB.get_recipe(&"torch")
	var cost_raw: Variant = recipe.get("inputs", {}) if recipe is Dictionary else {}
	return cost_raw if cost_raw is Dictionary else {}


func is_lit() -> bool:
	return lit


func _update_visual() -> void:
	if _flame != null:
		_flame.visible = lit
	if _light != null:
		_light.light_energy = light_energy if lit else 0.0
	if _flame_mat != null:
		_flame_mat.emission_energy_multiplier = 2.2 if lit else 0.0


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
	var file: String = "torch.glb"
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
	var k: float = 1.1 / maxf(box.size.y, 0.001)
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
		# Шест.
		var post: MeshInstance3D = MeshInstance3D.new()
		var post_mesh: CylinderMesh = CylinderMesh.new()
		post_mesh.top_radius = 0.05
		post_mesh.bottom_radius = 0.07
		post_mesh.height = 1.3
		post_mesh.radial_segments = 6
		post_mesh.rings = 1
		post.mesh = post_mesh
		post.material_override = _make_material(Color("#7A4B22"))
		post.position = Vector3(0.0, 0.65, 0.0)
		visual.add_child(post)

		# Обмотка.
		var wrap: MeshInstance3D = MeshInstance3D.new()
		var wrap_mesh: CylinderMesh = CylinderMesh.new()
		wrap_mesh.top_radius = 0.09
		wrap_mesh.bottom_radius = 0.08
		wrap_mesh.height = 0.22
		wrap_mesh.radial_segments = 8
		wrap_mesh.rings = 1
		wrap.mesh = wrap_mesh
		wrap.material_override = _make_material(Color("#4C7A3E"))
		wrap.position = Vector3(0.0, 1.32, 0.0)
		visual.add_child(wrap)

	# Пламя.
	_flame = MeshInstance3D.new()
	var flame_mesh: CylinderMesh = CylinderMesh.new()
	flame_mesh.top_radius = 0.0
	flame_mesh.bottom_radius = 0.15
	flame_mesh.height = 0.42
	flame_mesh.radial_segments = 8
	flame_mesh.rings = 1
	_flame.mesh = flame_mesh
	_flame_mat = StandardMaterial3D.new()
	_flame_mat.albedo_color = Color("#FFB055")
	_flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flame_mat.emission_enabled = true
	_flame_mat.emission = Color("#FF8A2A")
	SurfaceTextures.make_matte(_flame_mat)
	_flame_mat.emission_energy_multiplier = 2.2
	_flame.material_override = _flame_mat
	var top_y: float = 1.62 if _model_height <= 0.0 else _model_height + 0.12
	_flame.position = Vector3(0.0, top_y, 0.0)
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.add_child(_flame)

	# Свет.
	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, top_y + 0.03, 0.0)
	_light.light_color = Color("#FFB46A")
	_light.light_energy = light_energy
	_light.omni_range = light_range
	_light.omni_attenuation = 1.6
	_light.shadow_enabled = false
	visual.add_child(_light)

	# Маленькая коллизия, чтобы факел был физическим объектом.
	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = 0.12
	shape.height = 1.3
	col.shape = shape
	col.position = Vector3(0.0, 0.65, 0.0)
	add_child(col)


func get_save_data() -> Dictionary:
	return {"lit": lit, "time_left": time_left, "hp": hp}


func load_save_data(data: Dictionary) -> void:
	lit = bool(data.get("lit", true))
	time_left = float(data.get("time_left", burn_time))
	if data.has("hp") and (data["hp"] is float or data["hp"] is int):
		set_hp(float(data["hp"]))
	_update_visual()
