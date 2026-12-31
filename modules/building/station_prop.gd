class_name StationProp
extends Interactable
## Станции ремёсел и маленькие постройки: ткацкий станок, кожевенная рама, походный очаг,
## стол травника, ювелирный верстак, плавильня, курятник, рогатка-самострел.
##
## Один скрипт на все — что именно это, задаёт поле prop_kind:
##   loom, tanning_rack, kitchen, alchemy_table, jewel_bench, smelter — станции:
##       ПКМ открывает меню крафта в режиме станции (station_id);
##   chicken_coop — ПКМ даёт яйцо, если куры успели снестись (раз в 90 с);
##   snare — ловушка-самострел: бьёт вошедшего на 20 урона раз в 2 с; ПКМ взвести/снять.
##
## Модель — .glb из assets/models/props (loom и запасной вариант — примитивы); сохраняется как обычный динамический объект.

const Smelting = preload("res://modules/building/smelting.gd")
const MODEL_FILES: Dictionary = {
	"tanning_rack": "tanning_rack.glb",
	"kitchen": "kitchen.glb",
	"alchemy_table": "alchemy_table.glb",
	"jewel_bench": "jewel_bench.glb",
	"smelter": "smelter.glb",
	"chicken_coop": "chicken_coop.glb",
	"snare": "snare.glb",
}

@export var prop_kind: String = "loom"
@export var station_id: String = ""
## Курятник: сколько секунд ждать новое яйцо.
@export var egg_interval: float = 90.0
## Самострел: урон и перезарядка.
@export var snare_damage: float = 20.0
@export var snare_cooldown: float = 2.0
@export var snare_armed: bool = true

var armed: bool = true
var egg_timer: float = 30.0

var _area: Area3D = null
var _hit_timers: Dictionary = {}
var _flag: MeshInstance3D = null
var _string: MeshInstance3D = null
var _flame: MeshInstance3D = null
var _light: OmniLight3D = null
var _smelt = null
var _model_height: float = 0.0


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = _default_name()
	if station_id == "":
		station_id = prop_kind
	if prop_kind == "smelter" or station_id == "smelter":
		_smelt = Smelting.new()
	super._ready()
	armed = snare_armed
	if _is_station():
		add_to_group("station")
	elif prop_kind == "snare":
		add_to_group("trap")
	_build()
	SurfaceTextures.apply_auto(self, 1.4, 0.6)
	if prop_kind == "snare":
		_update_flag()


func _default_name() -> String:
	match prop_kind:
		"loom":
			return "Ткацкий станок"
		"tanning_rack":
			return "Кожевенная рама"
		"kitchen":
			return "Походный очаг"
		"alchemy_table":
			return "Стол травника"
		"jewel_bench":
			return "Ювелирный верстак"
		"smelter":
			return "Плавильня"
		"chicken_coop":
			return "Курятник"
		"snare":
			return "Рогатка-самострел"
	return "Постройка"


func _is_station() -> bool:
	return prop_kind in ["loom", "tanning_rack", "kitchen", "alchemy_table", "jewel_bench", "smelter"]


func get_station_id() -> String:
	return station_id


func _process(delta: float) -> void:
	if prop_kind == "snare":
		_update_snare(delta)
	elif prop_kind == "chicken_coop":
		egg_timer = maxf(0.0, egg_timer - delta)
	elif _smelt != null:
		for rid in _smelt.tick(delta):
			_deliver_smelt(rid)


# ---------------------------------------------------------------- Взаимодействие

func can_interact() -> bool:
	return _is_station() or prop_kind == "chicken_coop" or prop_kind == "snare"


func get_interaction_prompt(actor: Node = null) -> String:
	if _is_station():
		return "ПКМ — работать: %s" % display_name
	if prop_kind == "chicken_coop":
		if egg_timer > 0.0:
			return "Курятник: куры ещё не снеслись (%d с)" % int(ceil(egg_timer))
		return "ПКМ — взять яйцо из курятника"
	if prop_kind == "snare":
		return "ПКМ — %s самострел" % ("снять" if armed else "взвести")
	return ""


func _on_interact(actor: Node) -> void:
	if _is_station():
		var menu: Node = get_tree().get_first_node_in_group("crafting_menu")
		if menu == null:
			Events.action_failed.emit("Меню крафта не найдено")
			return
		if menu.has_method("open_at_station"):
			menu.call("open_at_station", station_id, global_position, self)
	elif prop_kind == "chicken_coop":
		_take_egg(actor)
	elif prop_kind == "snare":
		armed = not armed
		_update_flag()
		Events.notice.emit("Самострел %s" % ("взведён" if armed else "снят"))


func enqueue_smelt(recipe_id: StringName, inventory, skills) -> String:
	if _smelt == null:
		return "Не плавильня"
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


func _deliver_smelt(recipe_id: StringName) -> void:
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


func _take_egg(actor: Node) -> void:
	if actor == null or actor.get("inventory") == null:
		return
	if egg_timer > 0.0:
		Events.action_failed.emit("Куры ещё не снеслись")
		return
	var inv: InventoryComponent = actor.get("inventory")
	if inv.add_item(&"egg", 1):
		egg_timer = egg_interval
		Events.notice.emit("В курятнике яйцо!")


# ---------------------------------------------------------------- Самострел

func _update_snare(delta: float) -> void:
	for key in _hit_timers.keys():
		var left: float = float(_hit_timers[key]) - delta
		if left <= 0.0:
			_hit_timers.erase(key)
		else:
			_hit_timers[key] = left
	if not armed or _area == null:
		return
	for body in _area.get_overlapping_bodies():
		if not (body is Node3D):
			continue
		var target: Node3D = body as Node3D
		var id: int = target.get_instance_id()
		if _hit_timers.has(id):
			continue
		_hit_timers[id] = snare_cooldown
		_hit_target(target)


func _hit_target(target: Node3D) -> void:
	if target.has_method("take_damage"):
		target.take_damage(snare_damage, null)
		return
	var needs_node: Variant = target.get("needs")
	if needs_node != null:
		needs_node.damage(snare_damage)
		Events.action_failed.emit("Вас ранил свой же самострел (−%d)" % int(snare_damage))


func _update_flag() -> void:
	if _flag == null:
		return
	var mat: StandardMaterial3D = _flag.material_override as StandardMaterial3D
	if mat != null:
		mat.albedo_color = Color("#B23A2E") if armed else Color("#6B6B6B")


# ---------------------------------------------------------------- Модели

func _build() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	match prop_kind:
		"loom":
			_build_loom(visual)
		"tanning_rack":
			_build_rack(visual)
		"kitchen":
			_build_kitchen(visual)
		"alchemy_table":
			_build_alchemy(visual)
		"jewel_bench":
			_build_jewel(visual)
		"smelter":
			_build_smelter(visual)
		"chicken_coop":
			_build_coop(visual)
		"snare":
			_build_snare(visual)
		_:
			_add_box(visual, Vector3(0.0, 0.5, 0.0), Vector3(1.2, 1.0, 1.2), Color("#8B5A2B"))


func _build_loom(visual: Node3D) -> void:
	var wood: Color = Color("#8B5A2B")
	var dark: Color = Color("#5E3B1E")
	# Рама.
	_add_box(visual, Vector3(-1.0, 0.9, 0.0), Vector3(0.14, 1.8, 0.14), dark)
	_add_box(visual, Vector3(1.0, 0.9, 0.0), Vector3(0.14, 1.8, 0.14), dark)
	_add_box(visual, Vector3(0.0, 1.75, 0.0), Vector3(2.2, 0.14, 0.14), dark)
	_add_box(visual, Vector3(0.0, 0.55, 0.0), Vector3(2.1, 0.12, 0.12), dark)
	# Полотно: вертикальные нити.
	for i in range(9):
		var x: float = -0.8 + 0.2 * float(i)
		_add_box(visual, Vector3(x, 1.15, 0.0), Vector3(0.03, 1.1, 0.03), Color("#E8DCC0") if i % 2 == 0 else Color("#CDBB96"))
	_add_box(visual, Vector3(0.0, 1.15, 0.05), Vector3(1.8, 0.06, 0.03), Color("#B8862B"))
	_add_box(visual, Vector3(0.0, 0.78, 0.05), Vector3(1.8, 0.06, 0.03), Color("#8A6A2A"))
	_add_collision_box(Vector3(0.0, 0.9, 0.0), Vector3(2.2, 1.8, 0.6))


func _build_rack(visual: Node3D) -> void:
	if _add_model(visual, "tanning_rack", 1.1):
		_add_collision_box(Vector3(0.0, 0.95, 0.0), Vector3(2.0, 1.9, 0.6))
		return
	var wood: Color = Color("#7A4B22")
	var dark: Color = Color("#4E2E18")
	# Две стойки и перекладина.
	_add_box(visual, Vector3(-0.9, 0.95, 0.0), Vector3(0.14, 1.9, 0.14), dark)
	_add_box(visual, Vector3(0.9, 0.95, 0.0), Vector3(0.14, 1.9, 0.14), dark)
	_add_box(visual, Vector3(0.0, 1.86, 0.0), Vector3(2.0, 0.14, 0.14), dark)
	# Натянутая шкура.
	_add_box(visual, Vector3(0.0, 1.15, 0.0), Vector3(1.5, 1.2, 0.05), Color("#B5835A"))
	for i in range(4):
		_add_box(visual, Vector3(-0.6 + 0.4 * float(i), 1.78, 0.05), Vector3(0.05, 0.14, 0.05), Color("#E0D3B0"))
	for i in range(4):
		_add_box(visual, Vector3(-0.6 + 0.4 * float(i), 0.54, 0.05), Vector3(0.05, 0.14, 0.05), Color("#E0D3B0"))
	_add_box(visual, Vector3(-1.05, 0.25, 0.5), Vector3(0.4, 0.5, 0.4), Color("#6B5A44"))
	_add_collision_box(Vector3(0.0, 0.95, 0.0), Vector3(2.0, 1.9, 0.6))


func _build_kitchen(visual: Node3D) -> void:
	if _add_model(visual, "kitchen", 1.0):
		_flame = _add_fire_cone(visual, Vector3(0.0, 0.85, 0.0), 0.2, 0.45)
		_light = OmniLight3D.new()
		_light.position = Vector3(0.0, 0.9, 0.0)
		_light.light_color = Color("#FFB066")
		_light.light_energy = 1.4
		_light.omni_range = 4.5
		_light.shadow_enabled = false
		visual.add_child(_light)
		_add_collision_box(Vector3(0.0, 0.5, 0.0), Vector3(1.4, 1.0, 1.4))
		return
	var stone: Color = Color("#7E848C")
	var stone_dark: Color = Color("#5F656C")
	var wood: Color = Color("#6B4423")
	# Круг из камней.
	for i in range(8):
		var ang: float = TAU * float(i) / 8.0
		var stone_mi: MeshInstance3D = _add_box(
			visual,
			Vector3(cos(ang) * 0.62, 0.12, sin(ang) * 0.62),
			Vector3(0.3, 0.24, 0.22),
			stone if i % 2 == 0 else stone_dark
		)
		stone_mi.rotation.y = -ang
	# Огонь и котёл на треноге.
	_flame = MeshInstance3D.new()
	var cone: CylinderMesh = CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.22
	cone.height = 0.5
	cone.radial_segments = 8
	cone.rings = 1
	_flame.mesh = cone
	var flame_mat: StandardMaterial3D = StandardMaterial3D.new()
	flame_mat.albedo_color = Color("#FFB055")
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_mat.emission_enabled = true
	flame_mat.emission = Color("#FF7A1A")
	flame_mat.emission_energy_multiplier = 2.2
	SurfaceTextures.make_matte(flame_mat)
	_flame.material_override = flame_mat
	_flame.position = Vector3(0.0, 0.3, 0.0)
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.add_child(_flame)
	# Котёл.
	_add_cylinder(visual, Vector3(0.0, 0.78, 0.0), 0.32, 0.36, Color("#3E3A36"), 10)
	_add_cylinder(visual, Vector3(0.0, 0.98, 0.0), 0.36, 0.06, Color("#2A2622"), 10)
	# Тренога.
	for a in [0.0, 120.0, 240.0]:
		var ang2: float = deg_to_rad(a)
		_add_box(visual, Vector3(cos(ang2) * 0.3, 0.85, sin(ang2) * 0.3), Vector3(0.05, 1.7, 0.05), wood, Vector3(sin(ang2) * 14.0, 0.0, -cos(ang2) * 14.0))
	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, 0.6, 0.0)
	_light.light_color = Color("#FFB066")
	_light.light_energy = 1.4
	_light.omni_range = 4.5
	_light.shadow_enabled = false
	visual.add_child(_light)
	_add_collision_box(Vector3(0.0, 0.5, 0.0), Vector3(1.4, 1.0, 1.4))


func _build_alchemy(visual: Node3D) -> void:
	if _add_model(visual, "alchemy_table", 1.1):
		_add_collision_box(Vector3(0.0, 0.55, 0.0), Vector3(1.9, 1.1, 1.0))
		return
	var wood: Color = Color("#8B5A2B")
	var dark: Color = Color("#5E3B1E")
	_add_box(visual, Vector3(0.0, 0.9, 0.0), Vector3(1.8, 0.14, 0.9), wood)
	_add_box(visual, Vector3(-0.75, 0.45, -0.3), Vector3(0.12, 0.9, 0.12), dark)
	_add_box(visual, Vector3(0.75, 0.45, -0.3), Vector3(0.12, 0.9, 0.12), dark)
	_add_box(visual, Vector3(-0.75, 0.45, 0.3), Vector3(0.12, 0.9, 0.12), dark)
	_add_box(visual, Vector3(0.75, 0.45, 0.3), Vector3(0.12, 0.9, 0.12), dark)
	# Ступка, склянки, пучки трав.
	_add_cylinder(visual, Vector3(-0.5, 1.06, 0.1), 0.14, 0.2, Color("#7E848C"), 8)
	_add_cylinder(visual, Vector3(-0.5, 1.2, 0.1), 0.04, 0.26, Color("#B0A58F"), 6)
	_add_cylinder(visual, Vector3(0.1, 1.1, 0.05), 0.1, 0.26, Color("#6FA8C8"), 8)
	_add_cylinder(visual, Vector3(0.42, 1.07, -0.1), 0.08, 0.2, Color("#7FC07A"), 8)
	_add_cylinder(visual, Vector3(0.6, 1.05, 0.2), 0.07, 0.16, Color("#B8862B"), 8)
	_add_box(visual, Vector3(-0.05, 1.02, -0.25), Vector3(0.5, 0.06, 0.2), Color("#5E8C3A"), Vector3(0.0, 12.0, 0.0))
	_add_collision_box(Vector3(0.0, 0.55, 0.0), Vector3(1.9, 1.1, 1.0))


func _build_jewel(visual: Node3D) -> void:
	if _add_model(visual, "jewel_bench", 0.95):
		_add_collision_box(Vector3(0.0, 0.5, 0.0), Vector3(1.6, 1.0, 0.9))
		return
	var wood: Color = Color("#8B5A2B")
	var dark: Color = Color("#5E3B1E")
	var metal: Color = Color("#B08A4A")
	_add_box(visual, Vector3(0.0, 0.86, 0.0), Vector3(1.5, 0.12, 0.8), wood)
	_add_box(visual, Vector3(-0.62, 0.42, -0.28), Vector3(0.12, 0.84, 0.12), dark)
	_add_box(visual, Vector3(0.62, 0.42, -0.28), Vector3(0.12, 0.84, 0.12), dark)
	_add_box(visual, Vector3(-0.62, 0.42, 0.28), Vector3(0.12, 0.84, 0.12), dark)
	_add_box(visual, Vector3(0.62, 0.42, 0.28), Vector3(0.12, 0.84, 0.12), dark)
	# Тиски-зажим и подставка с камнями.
	_add_box(visual, Vector3(0.35, 0.98, 0.0), Vector3(0.24, 0.14, 0.2), metal)
	_add_box(visual, Vector3(0.35, 1.1, 0.0), Vector3(0.1, 0.14, 0.16), metal)
	_add_cylinder(visual, Vector3(-0.35, 1.0, 0.05), 0.16, 0.14, Color("#6B5A44"), 10)
	for i in range(3):
		var gem: MeshInstance3D = MeshInstance3D.new()
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.06
		sm.height = 0.1
		sm.radial_segments = 8
		sm.rings = 3
		gem.mesh = sm
		var gm: StandardMaterial3D = StandardMaterial3D.new()
		gm.albedo_color = [Color("#58A6E0"), Color("#E05A5A"), Color("#E0C05A")][i]
		gm.emission_enabled = true
		gm.emission = gm.albedo_color
		gm.emission_energy_multiplier = 0.4
		SurfaceTextures.make_matte(gm)
		gem.material_override = gm
		gem.position = Vector3(-0.48 + 0.13 * float(i), 1.1, 0.03 * float(i))
		visual.add_child(gem)
	_add_collision_box(Vector3(0.0, 0.5, 0.0), Vector3(1.6, 1.0, 0.9))


func _build_smelter(visual: Node3D) -> void:
	if _add_model(visual, "smelter", 1.4):
		_flame = _add_fire_cone(visual, Vector3(0.0, 0.75, 0.72), 0.2, 0.4)
		_light = OmniLight3D.new()
		_light.position = Vector3(0.0, 0.95, 0.7)
		_light.light_color = Color("#FF9A4A")
		_light.light_energy = 1.8
		_light.omni_range = 6.0
		_light.shadow_enabled = false
		visual.add_child(_light)
		_add_collision_box(Vector3(0.0, 0.7, 0.0), Vector3(2.0, 1.4, 2.0))
		return
	var stone: Color = Color("#8A8F97")
	var stone_dark: Color = Color("#6E737A")
	_add_box(visual, Vector3(0.0, 0.2, 0.0), Vector3(2.4, 0.4, 2.0), stone_dark)
	_add_box(visual, Vector3(0.0, 1.1, 0.0), Vector3(2.1, 1.4, 1.8), stone)
	_add_box(visual, Vector3(0.0, 1.82, 0.0), Vector3(2.3, 0.16, 2.0), stone_dark)
	_add_box(visual, Vector3(0.0, 1.0, 0.92), Vector3(0.9, 0.7, 0.12), Color("#2A2320"))
	_flame = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3(0.7, 0.5, 0.06)
	_flame.mesh = box
	var fm: StandardMaterial3D = StandardMaterial3D.new()
	fm.albedo_color = Color("#FF8A3C")
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.emission_enabled = true
	fm.emission = Color("#FF6A1A")
	fm.emission_energy_multiplier = 2.0
	SurfaceTextures.make_matte(fm)
	_flame.material_override = fm
	_flame.position = Vector3(0.0, 1.0, 1.0)
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.add_child(_flame)
	# Две трубы.
	_add_cylinder(visual, Vector3(-0.65, 2.6, -0.5), 0.2, 1.6, stone_dark, 10)
	_add_cylinder(visual, Vector3(0.65, 2.6, -0.5), 0.2, 1.6, stone_dark, 10)
	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, 1.2, 1.4)
	_light.light_color = Color("#FF9A4A")
	_light.light_energy = 1.8
	_light.omni_range = 6.0
	_light.shadow_enabled = false
	visual.add_child(_light)
	_add_collision_box(Vector3(0.0, 1.2, 0.0), Vector3(2.5, 2.4, 2.1))


func _build_coop(visual: Node3D) -> void:
	if _add_model(visual, "chicken_coop", 1.25):
		_add_collision_box(Vector3(0.0, 0.55, 0.0), Vector3(1.7, 1.1, 1.4))
		return
	var wood: Color = Color("#8B5A2B")
	var dark: Color = Color("#5E3B1E")
	var roof: Color = Color("#A9743F")
	_add_box(visual, Vector3(0.0, 0.5, 0.0), Vector3(1.6, 1.0, 1.3), wood)
	_add_box(visual, Vector3(0.0, 1.08, 0.0), Vector3(1.9, 0.16, 1.6), roof)
	_add_box(visual, Vector3(0.0, 1.22, 0.0), Vector3(1.4, 0.14, 1.3), roof)
	_add_box(visual, Vector3(0.0, 0.3, 0.66), Vector3(0.4, 0.4, 0.06), Color("#2A1C12"))
	_add_box(visual, Vector3(0.0, 0.62, 0.75), Vector3(0.8, 0.1, 0.3), dark)
	# Насест.
	_add_cylinder(visual, Vector3(0.0, 1.45, 0.2), 0.05, 1.3, dark, 6, Vector3(0.0, 0.0, 90.0))
	_add_collision_box(Vector3(0.0, 0.55, 0.0), Vector3(1.7, 1.1, 1.4))


func _build_snare(visual: Node3D) -> void:
	if _add_model(visual, "snare", 1.0, true):
		_flag = MeshInstance3D.new()
		var fb: BoxMesh = BoxMesh.new()
		fb.size = Vector3(0.24, 0.06, 0.24)
		_flag.mesh = fb
		_flag.material_override = _mat(Color("#B23A2E"))
		_flag.position = Vector3(0.0, _model_height + 0.03, 0.28)
		_flag.set_meta("model_mesh", true)
		visual.add_child(_flag)
		_add_collision_box(Vector3(0.0, 0.05, 0.0), Vector3(1.0, 0.1, 0.5))
		_add_snare_area()
		return
	var wood: Color = Color("#7A4B22")
	var dark: Color = Color("#4E2E18")
	# Тренога и натянутая тетива с каменным ядром.
	_add_box(visual, Vector3(-0.4, 0.45, 0.0), Vector3(0.1, 0.9, 0.1), dark, Vector3(0.0, 0.0, -14.0))
	_add_box(visual, Vector3(0.4, 0.45, 0.0), Vector3(0.1, 0.9, 0.1), dark, Vector3(0.0, 0.0, 14.0))
	_add_box(visual, Vector3(0.0, 0.9, 0.0), Vector3(1.0, 0.1, 0.1), wood)
	_string = _add_cylinder(visual, Vector3(0.0, 0.62, 0.06), 0.02, 0.62, Color("#D8C08A"), 6)
	_string.rotation_degrees = Vector3(0.0, 0.0, 0.0)
	var stone: MeshInstance3D = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.11
	sm.height = 0.2
	sm.radial_segments = 7
	sm.rings = 3
	stone.mesh = sm
	stone.material_override = _mat(Color("#8A8C8F"))
	stone.position = Vector3(0.0, 0.72, 0.14)
	visual.add_child(stone)
	# Указатель «взведён / снят».
	_flag = MeshInstance3D.new()
	var fb: BoxMesh = BoxMesh.new()
	fb.size = Vector3(0.24, 0.06, 0.24)
	_flag.mesh = fb
	_flag.material_override = _mat(Color("#B23A2E"))
	_flag.position = Vector3(0.0, 0.07, 0.55)
	visual.add_child(_flag)
	_add_collision_box(Vector3(0.0, 0.05, 0.0), Vector3(1.0, 0.1, 0.5))
	_add_snare_area()


func _add_snare_area() -> void:
	_area = Area3D.new()
	_area.name = "SnareArea"
	var area_shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(1.6, 1.0, 1.6)
	area_shape.shape = box
	area_shape.position = Vector3(0.0, 0.5, 0.5)
	_area.add_child(area_shape)
	_area.collision_layer = 0
	_area.collision_mask = 1
	_area.monitorable = false
	add_child(_area)


# ---------------------------------------------------------------- Помощники

func _add_fire_cone(parent: Node3D, pos: Vector3, radius: float, height: float) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cone: CylinderMesh = CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = radius
	cone.height = height
	cone.radial_segments = 8
	cone.rings = 1
	mi.mesh = cone
	var fm: StandardMaterial3D = StandardMaterial3D.new()
	fm.albedo_color = Color("#FFB055")
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.emission_enabled = true
	fm.emission = Color("#FF7A1A")
	fm.emission_energy_multiplier = 2.2
	SurfaceTextures.make_matte(fm)
	mi.material_override = fm
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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


func _add_model(visual: Node3D, kind: String, target_height: float, by_width: bool = false) -> bool:
	if not MODEL_FILES.has(kind):
		return false
	var file: String = String(MODEL_FILES[kind])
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
	var k: float = target_height / maxf(box.size.y, 0.001)
	if by_width:
		k = target_height / maxf(maxf(box.size.x, box.size.z), 0.001)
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


func _mat(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	SurfaceTextures.make_matte(m)
	return m


func _add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = _mat(color)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color, segments: int = 8, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	mi.mesh = mesh
	mi.material_override = _mat(color)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_collision_box(pos: Vector3, size: Vector3) -> CollisionShape3D:
	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = pos
	add_child(col)
	return col


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	var d: Dictionary = {"prop_kind": prop_kind, "station": station_id, "armed": armed, "egg_timer": egg_timer}
	if _smelt != null:
		d["smelt"] = _smelt.get_save_data()
	return d


func load_save_data(data: Dictionary) -> void:
	if data.has("prop_kind"):
		prop_kind = String(data["prop_kind"])
	if data.has("station"):
		station_id = String(data["station"])
	if _smelt == null and (prop_kind == "smelter" or station_id == "smelter"):
		_smelt = Smelting.new()
	if data.has("armed"):
		armed = bool(data["armed"])
		_update_flag()
	if data.has("egg_timer"):
		egg_timer = maxf(0.0, float(data["egg_timer"]))
	if _smelt != null and data.get("smelt") is Dictionary:
		_smelt.load_save_data(data["smelt"])
