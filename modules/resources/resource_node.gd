class_name ResourceNode
extends Interactable
## Узел добычи: дерево, камень, палочки, лиана, руда.
##
## Геометрию и коллизию строит сам, если в сцене нет детей Visual и CollisionShape3D.
## ПКМ — добыть (можно удерживать). Если задан required_tool_class, нужен инструмент
## не ниже required_tool_tier; каждый удар тратит его прочность.
## Навык даёт дополнительную добычу, а tool_save_chance иногда спасает инструмент от износа.
## Когда запас кончился — объект сжимается и ждёт respawn_time секунд, потом восстанавливается.

@export_group("Ресурс")
@export var resource_id: StringName = &"sticks"
@export var amount: int = 5
## 0 — взять из amount при старте. Это «полный» запас, до которого идёт возрождение.
@export var max_amount: int = 0
@export var respawn_time: float = 120.0
@export var depleted_scale: float = 0.35

@export_group("Требования")
@export var required_tool_class: StringName = &""
@export var required_tool_tier: int = 1
@export var tool_durability_cost: int = 1
@export var action_verb: String = "собрать"

@export_group("Опыт")
@export var xp_skill: StringName = &"gathering"
@export var xp_amount: float = 1.0

@export_group("Дополнительный ресурс")
@export var bonus_resource_id: StringName = &""
@export var bonus_amount: int = 1
@export var bonus_chance: float = 0.0

var visual: Node3D = null
var collision_shape: CollisionShape3D = null

var _base_scale: Vector3 = Vector3.ONE
var _respawn_timer: float = 0.0
var _depleted: bool = false


func _ready() -> void:
	super._ready()
	add_to_group("resource_node")

	if max_amount <= 0:
		max_amount = maxi(1, amount)

	# Лиана сама даёт ягоды — чтобы не заполнять поля вручную у каждого куста.
	if resource_id == &"vine" and bonus_resource_id == &"":
		bonus_resource_id = &"berry"
		bonus_amount = 1
		bonus_chance = 0.6

	if display_name == "Объект" or display_name == "":
		display_name = ItemDB.get_item_name(resource_id)

	_ensure_visual()
	_ensure_collision()
	_apply_surface_textures()
	_base_scale = visual.scale if visual != null else Vector3.ONE

	if amount <= 0:
		_depleted = true
		_respawn_timer = maxf(0.0, respawn_time)
	_apply_depleted_visual(false)


func _process(delta: float) -> void:
	if not _depleted or respawn_time <= 0.0:
		return
	_respawn_timer -= delta
	if _respawn_timer <= 0.0:
		_respawn()


# ---------------------------------------------------------------- Взаимодействие

func can_interact() -> bool:
	return not _depleted


func is_depleted() -> bool:
	return _depleted


func get_interaction_prompt(actor: Node = null) -> String:
	if _depleted:
		return ""
	if not _tool_ok(actor):
		return "Нужен инструмент: %s (уровень %d) — %s" % [
			ItemDB.get_tool_class_name(required_tool_class),
			required_tool_tier,
			display_name,
		]
	return "ПКМ — %s: %s (%d)" % [action_verb, display_name, amount]


func _on_interact(actor: Node) -> void:
	if actor == null or _depleted:
		return

	if not _tool_ok(actor):
		Events.action_failed.emit("Нужен инструмент: %s" % ItemDB.get_tool_class_name(required_tool_class))
		return

	var inv: Variant = actor.get("inventory")
	if inv == null:
		Events.action_failed.emit("Некуда положить добычу")
		return

	# Основная добыча: 1 шт. плюс бонус навыка (иногда на единицу больше).
	var yield_count: int = 1 + _skill_bonus_units(actor)
	var gained: int = _give(inv, resource_id, yield_count)
	if gained <= 0:
		Events.action_failed.emit("Инвентарь полон")
		return
	# Каменный век: первый раз, когда игрок берёт ресурс в руки, — короткая подсказка.
	if actor.is_in_group("player") and actor.has_method("get_modifier_total"):
		var seen_key: String = "tips_" + String(resource_id)
		if not actor.has_meta(seen_key):
			actor.set_meta(seen_key, true)
			Events.notice.emit(_first_gather_tip(String(resource_id)))
	Events.resource_gathered.emit(resource_id, gained, actor)

	# Дополнительный ресурс по шансу (ягоды с лианы). Сообщение — только для игрока:
	# жители тоже собирают лианы, но их находки игроку не интересны.
	if bonus_resource_id != &"" and bonus_chance > 0.0 and randf() < bonus_chance:
		var bonus_gained: int = _give(inv, bonus_resource_id, bonus_amount)
		if bonus_gained > 0 and actor != null and actor.is_in_group("player"):
			Events.notice.emit("Дополнительно: %s ×%d" % [
				ItemDB.get_item_name(bonus_resource_id),
				bonus_gained,
			])

	# Износ инструмента. Навык иногда полностью его компенсирует.
	if required_tool_class != &"" and not _tool_saved(actor):
		actor.use_tool(required_tool_class, required_tool_tier, tool_durability_cost)

	if xp_amount > 0.0 and xp_skill != &"" and actor.has_method("add_xp"):
		actor.add_xp(xp_skill, xp_amount)

	amount = maxi(0, amount - 1)
	if amount <= 0:
		_deplete()
	else:
		_punch_visual()


## Короткая подсказка каменного века при первой добыче ресурса.
## Сбрасывается при новой игре (метка живёт на игроке).
func _first_gather_tip(rid: String) -> String:
	match rid:
		"sticks":
			return "Палочки собраны. Из них сварите верёвку и сделайте первые инструменты (Tab → Крафт)"
		"small_stone":
			return "Малые камни — основа костра. Соберите побольше: камень нужен и для топора"
		"flint":
			return "Кремень! Серые камни с сизым отливом: из них делают скребки, топоры и наконечники"
		"herb":
			return "Травы пригодятся для отвара и фитиля в лампе"
		"vine":
			return "Из лианы вьют верёвку (рецепт «Верёвка» в Крафте)"
		"berry":
			return "Ягоды утоляют голод и жажду. Пригодятся для сушки и угощения Уру"
		"wood":
			return "Древесина! Это топливо для костра и материал для построек"
		"stone":
			return "Камень идёт на печь, снасти и постройки"
	return ""


func _tool_ok(actor: Node) -> bool:
	if required_tool_class == &"":
		return true
	if actor == null or not actor.has_method("has_tool"):
		return false
	return bool(actor.has_tool(required_tool_class, required_tool_tier))


func _tool_saved(actor: Node) -> bool:
	if actor == null or not actor.has_method("get_modifier_total"):
		return false
	var chance: float = float(actor.get_modifier_total("tool_save_chance"))
	return chance > 0.0 and randf() < chance


## Суммарный бонус навыка под текущий тип добычи.
func _skill_bonus_total(actor: Node) -> float:
	if actor == null or not actor.has_method("get_modifier_total"):
		return 0.0
	var key: String = "gather_bonus"
	match String(xp_skill):
		"woodcutting":
			key = "wood_yield_bonus"
		"mining":
			key = "ore_yield_bonus"
		"gathering":
			key = "gather_bonus"
	return maxf(0.0, float(actor.get_modifier_total(key)))


## Целые единицы бонуса, а дробный остаток — как шанс на ещё одну.
func _skill_bonus_units(actor: Node) -> int:
	var total: float = _skill_bonus_total(actor)
	var units: int = int(floor(total))
	if randf() < (total - float(units)):
		units += 1
	return units


## Кладёт предметы и возвращает, сколько реально поместилось.
func _give(inv: Variant, id: StringName, count: int) -> int:
	if inv == null or count <= 0 or id == &"":
		return 0
	var before: int = int(inv.get_count(id))
	inv.add_item(id, count)
	return int(inv.get_count(id)) - before


# ---------------------------------------------------------------- Истощение и возрождение

func _deplete() -> void:
	_depleted = true
	amount = 0
	_respawn_timer = maxf(0.0, respawn_time)
	_apply_depleted_visual(true)


func _respawn() -> void:
	_depleted = false
	_respawn_timer = 0.0
	amount = maxi(1, max_amount)
	_apply_depleted_visual(true)


func _apply_depleted_visual(animated: bool) -> void:
	if visual != null:
		var target: Vector3 = _base_scale * (depleted_scale if _depleted else 1.0)
		if animated and is_inside_tree():
			var tw: Tween = create_tween()
			tw.tween_property(visual, "scale", target, 0.2)
		else:
			visual.scale = target
	if collision_shape != null:
		collision_shape.set_deferred("disabled", _depleted)


func _punch_visual() -> void:
	if visual == null or not is_inside_tree():
		return
	var tw: Tween = create_tween()
	tw.tween_property(visual, "scale", _base_scale * 0.9, 0.06)
	tw.tween_property(visual, "scale", _base_scale, 0.12)


# ---------------------------------------------------------------- Текстуры

## Вешает готовые текстуры (см. SurfaceTextures) на модель ресурса:
## дерево — кора на стволе, камень и малые камни — камень. Если текстуры нет,
## остаётся обычный цвет. Текстуры подбираются по resource_id.
func _apply_surface_textures() -> void:
	if visual == null:
		return
	match String(resource_id):
		"wood":
			_texture_meshes(visual, "bark", 2.0, 1.6, 0.9, "Trunk")
		"stone":
			_texture_meshes(visual, "stone", 2.0, 2.0, 0.8)
		"small_stone":
			_texture_meshes(visual, "stone", 1.2, 1.2, 0.8)
		"iron_ore":
			# Первые 4 шарика — каменный валун, остальные — оранжевые прожилки руды.
			var count: int = 0
			for child in visual.get_children():
				if not (child is MeshInstance3D):
					continue
				count += 1
				if count > 4:
					break
				_texture_mesh(child as MeshInstance3D, "stone", 2.0, 2.0, 0.8)
		"flint":
			_texture_meshes(visual, "stone", 1.2, 1.2, 0.9)


func _texture_meshes(visual_root: Node, key: String, tile_u: float, tile_v: float, normal_strength: float, only_name_prefix: String = "") -> void:
	for child in visual_root.get_children():
		if not (child is MeshInstance3D):
			continue
		if only_name_prefix != "" and not String(child.name).begins_with(only_name_prefix):
			continue
		_texture_mesh(child as MeshInstance3D, key, tile_u, tile_v, normal_strength)


func _texture_mesh(mi: MeshInstance3D, key: String, tile_u: float, tile_v: float, normal_strength: float) -> void:
	if mi == null or mi.mesh == null:
		return
	# Материал может лежать в material_override (модели из кода) или в mesh (сцены).
	var source: Material = mi.material_override
	if source == null:
		source = mi.mesh.surface_get_material(0)
	if source == null or not (source is StandardMaterial3D):
		return
	var mat: StandardMaterial3D = source.duplicate() as StandardMaterial3D
	if mat == null:
		return
	if not SurfaceTextures.apply_to_material(mat, key, tile_u, tile_v, normal_strength):
		return
	mi.material_override = mat


# ---------------------------------------------------------------- Модель

func _ensure_visual() -> void:
	visual = get_node_or_null("Visual") as Node3D
	if visual != null:
		return
	_build_default_visual()


func _ensure_collision() -> void:
	collision_shape = get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collision_shape != null:
		return
	_build_default_collision()


func _build_default_visual() -> void:
	visual = Node3D.new()
	visual.name = "Visual"
	add_child(visual)

	match String(resource_id):
		"sticks":
			_add_cylinder(Vector3(-0.12, 0.06, 0.0), 0.04, 0.05, 0.9, Color("#8A6238"), Vector3(0.0, 20.0, 82.0))
			_add_cylinder(Vector3(0.15, 0.05, 0.08), 0.035, 0.045, 0.8, Color("#7A5530"), Vector3(0.0, -35.0, 74.0))
			_add_cylinder(Vector3(0.0, 0.04, -0.15), 0.035, 0.045, 0.7, Color("#916B40"), Vector3(0.0, 65.0, 88.0))
		"small_stone":
			_add_sphere(Vector3(0.0, 0.13, 0.0), 0.2, Color("#8B9098"))
			_add_sphere(Vector3(0.22, 0.1, 0.1), 0.14, Color("#7C818A"))
			_add_sphere(Vector3(-0.18, 0.09, -0.06), 0.12, Color("#9AA0A8"))
		"vine":
			_add_cylinder(Vector3(0.0, 0.45, 0.0), 0.06, 0.08, 0.9, Color("#4C7A3E"))
			_add_cylinder(Vector3(0.17, 0.4, 0.02), 0.05, 0.07, 0.8, Color("#5B8A46"), Vector3(0.0, 0.0, 18.0))
			_add_cylinder(Vector3(-0.16, 0.4, -0.05), 0.05, 0.07, 0.82, Color("#456F38"), Vector3(0.0, 0.0, -16.0))
			_add_sphere(Vector3(0.2, 0.62, 0.06), 0.06, Color("#C8382F"))
			_add_sphere(Vector3(-0.13, 0.5, -0.1), 0.055, Color("#D9433A"))
			_add_sphere(Vector3(0.02, 0.74, -0.04), 0.05, Color("#B73028"))
		"herb":
			# Пучок травы: несколько тонких стеблей и мелкие цветки.
			_add_cylinder(Vector3(0.0, 0.22, 0.0), 0.02, 0.03, 0.44, Color("#5E8C3A"))
			_add_cylinder(Vector3(0.09, 0.19, 0.04), 0.02, 0.03, 0.38, Color("#6B9C42"), Vector3(0.0, 0.0, 12.0))
			_add_cylinder(Vector3(-0.08, 0.20, -0.05), 0.02, 0.03, 0.40, Color("#4E7A32"), Vector3(0.0, 0.0, -14.0))
			_add_cylinder(Vector3(0.03, 0.17, -0.1), 0.018, 0.025, 0.34, Color("#638F3F"), Vector3(0.0, 0.0, 8.0))
			_add_sphere(Vector3(0.0, 0.46, 0.0), 0.05, Color("#E4D06A"))
			_add_sphere(Vector3(0.11, 0.40, 0.05), 0.04, Color("#F0E08A"))
		"flint":
			# Кремнёвый валун: тёмные острые осколки с сизой коркой.
			_add_sphere(Vector3(0.0, 0.22, 0.0), 0.26, Color("#5E6468"))
			_add_sphere(Vector3(0.24, 0.15, 0.08), 0.17, Color("#6E757A"))
			_add_sphere(Vector3(-0.2, 0.14, -0.08), 0.14, Color("#4E5357"))
			_add_sphere(Vector3(0.05, 0.36, 0.02), 0.12, Color("#8A9298"))
		_:
			_add_sphere(Vector3(0.0, 0.2, 0.0), 0.25, Color("#8B9098"))


func _build_default_collision() -> void:
	collision_shape = CollisionShape3D.new()
	collision_shape.name = "CollisionShape3D"
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = 0.38
	shape.height = 0.9
	collision_shape.shape = shape
	collision_shape.position = Vector3(0.0, 0.45, 0.0)
	add_child(collision_shape)


func _make_material(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)
	return mat


func _add_sphere(pos: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 8
	mesh.rings = 4
	mi.mesh = mesh
	mi.material_override = _make_material(color)
	mi.position = pos
	if visual != null:
		visual.add_child(mi)
	return mi


func _add_cylinder(
	pos: Vector3,
	top_radius: float,
	bottom_radius: float,
	height: float,
	color: Color,
	rotation_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 8
	mesh.rings = 1
	mi.mesh = mesh
	mi.material_override = _make_material(color)
	mi.position = pos
	mi.rotation_degrees = rotation_deg
	if visual != null:
		visual.add_child(mi)
	return mi


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	return {"amount": amount, "respawn_timer": _respawn_timer}


func load_save_data(data: Dictionary) -> void:
	amount = clampi(int(data.get("amount", amount)), 0, maxi(1, max_amount))
	_respawn_timer = float(data.get("respawn_timer", 0.0))
	_depleted = amount <= 0
	if _depleted and _respawn_timer <= 0.0:
		_respawn_timer = maxf(0.0, respawn_time)
	_apply_depleted_visual(false)
