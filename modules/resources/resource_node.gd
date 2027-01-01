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
@export var foliage_key: String = ""
@export var flora_key: String = ""
@export var flora_biome: String = ""
@export var soft: bool = false

const TREE_TRUNK_SEGMENTS: int = 8
const TREE_TRUNK_RINGS: int = 4
const TREE_BRANCH_SEGMENTS: int = 5
const BIOME_YIELD: Dictionary = {
	"forest": 1.25,
	"grass": 1.15,
	"dirt": 1.1,
	"stone": 1.1,
	"river": 1.0,
	"water": 1.0,
	"sand": 0.9,
	"snow": 0.9,
}

const FloraVisual := preload("res://core/scripts/flora_visual.gd")

static var _foliage_materials: Dictionary = {}
static var _color_materials: Dictionary = {}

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
var _scaled_s: float = 1.0
var _respawn_timer: float = 0.0
var _depleted: bool = false
var _stump: Node3D = null


func _ready() -> void:
	super._ready()
	add_to_group("resource_node")

	if max_amount <= 0:
		max_amount = maxi(1, amount)

	# Лиана сама даёт волокно — чтобы не заполнять поля вручную у каждого куста.
	if resource_id == &"vine" and bonus_resource_id == &"":
		bonus_resource_id = &"fiber"
		bonus_amount = 1
		bonus_chance = 0.6

	if display_name == "Объект" or display_name == "":
		display_name = ItemDB.get_item_name(resource_id)

	_ensure_visual()
	_ensure_collision()
	_build_tree_visual()
	_build_rock_model()
	_apply_surface_textures()
	_base_scale = visual.scale if visual != null else Vector3.ONE

	if amount <= 0:
		_depleted = true
		_respawn_timer = maxf(0.0, respawn_time)
	_apply_depleted_visual(false)
	set_process(_depleted and respawn_time > 0.0)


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
	var yield_count: int = 1 + _skill_bonus_units(actor) + _tool_tier_bonus(actor)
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
	if resource_id == &"wood" and actor.is_in_group("player"):
		Audio.play(&"chop_tree", -4.0, 0.08)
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
	var total: float = _skill_bonus_total(actor) * _biome_yield_mult()
	var units: int = int(floor(total))
	if randf() < (total - float(units)):
		units += 1
	return units


## Биомный множитель добычи в точке узла.
func _biome_yield_mult() -> float:
	var biome: String = Terrain.biome_at_height(global_position.x, global_position.z, global_position.y)
	return float(BIOME_YIELD.get(biome, 1.0))


## Надбавка за инструмент выше требуемого: +1 за ступень, не больше +2.
func _tool_tier_bonus(actor: Node) -> int:
	if required_tool_class == &"" or required_tool_tier <= 0:
		return 0
	if actor == null or not actor.has_method("has_tool"):
		return 0
	var bonus: int = 0
	if bool(actor.has_tool(required_tool_class, required_tool_tier + 1)):
		bonus = 1
	if bool(actor.has_tool(required_tool_class, required_tool_tier + 2)):
		bonus = 2
	return bonus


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
	set_process(respawn_time > 0.0)


func _respawn() -> void:
	_depleted = false
	_respawn_timer = 0.0
	amount = maxi(1, max_amount)
	_apply_depleted_visual(true)
	set_process(false)


func _apply_depleted_visual(animated: bool) -> void:
	if _stump != null:
		_apply_stump_visual(animated)
		if collision_shape != null:
			collision_shape.set_deferred("disabled", _depleted)
		return
	if visual != null:
		var target: Vector3 = _base_scale * (depleted_scale if _depleted else 1.0)
		if animated and is_inside_tree():
			var tw: Tween = create_tween()
			tw.tween_property(visual, "scale", target, 0.2)
		else:
			visual.scale = target
	if collision_shape != null:
		collision_shape.set_deferred("disabled", _depleted)


func _apply_stump_visual(animated: bool) -> void:
	if visual == null:
		return
	if animated and is_inside_tree():
		var tw: Tween = create_tween()
		tw.tween_property(visual, "scale", _base_scale, 0.2)
	else:
		visual.scale = _base_scale
	var model: Node3D = visual.get_node_or_null("Model") as Node3D
	if model != null:
		model.visible = not _depleted
	if _stump != null:
		_stump.visible = _depleted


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
	if visual.has_node("Model"):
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


func _foliage_tint() -> Color:
	return Color(0.78, 0.9, 0.8) if foliage_key == "needles" else Color.WHITE


func _pick_tree_flora_key() -> String:
	var seed_value: int = _tree_seed_value()
	if foliage_key == "needles":
		return _pick_flora_variant("pine_tree_", 5, seed_value)
	var biome: String = ""
	if is_inside_tree():
		biome = Terrain.biome_at_height(global_position.x, global_position.z, global_position.y)
	match biome:
		"sand":
			return _pick_flora_variant("palm_tree_", 5, seed_value)
		"stone", "snow":
			return _pick_flora_variant("dead_tree_", 10, seed_value)
		"forest", "grass":
			var r: int = seed_value % 3
			if r == 0:
				return _pick_flora_variant("birch_tree_", 5, seed_value)
			if r == 1:
				return _pick_flora_variant("normal_tree_", 5, seed_value)
			return _pick_flora_variant("maple_tree_", 5, seed_value)
	return _pick_flora_variant("normal_tree_", 5, seed_value)


func _build_rock_model() -> void:
	if visual == null:
		return
	if resource_id != &"stone" and resource_id != &"iron_ore":
		return
	if visual.has_node("Model"):
		return
	var rock_key: String = _pick_flora_variant("rock_", 5, _tree_seed_value())
	var model: Node3D = _add_flora_model(rock_key)
	if model == null:
		return
	for child in visual.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false


func _pick_flora_variant(prefix: String, count: int, seed_value: int) -> String:
	var idx: int = 1 + absi(seed_value) % maxi(1, count)
	var key: String = "%s%d" % [prefix, idx]
	if FloraModels.has(key):
		return key
	return ""


func _add_flora_model(key: String) -> Node3D:
	if key == "" or visual == null:
		return null
	var info: Variant = FloraModels.get_model(key)
	if not (info is Dictionary):
		return null
	var m: Dictionary = info as Dictionary
	var rot_y: float = float(_tree_seed_value() % 360)
	var cat: String = String(m.get("category", ""))
	var wind: bool = cat == "tree" or cat == "bush"
	var card: bool = bool(m.get("card", false))
	var model: Node3D = FloraVisual.add_tinted(visual, String(m["file"]), String(m["node"]), float(m["height"]), rot_y, 0.0, _flora_tint(m, cat), wind, card)
	if model == null:
		return null
	return model


## Цвет для моделей без текстуры: ключ данных tint, иначе цвет травы
## по биому точки. Модели с текстурой tint не применяют.
func _flora_tint(info: Dictionary, category: String = "") -> Color:
	var raw: Variant = info.get("tint", null)
	if raw is Color:
		return raw as Color
	if raw is String:
		return Color(String(raw))
	var cat: String = category if category != "" else String(info.get("category", ""))
	if cat == "grass":
		return _biome_grass_tint(flora_biome)
	return Color(-1.0, -1.0, -1.0, 0.0)


## Оттенок травы под биом: луг — базовый зелёный, лес — темнее, грунт —
## суше и желтее, камень — серо-зелёный, песок — песочный, снег — бледный.
func _biome_grass_tint(biome: String) -> Color:
	return Terrain.GRASS_BIOME_COLORS.get(biome, Terrain.GRASS_COLOR) as Color


func _build_stump(model: Node3D) -> void:
	if visual == null or _stump != null:
		return
	var stump: Node3D = Node3D.new()
	stump.name = "Stump"
	var bark: Color = Color("#6B4A2E")
	if model != null:
		var mi: MeshInstance3D = model.get_child(0) as MeshInstance3D
		if mi != null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var src: Material = mi.get_active_material(0)
			if src == null:
				src = mi.mesh.surface_get_material(0)
			if src is StandardMaterial3D:
				bark = (src as StandardMaterial3D).albedo_color
	var side: MeshInstance3D = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 0.30
	cyl.bottom_radius = 0.34
	cyl.height = 0.40
	cyl.radial_segments = 8
	cyl.rings = 1
	side.mesh = cyl
	side.material_override = _make_material(bark)
	side.position = Vector3(0.0, 0.20, 0.0)
	stump.add_child(side)
	var cut: MeshInstance3D = MeshInstance3D.new()
	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = 0.25
	disc.bottom_radius = 0.25
	disc.height = 0.03
	disc.radial_segments = 8
	disc.rings = 1
	cut.mesh = disc
	cut.material_override = _make_material(Color("#D9C39A"))
	cut.position = Vector3(0.0, 0.41, 0.0)
	stump.add_child(cut)
	stump.visible = _depleted
	visual.add_child(stump)
	_stump = stump


func _tree_seed_value() -> int:
	var s: int = int(absf(position.x) * 13.0 + absf(position.z) * 17.0) + int(absf(rotation.y) * 100.0)
	if s == 0 and has_meta("origin_point_id"):
		s = int(get_meta("origin_point_id")) * 31 + 7
		if has_meta("origin_chunk"):
			var ch: Variant = get_meta("origin_chunk")
			if ch is Array and (ch as Array).size() >= 2:
				s += int((ch as Array)[0]) * 131 + int((ch as Array)[1]) * 197
	if s == 0:
		s = hash(String(name)) if String(name) != "" else 1337
	return absi(s)


func _build_tree_visual() -> void:
	if visual == null or foliage_key == "":
		return
	if visual.has_node("Trunk") or visual.has_node("Model"):
		return
	var tree_key: String = _pick_tree_flora_key()
	var model: Node3D = _add_flora_model(tree_key)
	if model != null:
		_build_stump(model)
		return
	var pine: bool = foliage_key == "needles"
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _tree_seed_value()
	var meshes: Dictionary = _make_tree_meshes(rng, pine)
	var trunk_mi: MeshInstance3D = MeshInstance3D.new()
	trunk_mi.name = "Trunk"
	trunk_mi.mesh = meshes["wood"] as ArrayMesh
	trunk_mi.material_override = _make_material(Color("#7A4F2A") if not pine else Color("#6B4226"))
	trunk_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	visual.add_child(trunk_mi)
	var mat: StandardMaterial3D = _foliage_material()
	if mat == null:
		return
	var leaf_mi: MeshInstance3D = MeshInstance3D.new()
	leaf_mi.name = "Needles" if pine else "Leaves"
	leaf_mi.mesh = meshes["leaves"] as ArrayMesh
	leaf_mi.material_override = mat
	leaf_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.add_child(leaf_mi)


func _foliage_material() -> StandardMaterial3D:
	if _foliage_materials.has(foliage_key):
		return _foliage_materials[foliage_key] as StandardMaterial3D
	var mat: StandardMaterial3D = SurfaceTextures.make_foliage_card_material(foliage_key, _foliage_tint())
	if mat != null:
		_foliage_materials[foliage_key] = mat
	return mat


func _trunk_at(a: Vector3, b: Vector3, bend: Vector3, t: float) -> Vector3:
	return a.lerp(b, t) + bend * sin(t * PI)


func _make_tree_meshes(rng: RandomNumberGenerator, pine: bool) -> Dictionary:
	var height: float = rng.randf_range(4.0, 5.6) if pine else rng.randf_range(2.2, 3.4)
	var r_bottom: float = rng.randf_range(0.20, 0.30)
	var r_top: float = rng.randf_range(0.10, 0.15)
	var lean: Vector3 = Vector3(rng.randf_range(-0.22, 0.22), 0.0, rng.randf_range(-0.22, 0.22))
	var a: Vector3 = Vector3(0.0, -0.05, 0.0)
	var b: Vector3 = Vector3(lean.x, height, lean.z)
	var bend: Vector3 = Vector3(-lean.x * 0.6, 0.0, -lean.z * 0.6)
	var branches: Array = []
	if pine:
		_make_pine_branches(rng, branches, a, b, bend)
	else:
		_make_broad_branches(rng, branches, a, b, bend)
	var wood: ArrayMesh = _make_wood_mesh(a, b, bend, r_bottom, r_top, branches)
	var leaves: ArrayMesh = _make_leaves_mesh(rng, branches, height, pine)
	return {"wood": wood, "leaves": leaves}


func _make_broad_branches(rng: RandomNumberGenerator, branches: Array, a: Vector3, b: Vector3, bend: Vector3) -> void:
	var count: int = rng.randi_range(4, 7)
	for i in count:
		var t: float = rng.randf_range(0.55, 0.98)
		var start: Vector3 = _trunk_at(a, b, bend, t)
		var az: float = rng.randf() * TAU
		var tilt: float = deg_to_rad(rng.randf_range(25.0, 55.0))
		var dir: Vector3 = Vector3(sin(tilt) * cos(az), cos(tilt), sin(tilt) * sin(az))
		var length: float = rng.randf_range(1.0, 2.0)
		var radius: float = rng.randf_range(0.05, 0.09)
		branches.append({"a": start, "b": start + dir * length, "r": radius, "len": length})


func _make_pine_branches(rng: RandomNumberGenerator, branches: Array, a: Vector3, b: Vector3, bend: Vector3) -> void:
	var tiers: int = rng.randi_range(5, 8)
	var per_tier: int = maxi(4, mini(rng.randi_range(4, 6), int(floor(40.0 / float(tiers)))))
	var az0: float = rng.randf() * TAU
	for ti in tiers:
		var tf: float = float(ti) / float(maxi(1, tiers - 1))
		var t: float = lerpf(0.35, 0.95, tf)
		var center: Vector3 = _trunk_at(a, b, bend, t)
		var length: float = lerpf(1.2, 0.25, tf) * rng.randf_range(0.85, 1.15)
		for bi in per_tier:
			var az: float = az0 + float(ti) * 1.1 + TAU * float(bi) / float(per_tier) + rng.randf_range(-0.25, 0.25)
			var droop: float = deg_to_rad(rng.randf_range(10.0, 25.0))
			var dir: Vector3 = Vector3(cos(droop) * cos(az), -sin(droop), cos(droop) * sin(az))
			var radius: float = rng.randf_range(0.05, 0.09) * clampf(length / 1.2, 0.4, 1.0)
			branches.append({"a": center, "b": center + dir * length, "r": radius, "len": length})


func _make_wood_mesh(a: Vector3, b: Vector3, bend: Vector3, r_bottom: float, r_top: float, branches: Array) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cursor: int = 0
	cursor = _add_wood_segment(st, cursor, a, b, r_bottom, r_top, TREE_TRUNK_SEGMENTS, TREE_TRUNK_RINGS, bend, 0.0)
	for raw in branches:
		var br: Dictionary = raw as Dictionary
		var ba: Vector3 = br["a"] as Vector3
		var bb: Vector3 = br["b"] as Vector3
		var br_r: float = float(br["r"])
		var br_len: float = float(br["len"])
		var br_bend: Vector3 = Vector3(0.0, -0.12 * br_len, 0.0)
		cursor = _add_wood_segment(st, cursor, ba, bb, br_r, br_r * 0.4, TREE_BRANCH_SEGMENTS, 2, br_bend, 0.0)
	st.generate_tangents()
	return st.commit()


func _add_wood_segment(
	st: SurfaceTool,
	base: int,
	a: Vector3,
	b: Vector3,
	ra: float,
	rb: float,
	segments: int,
	rings: int,
	bend: Vector3,
	v_base: float
) -> int:
	var axis: Vector3 = b - a
	var length: float = axis.length()
	if length <= 0.001 or rings < 2:
		return base
	axis /= length
	var ref: Vector3 = Vector3.UP if absf(axis.y) < 0.95 else Vector3.RIGHT
	var side: Vector3 = axis.cross(ref).normalized()
	var fwd: Vector3 = side.cross(axis).normalized()
	var cols: int = segments + 1
	for r in rings:
		var t: float = float(r) / float(rings - 1)
		var center: Vector3 = a.lerp(b, t) + bend * sin(t * PI)
		var radius: float = lerpf(ra, rb, t)
		for s in cols:
			var to_angle: float = TAU * float(s) / float(segments)
			var dir: Vector3 = side * cos(to_angle) + fwd * sin(to_angle)
			st.set_normal(dir)
			st.set_uv(Vector2(float(s) / float(segments), v_base + t * length * 0.5))
			st.add_vertex(center + dir * radius)
	for r in rings - 1:
		for s in segments:
			var i0: int = base + r * cols + s
			var i1: int = base + r * cols + s + 1
			var i2: int = base + (r + 1) * cols + s
			var i3: int = base + (r + 1) * cols + s + 1
			st.add_index(i0)
			st.add_index(i1)
			st.add_index(i2)
			st.add_index(i1)
			st.add_index(i3)
			st.add_index(i2)
	var cap_center: Vector3 = b
	st.set_normal(axis)
	st.set_uv(Vector2(0.5, v_base + length * 0.5))
	st.add_vertex(cap_center)
	var cap_base: int = base + rings * cols + 1
	for s in segments:
		var a0: float = TAU * float(s) / float(segments)
		var a1: float = TAU * float(s + 1) / float(segments)
		var d0: Vector3 = side * cos(a0) + fwd * sin(a0)
		var d1: Vector3 = side * cos(a1) + fwd * sin(a1)
		st.set_normal(axis)
		st.set_uv(Vector2(0.5, v_base + length * 0.5))
		st.add_vertex(cap_center + d0 * rb)
		st.set_normal(axis)
		st.set_uv(Vector2(0.5, v_base + length * 0.5))
		st.add_vertex(cap_center + d1 * rb)
		var c0: int = base + rings * cols
		var v1: int = cap_base + s * 2
		st.add_index(c0)
		st.add_index(v1)
		st.add_index(v1 + 1)
	return base + rings * cols + 1 + segments * 2


func _make_leaves_mesh(rng: RandomNumberGenerator, branches: Array, height: float, pine: bool) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cursor: int = 0
	var total: int = 0
	var crown_center: Vector3 = Vector3(0.0, height * (0.55 if pine else 0.85), 0.0)
	var min_size: float = 0.45 if pine else 0.5
	var max_size: float = 0.8 if pine else 1.0
	var min_total: int = 20 if pine else 15
	var max_total: int = 40 if pine else 30
	if pine:
		var n_br: int = branches.size()
		var extra: int = rng.randi_range(0, maxi(0, mini(n_br, max_total - n_br)))
		for i in n_br:
			var br: Dictionary = branches[i] as Dictionary
			var ba: Vector3 = br["a"] as Vector3
			var bb: Vector3 = br["b"] as Vector3
			var count: int = 2 if i < extra else 1
			for _c in count:
				var f: float = 0.95 if (count == 2 and _c == 1) else rng.randf_range(0.4, 0.95)
				var pos: Vector3 = ba.lerp(bb, f) + Vector3(rng.randf_range(-0.15, 0.15), rng.randf_range(-0.15, 0.1), rng.randf_range(-0.15, 0.15))
				var size: float = rng.randf_range(min_size, max_size)
				cursor = _add_foliage_cluster(st, cursor, pos, size, rng.randi_range(2, 3), crown_center, rng)
				total += 1
		while total < min_total:
			var top_pos: Vector3 = Vector3(rng.randf_range(-0.2, 0.2), height + rng.randf_range(0.0, 0.3), rng.randf_range(-0.2, 0.2))
			cursor = _add_foliage_cluster(st, cursor, top_pos, rng.randf_range(min_size, max_size), rng.randi_range(2, 3), crown_center, rng)
			total += 1
	else:
		var per_branch: int = rng.randi_range(2, 3)
		for raw in branches:
			var br2: Dictionary = raw as Dictionary
			var tip: Vector3 = br2["b"] as Vector3
			for _c in per_branch:
				var off: Vector3 = Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-0.5, 0.8), rng.randf_range(-1.0, 1.0))
				if off.length() < 0.001:
					off = Vector3(0.3, 0.2, 0.0)
				off = off.normalized() * rng.randf_range(0.2, 0.4)
				var pos2: Vector3 = tip + off
				var size2: float = rng.randf_range(min_size, max_size)
				cursor = _add_foliage_cluster(st, cursor, pos2, size2, rng.randi_range(2, 3), crown_center, rng)
				total += 1
		var top_count: int = rng.randi_range(2, 3)
		for _c in top_count:
			var top_pos2: Vector3 = Vector3(rng.randf_range(-0.3, 0.3), height + rng.randf_range(0.05, 0.4), rng.randf_range(-0.3, 0.3))
			cursor = _add_foliage_cluster(st, cursor, top_pos2, rng.randf_range(min_size, max_size), rng.randi_range(2, 3), crown_center, rng)
			total += 1
		while total < min_total:
			var raw3: Variant = branches[rng.randi_range(0, maxi(0, branches.size() - 1))]
			var tip2: Vector3 = (raw3 as Dictionary)["b"] as Vector3
			var off2: Vector3 = Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-0.5, 0.8), rng.randf_range(-1.0, 1.0)).normalized() * rng.randf_range(0.2, 0.4)
			cursor = _add_foliage_cluster(st, cursor, tip2 + off2, rng.randf_range(min_size, max_size), rng.randi_range(2, 3), crown_center, rng)
			total += 1
	st.generate_tangents()
	return st.commit()


func _add_foliage_cluster(
	st: SurfaceTool,
	base: int,
	center: Vector3,
	size: float,
	quads: int,
	crown_center: Vector3,
	rng: RandomNumberGenerator
) -> int:
	var v: float = rng.randf_range(0.85, 1.0)
	var col: Color = Color(
		clampf(v * rng.randf_range(0.95, 1.05), 0.85, 1.0),
		clampf(v * rng.randf_range(0.95, 1.08), 0.85, 1.0),
		clampf(v * rng.randf_range(0.88, 1.05), 0.85, 1.0),
		1.0
	)
	var nrm: Vector3 = center - crown_center
	nrm.y = absf(nrm.y) + 0.4
	if nrm.length() < 0.05:
		nrm = Vector3.UP
	nrm = nrm.normalized()
	var yaw: float = rng.randf() * PI
	var up: Vector3 = Vector3(rng.randf_range(-0.25, 0.25), 1.0, rng.randf_range(-0.25, 0.25)).normalized()
	var hw: float = size * 0.5
	var angles: Array[float] = [0.0, PI * 0.5, PI * 0.25]
	var qcount: int = clampi(quads, 2, 3)
	for q in qcount:
		var ang: float = yaw + angles[q]
		var side: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var i0: int = base + q * 4
		var p0: Vector3 = center - side * hw - up * hw
		var p1: Vector3 = center - side * hw + up * hw
		var p2: Vector3 = center + side * hw - up * hw
		var p3: Vector3 = center + side * hw + up * hw
		st.set_normal(nrm)
		st.set_color(col)
		st.set_uv(Vector2(0.0, 1.0))
		st.add_vertex(p0)
		st.set_normal(nrm)
		st.set_color(col)
		st.set_uv(Vector2(0.0, 0.0))
		st.add_vertex(p1)
		st.set_normal(nrm)
		st.set_color(col)
		st.set_uv(Vector2(1.0, 1.0))
		st.add_vertex(p2)
		st.set_normal(nrm)
		st.set_color(col)
		st.set_uv(Vector2(1.0, 0.0))
		st.add_vertex(p3)
		st.add_index(i0)
		st.add_index(i0 + 1)
		st.add_index(i0 + 2)
		st.add_index(i0 + 1)
		st.add_index(i0 + 3)
		st.add_index(i0 + 2)
	return base + qcount * 4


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


func apply_scale(s: float) -> void:
	if is_equal_approx(_scaled_s, s):
		return
	_ensure_visual()
	_ensure_collision()
	var k: float = s / _scaled_s
	_scaled_s = s
	_base_scale = _base_scale * k
	if visual != null:
		visual.scale = _base_scale
	_apply_depleted_visual(false)
	if collision_shape == null:
		return
	var sh: Shape3D = collision_shape.shape
	if sh == null or not (sh is CylinderShape3D or sh is SphereShape3D or sh is BoxShape3D):
		return
	if not collision_shape.has_meta("fit_base_y"):
		collision_shape.set_meta("fit_base_y", collision_shape.position.y)
		collision_shape.shape = sh.duplicate() as Shape3D
	var copy: Shape3D = collision_shape.shape
	if copy is CylinderShape3D:
		var cyl: CylinderShape3D = copy as CylinderShape3D
		cyl.radius *= k
		cyl.height *= k
	elif copy is SphereShape3D:
		(copy as SphereShape3D).radius *= k
	elif copy is BoxShape3D:
		(copy as BoxShape3D).size *= Vector3(k, k, k)
	collision_shape.position = Vector3(0.0, float(collision_shape.get_meta("fit_base_y")) * s, 0.0)


func _build_default_visual() -> void:
	visual = Node3D.new()
	visual.name = "Visual"
	add_child(visual)

	if flora_key != "" and FloraModels.has(flora_key):
		if _add_flora_model(flora_key) != null:
			return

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
	if soft:
		collision_layer = 2
		collision_mask = 0
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = 0.38
	shape.height = 0.9
	collision_shape.shape = shape
	collision_shape.position = Vector3(0.0, 0.45, 0.0)
	add_child(collision_shape)


func _make_material(color: Color) -> StandardMaterial3D:
	if _color_materials.has(color):
		return _color_materials[color] as StandardMaterial3D
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	SurfaceTextures.make_matte(mat)
	_color_materials[color] = mat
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
	set_process(_depleted and respawn_time > 0.0)
