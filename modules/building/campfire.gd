class_name Campfire
extends Interactable
## Костёр. Строит модель, огонь, свет и коллизию сам.
## E — разжечь или подкинуть дров (тратит 1 древесину). Горит, пока есть топливо.

const BuildData := preload("res://data/build/build_data.gd")
const CookingData = preload("res://data/crafting/cooking_data.gd")
const RepairHelper = preload("res://core/scripts/repair_helper.gd")
const COOK_TIME: float = CookingData.COOK_TIME
const COOK_STATION: String = CookingData.COOK_STATION
const COOK_EXTRA: Array = CookingData.COOK_EXTRA
const FUEL_ITEM: StringName = &"wood"

@export var fuel_per_wood: float = 60.0
@export var max_fuel: float = 300.0
@export var burn_per_second: float = 1.0
@export var heat_radius: float = 6.0
## Радиус, на котором слышно костёр (метры). Дальше звука нет.
@export var sound_radius: float = 18.0

var lit: bool = false
var fuel: float = 0.0
var hp: float = 0.0
var max_hp: float = 0.0

var _cook_queue: Array[StringName] = []
var _cook_time: float = 0.0

var _visual: Node3D = null
var _mats: Array = []
var _flame: Node3D = null
var _light: OmniLight3D = null
var _sound: AudioStreamPlayer3D = null
var _smoke: CPUParticles3D = null


func _ready() -> void:
	if display_name == "Объект":
		display_name = "Костёр"
	super._ready()
	add_to_group("campfire")
	add_to_group("build_piece")
	var element: Dictionary = BuildData.get_element(&"campfire")
	if not element.is_empty():
		hp = float(element.get("hp", 0.0))
		max_hp = hp
	_build_visual()
	_update_visual()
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
	var element: Dictionary = BuildData.get_element(&"campfire")
	var cost: Dictionary = element.get("cost", {})
	var new_hp: float = RepairHelper.try_repair(actor, cost, hp, max_hp)
	if new_hp >= 0.0:
		set_hp(new_hp)
		Events.interact_target_changed.emit(self)


func _collect_mats() -> void:
	_mats.clear()
	if _visual == null:
		return
	_collect_mesh_mats(_visual)


func _collect_mesh_mats(node: Node) -> void:
	if _flame != null and (node == _flame or _flame.is_ancestor_of(node)):
		return
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		for i in range(mi.mesh.get_surface_count()):
			var mat: StandardMaterial3D = mi.get_surface_override_material(i) as StandardMaterial3D
			if mat != null:
				_mats.append({"mat": mat, "color": mat.albedo_color})
	for child in node.get_children():
		_collect_mesh_mats(child)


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


func _process(delta: float) -> void:
	if not lit:
		return
	fuel = maxf(0.0, fuel - burn_per_second * delta)
	if fuel <= 0.0:
		lit = false
		_update_visual()
		return
	_tick_cook(delta)


func _tick_cook(delta: float) -> void:
	var left: float = delta
	while left > 0.0 and not _cook_queue.is_empty():
		var need: float = maxf(COOK_TIME, 0.01) - _cook_time
		var step: float = maxf(minf(left, need), 0.0)
		_cook_time += step
		left -= step
		if _cook_time >= COOK_TIME - 0.0001:
			_cook_time = 0.0
			_deliver_cook(_cook_queue.pop_front())
		else:
			break


func enqueue_cook(recipe_id: StringName, inventory, skills) -> String:
	var rec: Dictionary = RecipeDB.get_recipe(recipe_id)
	if rec.is_empty():
		return "Рецепт не найден"
	var st: String = RecipeDB.normalize_station(str(rec.get("station", "")))
	if st != "kitchen" and not COOK_EXTRA.has(recipe_id):
		return "Не та станция"
	if not lit:
		return "Костёр не горит"
	var reason: String = RecipeDB.get_block_reason(recipe_id, inventory, skills, COOK_STATION)
	if reason != "":
		return reason
	if inventory == null or not inventory.has_item(FUEL_ITEM, 1):
		return "Нужно дерево"
	inventory.remove_item(FUEL_ITEM, 1)
	var inputs: Dictionary = rec.get("inputs", {})
	for k in inputs.keys():
		inventory.remove_item(StringName(str(k)), int(inputs[k]))
	_cook_queue.append(recipe_id)
	Events.notice.emit("На костёр: %s" % str(rec.get("name", str(recipe_id))))
	return ""


func _deliver_cook(recipe_id: StringName) -> void:
	var rec: Dictionary = RecipeDB.get_recipe(recipe_id)
	var out: Dictionary = rec.get("output", {})
	var item_id: StringName = StringName(str(out.get("item", "")))
	var cnt: int = int(out.get("count", 1))
	var player = get_tree().get_first_node_in_group("player")
	var inv = player.get("inventory") if player != null else null
	if inv == null or item_id == &"":
		Events.notice.emit("Готово, но некому отдать: %s" % str(rec.get("name", str(recipe_id))))
		return
	inv.add_item(item_id, cnt)
	Events.recipe_crafted.emit(recipe_id, cnt)
	Events.notice.emit("Готово: %s" % str(rec.get("name", str(recipe_id))))


func is_lit() -> bool:
	return lit


func get_heat_radius() -> float:
	return heat_radius


func get_interaction_prompt(actor: Node = null) -> String:
	var wood: int = 0
	if actor != null and actor.inventory != null:
		wood = actor.inventory.get_count(FUEL_ITEM)
	var element: Dictionary = BuildData.get_element(&"campfire")
	var hint: String = RepairHelper.hint(hp, max_hp, element.get("cost", {}))
	if lit:
		if wood > 0 and fuel < max_fuel:
			return "ПКМ — жарка; с дровами в руке ПКМ — подкинуть дров: Костёр (дров в инвентаре: %d)%s" % [wood, hint]
		return "ПКМ — жарка; с дровами в руке ПКМ — подкинуть дров: Костёр (нужна древесина)%s" % hint
	if wood > 0 and fuel < max_fuel:
		return "ПКМ — жарка; с дровами в руке ПКМ — разжечь: Костёр (дров в инвентаре: %d)%s" % [wood, hint]
	return "ПКМ — жарка; с дровами в руке ПКМ — разжечь: Костёр (нужна древесина)%s" % hint


func _on_interact(actor: Node) -> void:
	if actor == null or actor.inventory == null:
		return
	var add_fuel: bool = true
	if actor.is_in_group("player"):
		var sel: String = ""
		if actor.has_method("get_selected_item_id"):
			sel = str(actor.call("get_selected_item_id"))
		add_fuel = Input.is_key_pressed(KEY_SHIFT) or sel == str(FUEL_ITEM)
		if not add_fuel:
			var menu: Node = get_tree().get_first_node_in_group("crafting_menu")
			if menu != null and menu.has_method("open_at_station"):
				menu.call("open_at_station", COOK_STATION, global_position, self)
				return
	if not add_fuel:
		return
	if fuel >= max_fuel:
		Events.action_failed.emit("Костёр уже полон")
		return
	if not actor.inventory.has_item(FUEL_ITEM, 1):
		Events.action_failed.emit("Нужна древесина для костра")
		return
	actor.inventory.remove_item(FUEL_ITEM, 1)
	fuel = minf(max_fuel, fuel + fuel_per_wood)
	if not lit:
		lit = true
		if actor.has_method("add_xp"):
			actor.add_xp(&"survival", 2.0)
		Events.notice.emit("Костёр разожжён")
	_update_visual()
	if lit:
		Events.campfire_lit.emit(self)


func _update_visual() -> void:
	if _flame != null:
		_flame.visible = lit
	if _light != null:
		_light.light_energy = 2.2 if lit else 0.0
	if _smoke != null:
		_smoke.emitting = lit
	_update_sound()


## Петля костра: играет, пока горит, и только пока в радиусе слышимости есть слушатель.
func _update_sound() -> void:
	if _sound == null:
		return
	_sound.max_distance = sound_radius
	if _sound.stream == null:
		return
	if lit and not _sound.playing:
		_sound.play()
	elif not lit and _sound.playing:
		_sound.stop()


## На выходе из дерева останавливаем петлю: иначе поток костра «висит» в памяти.
func _exit_tree() -> void:
	if _sound != null:
		_sound.stop()
		_sound.stream = null
		if _sound.is_inside_tree():
			remove_child(_sound)
		_sound.queue_free()
		_sound = null


const FIRE_MATS: Array[String] = ["FF5722", "FFCC88", "FFEB3B"]


func _spawn_model() -> Node3D:
	var model: Node3D = Node3D.new()
	model.name = "CampfireModel"
	var scene: PackedScene = load("res://assets/models/props/campfire.glb") as PackedScene
	if scene == null:
		return model
	var src: Node3D = scene.instantiate() as Node3D
	var mi_list: Array = src.find_children("*", "MeshInstance3D", true, false)
	var am: ArrayMesh = null
	if not mi_list.is_empty():
		var first_mi: MeshInstance3D = mi_list[0] as MeshInstance3D
		if first_mi != null:
			am = first_mi.mesh as ArrayMesh
	if am == null:
		src.free()
		return model
	var body_mi: MeshInstance3D = MeshInstance3D.new()
	body_mi.name = "CampfireBody"
	var fire_mi: MeshInstance3D = MeshInstance3D.new()
	fire_mi.name = "campfire"
	fire_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var body_mesh: ArrayMesh = ArrayMesh.new()
	var fire_mesh: ArrayMesh = ArrayMesh.new()
	var pending: Array = []
	for i in range(am.get_surface_count()):
		var src_mat: StandardMaterial3D = am.surface_get_material(i) as StandardMaterial3D
		if src_mat == null:
			continue
		var fire: bool = FIRE_MATS.has(src_mat.resource_name)
		var target: ArrayMesh = fire_mesh if fire else body_mesh
		var mat: StandardMaterial3D = src_mat.duplicate() as StandardMaterial3D
		SurfaceTextures.make_matte(mat)
		if fire:
			mat.emission_enabled = true
			mat.emission = Color("#FF7A1A")
			mat.emission_energy_multiplier = 1.6
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var si: int = target.get_surface_count()
		target.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, am.surface_get_arrays(i))
		pending.append([fire, si, mat])
	body_mi.mesh = body_mesh
	if fire_mesh.get_surface_count() > 0:
		fire_mi.mesh = fire_mesh
	else:
		fire_mi.free()
		fire_mi = null
	for entry in pending:
		var mi: MeshInstance3D = fire_mi if bool(entry[0]) else body_mi
		if mi != null:
			mi.set_surface_override_material(int(entry[1]), entry[2])
	model.add_child(body_mi)
	if fire_mi != null:
		model.add_child(fire_mi)
	src.free()
	var b: Array = _model_bounds(model, Transform3D.IDENTITY, AABB(), false)
	var box: AABB = b[0]
	var width: float = maxf(box.size.x, box.size.z)
	var k: float = 1.05 / width if width > 0.0 else 1.0
	var center: Vector3 = box.position + box.size * 0.5
	model.scale = Vector3.ONE * k
	model.position = Vector3(-center.x * k, -box.position.y * k, -center.z * k)
	return model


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


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	_visual = visual

	var model: Node3D = _spawn_model()
	visual.add_child(model)
	_flame = model.get_node_or_null("campfire") as Node3D

	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, 0.9, 0.0)
	_light.light_color = Color("#FFB066")
	_light.light_energy = 2.2
	_light.omni_range = 8.0
	_light.omni_attenuation = 1.4
	_light.shadow_enabled = false
	visual.add_child(_light)

	_smoke = CPUParticles3D.new()
	_smoke.name = "Smoke"
	_smoke.amount = 12
	_smoke.lifetime = 1.6
	_smoke.gravity = Vector3(0.0, 0.6, 0.0)
	_smoke.direction = Vector3(0.0, 1.0, 0.0)
	_smoke.spread = 12.0
	_smoke.initial_velocity_min = 0.35
	_smoke.initial_velocity_max = 0.7
	_smoke.scale_amount_min = 0.20
	_smoke.scale_amount_max = 0.45
	_smoke.color = Color(0.55, 0.55, 0.55, 0.35)
	_smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_smoke.position = Vector3(0.0, 1.1, 0.0)
	_smoke.emitting = lit
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(0.35, 0.35)
	var smat: StandardMaterial3D = StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.albedo_color = Color(0.55, 0.55, 0.55, 0.35)
	smat = SurfaceTextures.make_matte(smat) as StandardMaterial3D
	q.material = smat
	_smoke.mesh = q
	visual.add_child(_smoke)

	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = 0.65
	shape.height = 0.8
	col.shape = shape
	col.position = Vector3(0.0, 0.4, 0.0)
	add_child(col)

	_sound = AudioStreamPlayer3D.new()
	_sound.name = "Sound"
	_sound.stream = Audio.get_stream(Audio.CAMPFIRE_KEY, true)
	_sound.bus = &"SFX"
	_sound.volume_db = -4.0
	_sound.unit_size = 4.0
	_sound.max_distance = sound_radius
	_sound.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_sound.position = Vector3(0.0, 0.6, 0.0)
	add_child(_sound)


func get_save_data() -> Dictionary:
	return {"fuel": fuel, "lit": lit, "hp": hp, "cook": {"queue": _cook_queue.duplicate(), "time": _cook_time}}


func load_save_data(data: Dictionary) -> void:
	fuel = float(data.get("fuel", 0.0))
	lit = bool(data.get("lit", false))
	var d = data.get("cook")
	if d is Dictionary:
		_cook_queue.clear()
		for q in d.get("queue", []):
			var rid: StringName = StringName(str(q))
			if not RecipeDB.get_recipe(rid).is_empty():
				_cook_queue.append(rid)
		var tv: Variant = d.get("time", 0.0)
		_cook_time = clampf(float(tv) if (tv is float or tv is int) else 0.0, 0.0, COOK_TIME)
	if data.has("hp"):
		var hp_raw: Variant = data.get("hp")
		if hp_raw is float or hp_raw is int:
			set_hp(float(hp_raw))
	_update_visual()
