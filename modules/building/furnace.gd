class_name Furnace
extends Interactable
## Печь — станция "furnace".
## ПКМ рядом — меню крафта в режиме станции (плавка руды, железные инструменты).
## Ставится из инвентаря клавишей B, сохраняется автоматически.

const Smelting = preload("res://modules/building/smelting.gd")

@export var station_id: String = "furnace"
@export var glow_energy_idle: float = 0.9
@export var glow_energy_work: float = 2.2

var _smelt = Smelting.new()
var _glow: MeshInstance3D = null
var _glow_mat: StandardMaterial3D = null
var _light: OmniLight3D = null
var _pulse: float = 0.0


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = "Печь"
	super._ready()
	add_to_group("station")
	_build_visual()
	SurfaceTextures.apply_auto(self, 1.4, 0.6)


func _process(delta: float) -> void:
	for rid in _smelt.tick(delta):
		_deliver(rid)
	if _light == null:
		return
	if _is_station_menu_open():
		_pulse += delta * 6.0
		var e: float = glow_energy_work + sin(_pulse) * 0.45
		_light.light_energy = e
		if _glow_mat != null:
			_glow_mat.emission_energy_multiplier = e
	else:
		_light.light_energy = glow_energy_idle
		if _glow_mat != null:
			_glow_mat.emission_energy_multiplier = glow_energy_idle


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
		menu.call("open_at_station", station_id, global_position, self)


func enqueue_smelt(recipe_id: StringName, inventory, skills) -> String:
	var rec: Dictionary = RecipeDB.get_recipe(recipe_id)
	if rec.is_empty():
		return "Рецепт не найден"
	if RecipeDB.normalize_station(str(rec.get("station", ""))) != "furnace":
		return "Не та станция"
	var reason: String = RecipeDB.get_block_reason(recipe_id, inventory, skills, "furnace")
	if reason != "":
		return reason
	if _smelt.fuel <= 0.0 and (inventory == null or not inventory.has_item(&"wood", 1)):
		return "Нужно топливо: дерево"
	var inputs: Dictionary = rec.get("inputs", {})
	if inventory != null:
		for k in inputs.keys():
			inventory.remove_item(StringName(str(k)), int(inputs[k]))
	var need_fuel: float = float(_smelt.duration_for(recipe_id))
	for qid in _smelt.queue:
		need_fuel += float(_smelt.duration_for(qid))
	while _smelt.fuel < need_fuel + 1.0 and inventory != null and inventory.has_item(&"wood", 1) and _smelt.fuel < _smelt.fuel_max:
		inventory.remove_item(&"wood", 1)
		_smelt.add_fuel_seconds(Smelting.FUEL_PER_WOOD)
	if _smelt.fuel <= 0.0:
		if inventory != null:
			for k in inputs.keys():
				inventory.add_item(StringName(str(k)), int(inputs[k]))
		return "Нужно топливо: дерево"
	_smelt.enqueue(recipe_id)
	Events.notice.emit("В печь: %s" % str(rec.get("name", str(recipe_id))))
	return ""


func _deliver(recipe_id: StringName) -> void:
	var rec: Dictionary = RecipeDB.get_recipe(recipe_id)
	var out: Dictionary = rec.get("output", {})
	var item_id: StringName = StringName(str(out.get("item", "")))
	var cnt: int = int(out.get("count", 1))
	if item_id == &"":
		return
	var player = get_tree().get_first_node_in_group("player")
	var inv = player.get("inventory") if player != null else null
	if inv == null:
		Events.notice.emit("Готово, но некому отдать: %s" % str(rec.get("name", str(recipe_id))))
		_smelt.queue.push_front(recipe_id)
		return
	inv.add_item(item_id, cnt)
	Events.recipe_crafted.emit(recipe_id, cnt)
	Events.notice.emit("Готово: %s" % str(rec.get("name", str(recipe_id))))


func _is_station_menu_open() -> bool:
	var menu: Node = get_tree().get_first_node_in_group("crafting_menu")
	if menu == null:
		return false
	if not menu.has_method("is_open_at"):
		return false
	return bool(menu.call("is_open_at", station_id))


# ---------------------------------------------------------------- Модель

func _make_material(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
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


func _add_cylinder(parent: Node3D, pos: Vector3, radius_bottom: float, radius_top: float, height: float, color: Color, segments: int = 8) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius_top
	mesh.bottom_radius = radius_bottom
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	mi.mesh = mesh
	mi.material_override = _make_material(color)
	mi.position = pos
	parent.add_child(mi)
	return mi


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)

	var stone: Color = Color("#8A8F97")
	var stone_dark: Color = Color("#6E737A")
	var iron: Color = Color("#9AA3AD")

	# Основание.
	_add_box(visual, Vector3(0.0, 0.15, 0.0), Vector3(1.9, 0.3, 1.7), stone_dark)

	# Корпус.
	_add_box(visual, Vector3(0.0, 0.95, 0.0), Vector3(1.7, 1.3, 1.5), stone)

	# Кладка (декоративные полосы).
	_add_box(visual, Vector3(0.0, 0.62, 0.0), Vector3(1.74, 0.10, 1.54), stone_dark)
	_add_box(visual, Vector3(0.0, 1.28, 0.0), Vector3(1.74, 0.10, 1.54), stone_dark)

	# Топка — тёмный проём с раскалённым свечением.
	_add_box(visual, Vector3(0.0, 0.85, 0.76), Vector3(0.9, 0.7, 0.12), Color("#2A2320"))

	_glow = MeshInstance3D.new()
	var glow_mesh: BoxMesh = BoxMesh.new()
	glow_mesh.size = Vector3(0.72, 0.52, 0.06)
	_glow.mesh = glow_mesh
	_glow_mat = StandardMaterial3D.new()
	_glow_mat.albedo_color = Color("#FF8A3C")
	_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_glow_mat.emission_enabled = true
	_glow_mat.emission = Color("#FF6A1A")
	SurfaceTextures.make_matte(_glow_mat)
	_glow_mat.emission_energy_multiplier = glow_energy_idle
	_glow.material_override = _glow_mat
	_glow.position = Vector3(0.0, 0.85, 0.83)
	_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.add_child(_glow)

	# Дверца-решётка.
	for i in range(3):
		_add_box(visual, Vector3(0.0, 0.68 + float(i) * 0.17, 0.86), Vector3(0.86, 0.04, 0.04), iron)

	# Труба.
	_add_cylinder(visual, Vector3(0.45, 2.05, -0.35), 0.28, 0.22, 1.2, stone_dark, 10)
	_add_cylinder(visual, Vector3(0.45, 2.7, -0.35), 0.32, 0.32, 0.16, stone, 10)

	# Навес над топкой.
	_add_box(visual, Vector3(0.0, 1.72, 0.45), Vector3(1.9, 0.14, 0.9), stone_dark)

	# Свет из топки.
	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, 0.9, 1.05)
	_light.light_color = Color("#FF9A4A")
	_light.light_energy = glow_energy_idle
	_light.omni_range = 6.0
	_light.omni_attenuation = 1.5
	_light.shadow_enabled = false
	visual.add_child(_light)

	# Коллизия.
	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(2.0, 2.0, 1.8)
	col.shape = shape
	col.position = Vector3(0.0, 1.0, 0.0)
	add_child(col)


func get_save_data() -> Dictionary:
	return {"station": station_id, "smelt": _smelt.get_save_data()}


func load_save_data(data: Dictionary) -> void:
	if data.has("station"):
		station_id = String(data["station"])
	if data.get("smelt") is Dictionary:
		_smelt.load_save_data(data["smelt"])
