class_name Chest
extends Interactable
## Сундук — контейнер для хранения на 18 слотов.
## ПКМ рядом — открывает окно склада (storage_panel).
## Крышка плавно поднимается, пока окно открыто именно для этого сундука.
## Содержимое и состояние сохраняются автоматически через get_save_data().

@export var capacity: int = 18

const BuildData := preload("res://data/build/build_data.gd")
const RepairHelper = preload("res://core/scripts/repair_helper.gd")

var storage: InventoryComponent = null
var hp: float = 0.0
var max_hp: float = 0.0

var _lid_pivot: Node3D = null
var _lid_angle: float = 0.0


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Сундук"
	super._ready()
	add_to_group("chest")

	storage = InventoryComponent.new()
	storage.name = "StorageInventory"
	storage.capacity = capacity
	add_child(storage)

	max_hp = maxf(1.0, BuildData.get_item_hp(&"chest"))
	hp = max_hp
	_build_visual()
	SurfaceTextures.apply_auto(self, 1.4, 0.6)


func _process(delta: float) -> void:
	if _lid_pivot == null:
		return
	var target_angle: float = -1.25 if is_storage_open() else 0.0
	_lid_angle = lerp_angle(_lid_angle, target_angle, clampf(delta * 8.0, 0.0, 1.0))
	_lid_pivot.rotation.x = _lid_angle


func is_storage_open() -> bool:
	var panel: Node = get_tree().get_first_node_in_group("storage_panel")
	if panel == null:
		return false
	if not panel.has_method("is_open_for"):
		return false
	return bool(panel.call("is_open_for", self))


func get_storage() -> InventoryComponent:
	return storage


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
	var recipe: Variant = RecipeDB.get_recipe(&"chest")
	var cost_raw: Variant = recipe.get("inputs", {}) if recipe is Dictionary else {}
	return cost_raw if cost_raw is Dictionary else {}


func get_interaction_prompt(_actor: Node = null) -> String:
	var used: int = 0
	if storage != null:
		used = storage.get_slots().size()
	return "ПКМ — открыть: %s (%d/%d)%s" % [display_name, used, capacity, RepairHelper.hint(hp, max_hp, _cost())]


func _on_interact(_actor: Node) -> void:
	var panel: Node = get_tree().get_first_node_in_group("storage_panel")
	if panel == null:
		Events.action_failed.emit("Окно склада не найдено")
		return
	if panel.has_method("open_for"):
		panel.call("open_for", self)


# ---------------------------------------------------------------- Модель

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


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)

	var wood: Color = Color("#8B5A2B")
	var wood_dark: Color = Color("#6B4423")
	var metal: Color = Color("#B8A24C")

	# Корпус.
	_add_box(visual, Vector3(0.0, 0.36, 0.0), Vector3(1.4, 0.72, 0.9), wood)

	# Дно-полозья.
	_add_box(visual, Vector3(0.0, 0.04, 0.0), Vector3(1.5, 0.08, 1.0), wood_dark)

	# Металлические полосы по бокам.
	_add_box(visual, Vector3(-0.45, 0.36, 0.0), Vector3(0.08, 0.76, 0.94), metal)
	_add_box(visual, Vector3(0.45, 0.36, 0.0), Vector3(0.08, 0.76, 0.94), metal)

	# Петли крышки — узел вращения на задней верхней кромке.
	_lid_pivot = Node3D.new()
	_lid_pivot.name = "LidPivot"
	_lid_pivot.position = Vector3(0.0, 0.72, -0.45)
	visual.add_child(_lid_pivot)

	# Крышка (смещена вперёд от оси вращения).
	_add_box(_lid_pivot, Vector3(0.0, 0.11, 0.45), Vector3(1.42, 0.22, 0.92), wood_dark)
	_add_box(_lid_pivot, Vector3(-0.45, 0.13, 0.45), Vector3(0.08, 0.24, 0.94), metal)
	_add_box(_lid_pivot, Vector3(0.45, 0.13, 0.45), Vector3(0.08, 0.24, 0.94), metal)

	# Замок спереди.
	_add_box(visual, Vector3(0.0, 0.62, 0.47), Vector3(0.18, 0.20, 0.06), metal)

	# Коллизия.
	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(1.5, 0.95, 1.0)
	col.shape = shape
	col.position = Vector3(0.0, 0.48, 0.0)
	add_child(col)


func get_save_data() -> Dictionary:
	var storage_data: Dictionary = {}
	if storage != null:
		storage_data = storage.get_save_data()
	return {"capacity": capacity, "storage": storage_data, "hp": hp}


func load_save_data(data: Dictionary) -> void:
	if data.has("capacity"):
		capacity = int(data["capacity"])
		if storage != null:
			storage.capacity = capacity
	var storage_data: Variant = data.get("storage", {})
	if typeof(storage_data) == TYPE_DICTIONARY and storage != null:
		storage.load_save_data(storage_data)
	if data.has("hp") and (data["hp"] is float or data["hp"] is int):
		set_hp(float(data["hp"]))
