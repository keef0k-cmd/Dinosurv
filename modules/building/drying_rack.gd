class_name DryingRack
extends Interactable
## Сушилка каменного века — первая станция первой эпохи.
## ПКМ — открывает меню крафта в режиме станции "drying_rack":
##   шкура → высушенная шкура, мясо → сушёное мясо, ягоды → сушёные ягоды,
##   трава → сушёная трава (рецепты dried_*_early в recipes_data.gd).
## Ставится из инвентаря клавишей B, как костёр. Сохраняется автоматически
## (SaveManager сохраняет поставленные объекты по метке origin_dynamic).

@export var station_id: String = "drying_rack"

const BuildData := preload("res://data/build/build_data.gd")
const RepairHelper = preload("res://core/scripts/repair_helper.gd")

var hp: float = 0.0
var max_hp: float = 0.0


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Сушилка"
	super._ready()
	add_to_group("station")
	max_hp = maxf(1.0, BuildData.get_item_hp(&"drying_rack"))
	hp = max_hp
	_build_visual()
	SurfaceTextures.apply_auto(self, 1.4, 0.6)


func get_station_id() -> String:
	return station_id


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
	var recipe: Variant = RecipeDB.get_recipe(&"drying_rack")
	var cost_raw: Variant = recipe.get("inputs", {}) if recipe is Dictionary else {}
	return cost_raw if cost_raw is Dictionary else {}


func get_interaction_prompt(_actor: Node = null) -> String:
	return "ПКМ — сушить: %s%s" % [display_name, RepairHelper.hint(hp, max_hp, _cost())]


func _on_interact(_actor: Node) -> void:
	var menu: Node = get_tree().get_first_node_in_group("crafting_menu")
	if menu == null:
		Events.action_failed.emit("Меню крафта не найдено")
		return
	if menu.has_method("open_at_station"):
		menu.call("open_at_station", station_id, global_position)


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

	# На жердях всегда висит немного добычи — так сушилку видно издалека.
	_add_box(visual, Vector3(-0.3, 1.08, 0.0), Vector3(0.65, 0.7, 0.05), Color("#C49A6C"))
	_add_box(visual, Vector3(0.42, 1.12, 0.0), Vector3(0.3, 0.4, 0.08), Color("#9E3B2E"))
	_add_box(visual, Vector3(0.68, 1.18, 0.0), Vector3(0.22, 0.3, 0.12), Color("#6B9C42"))

	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(1.9, 1.3, 0.9)
	col.shape = shape
	col.position = Vector3(0.0, 0.65, 0.0)
	add_child(col)


func get_save_data() -> Dictionary:
	return {"station": station_id, "hp": hp}


func load_save_data(data: Dictionary) -> void:
	if data.has("station"):
		station_id = String(data["station"])
	if data.has("hp") and (data["hp"] is float or data["hp"] is int):
		set_hp(float(data["hp"]))
