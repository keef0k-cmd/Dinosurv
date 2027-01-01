class_name FishingSpot
extends Interactable

const STATE_IDLE: int = 0
const STATE_CHARGE: int = 1
const STATE_CAST: int = 2
const STATE_WAIT: int = 3
const STATE_BITE: int = 4
const STATE_COOLDOWN: int = 5
const CAST_TIME: float = 2.2
const COOLDOWN: float = 5.0
const MISS_COOLDOWN: float = 2.0
const CHARGE_TIME: float = 1.2
const BITE_WINDOW: float = 0.6
const HOOK_RADIUS: float = 3.0
const CHARGE_RANGE: float = 6.0
const CAST_MIN_DIST: float = 6.0
const CAST_MAX_DIST: float = 18.0
const BASE_CHANCE: float = 0.45
const NIGHT_BONUS: float = 0.08
const TIER_CHANCE_BONUS: float = 0.03
const TIER_DOUBLE_BONUS: float = 0.05
const TIER_RARE_BONUS: int = 5
const FISH_XP: float = 3.5
const LEGENDARY_CHANCE: float = 0.02
const LEGENDARY_WEIGHT_MULT: float = 1.6
const LEGENDARY_XP_MULT: float = 2.0
const CATCH_HOVER: float = 0.8
const CATCH_RISE: float = 0.5
const CATCH_TWEEN_TIME: float = 0.4
const CATCH_MODEL_SCALE: float = 0.35
const BAITS: Array = [
	{"id": &"bait_lure_3", "chance": 0.12, "rare": 9},
	{"id": &"bait_lure_2", "chance": 0.09, "rare": 5},
	{"id": &"bait_lure_1", "chance": 0.06, "rare": 2},
	{"id": &"bait_worm", "chance": 0.04, "rare": 0},
]
const SPECIES: Array = [
	{"id": &"fish_perch", "day": 50, "night": 35, "wmin": 0.2, "wmax": 1.2},
	{"id": &"fish_carp", "day": 28, "night": 18, "wmin": 0.5, "wmax": 3.0},
	{"id": &"fish_pike", "day": 14, "night": 15, "wmin": 0.8, "wmax": 5.0},
	{"id": &"fish_catfish", "day": 6, "night": 20, "wmin": 1.0, "wmax": 6.0},
	{"id": &"fish_tuna", "day": 2, "night": 3, "wmin": 2.0, "wmax": 12.0},
	{"id": &"fish_anglerfish", "day": 0, "night": 9, "wmin": 0.5, "wmax": 3.5},
]

var _state: int = STATE_IDLE
var _charge: float = 0.0
var _bait_chance: float = 0.0
var _bait_rare: int = 0
var _cast_dist: float = CAST_MIN_DIST
var _wait_time: float = 0.0
var _bite_time: float = 0.0
var _timer: float = 0.0
var _cooldown: float = 0.0
var _angler: Node = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	if display_name == "Объект":
		display_name = "Рыбное место"
	super._ready()
	_build_visual()
	_rng.randomize()
	set_process(false)


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	mesh_instance.name = "SpotMesh"
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = 1.1
	mesh.bottom_radius = 1.1
	mesh.height = 0.06
	mesh_instance.mesh = mesh
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.48, 0.52, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat = SurfaceTextures.make_matte(mat)
	mesh_instance.material_override = mat
	mesh_instance.position = Vector3(0.0, 0.03, 0.0)
	visual.add_child(mesh_instance)
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.name = "SpotShape"
	var cylinder: CylinderShape3D = CylinderShape3D.new()
	cylinder.radius = 1.1
	cylinder.height = 0.4
	shape.shape = cylinder
	add_child(shape)


func can_interact() -> bool:
	return true


func get_interaction_prompt(actor: Node = null) -> String:
	var inv: Variant = actor.get("inventory") if actor != null else null
	if inv == null or not inv.has_tool(&"rod"):
		return "Нужна удочка"
	match _state:
		STATE_CHARGE:
			return "Отпустите ПКМ — заброс"
		STATE_CAST:
			return "Заброс…"
		STATE_WAIT:
			return "Ждём поклёвки…"
		STATE_BITE:
			return "Клюёт! Жми ПКМ"
		STATE_COOLDOWN:
			return "Рыба ушла — подождите"
	return "ПКМ — держать и забросить"


func _on_interact(actor: Node) -> void:
	if actor == null or actor.get("inventory") == null:
		return
	if not actor.inventory.has_tool(&"rod"):
		Events.notice.emit("Нужна удочка")
		return
	if _state == STATE_BITE:
		if _distance_to(actor) <= HOOK_RADIUS:
			_resolve()
		return
	if _state != STATE_IDLE:
		return
	_angler = actor
	_charge = 0.0
	_set_state(STATE_CHARGE)
	set_process(true)
	Events.notice.emit("Держите ПКМ — замах")


func interact_release(actor: Node) -> void:
	if actor == null or _angler == null or actor != _angler:
		return
	if _state == STATE_CHARGE:
		_throw(actor)


func _throw(actor: Node) -> void:
	_cast_dist = lerpf(CAST_MIN_DIST, CAST_MAX_DIST, _charge)
	actor.inventory.use_tool(&"rod", 1, 1)
	_take_bait(actor)
	if actor.has_method("play_view_anim"):
		actor.play_view_anim(&"rod_cast")
	Events.notice.emit("Заброшено на %d м" % roundi(_cast_dist))
	_wait_time = _rng.randf_range(1.0, 3.0)
	_timer = CAST_TIME
	_set_state(STATE_CAST)


func _take_bait(actor: Node) -> void:
	_bait_chance = 0.0
	_bait_rare = 0
	var inv: InventoryComponent = actor.get("inventory") as InventoryComponent
	if inv == null:
		return
	for entry in BAITS:
		var bait_id: StringName = entry.get("id", &"") as StringName
		if inv.get_count(bait_id) <= 0:
			continue
		if not inv.remove_item(bait_id, 1):
			return
		_bait_chance = float(entry.get("chance", 0.0))
		_bait_rare = int(entry.get("rare", 0))
		return


func _process(delta: float) -> void:
	match _state:
		STATE_CHARGE:
			if not Input.is_action_pressed(&"interact"):
				_cancel()
				return
			_charge = minf(1.0, _charge + delta / CHARGE_TIME)
			Events.fishing_state.emit(_state, _charge)
			if _too_far():
				_cancel()
		STATE_CAST:
			_timer -= delta
			if _timer <= 0.0:
				_timer = 0.0
				_set_state(STATE_WAIT)
		STATE_WAIT:
			_timer += delta
			if _timer >= _wait_time:
				_bite()
		STATE_BITE:
			_bite_time -= delta
			if _bite_time <= 0.0:
				_miss()
			elif _too_far():
				_cancel()
		STATE_COOLDOWN:
			_cooldown = maxf(0.0, _cooldown - delta)
			if _cooldown <= 0.0:
				_charge = 0.0
				_set_state(STATE_IDLE)
				set_process(false)


func _set_state(new_state: int) -> void:
	_state = new_state
	Events.fishing_state.emit(_state, _charge)


func _bite() -> void:
	_bite_time = BITE_WINDOW
	_timer = 0.0
	_set_state(STATE_BITE)
	Events.fishing_bite.emit()
	Events.notice.emit("Клюёт! Жми ПКМ")
	if _angler != null and is_instance_valid(_angler) and _angler.has_method("play_view_anim"):
		_angler.play_view_anim(&"rod_hook")


func _miss() -> void:
	Events.notice.emit("Рыба ушла")
	_angler = null
	_charge = 0.0
	_cooldown = MISS_COOLDOWN
	_set_state(STATE_COOLDOWN)


func _cancel() -> void:
	if _angler != null and is_instance_valid(_angler) and _angler.has_method("play_view_anim"):
		_angler.play_view_anim(&"rod_stop")
	Events.notice.emit("Заброс отменён")
	_angler = null
	_charge = 0.0
	_set_state(STATE_IDLE)
	set_process(false)


func _distance_to(actor: Node) -> float:
	var body: Node3D = actor as Node3D
	if body == null:
		return 0.0
	return global_position.distance_to(body.global_position)


func _too_far() -> bool:
	if _angler == null or not is_instance_valid(_angler):
		return false
	return _distance_to(_angler) > CHARGE_RANGE


func _resolve() -> void:
	if _angler == null or not is_instance_valid(_angler):
		_angler = null
		_charge = 0.0
		_cooldown = COOLDOWN
		_set_state(STATE_COOLDOWN)
		return
	var tier: int = _rod_tier(_angler)
	var dist_bonus: int = roundi(_charge * 10.0)
	var chance: float = BASE_CHANCE + float(_angler.get_modifier_total("catch_chance"))
	if WorldClock.is_night():
		chance += NIGHT_BONUS
	chance += TIER_CHANCE_BONUS * float(maxi(tier - 1, 0))
	chance += _bait_chance
	chance = clampf(chance, 0.05, 0.95)
	if _rng.randf() > chance:
		Events.notice.emit("Пусто — рыба не клюнула")
		_angler = null
		_charge = 0.0
		_bait_chance = 0.0
		_bait_rare = 0
		_cooldown = COOLDOWN * 0.5
		_set_state(STATE_COOLDOWN)
		return
	var species_id: StringName = _pick_species(tier, dist_bonus + _bait_rare, WorldClock.is_night())
	var span: Vector2 = _weight_span(species_id)
	var weight: float = snappedf(_rng.randf_range(span.x, span.y), 0.1)
	var legendary: bool = _rng.randf() < LEGENDARY_CHANCE
	if legendary:
		weight = snappedf(minf(weight * LEGENDARY_WEIGHT_MULT, span.y * LEGENDARY_WEIGHT_MULT), 0.1)
	var double_chance: float = 0.15 + TIER_DOUBLE_BONUS * float(maxi(tier - 1, 0))
	var amount: int = 2 if _rng.randf() < double_chance else 1
	if not _angler.inventory.add_item(species_id, amount):
		Events.notice.emit("Инвентарь полон")
		_angler = null
		_charge = 0.0
		_bait_chance = 0.0
		_bait_rare = 0
		_cooldown = COOLDOWN
		_set_state(STATE_COOLDOWN)
		return
	if _angler.has_method("play_view_anim"):
		_angler.play_view_anim(&"rod_reel")
	_angler.add_xp(&"fishing", FISH_XP * LEGENDARY_XP_MULT if legendary else FISH_XP)
	var fish_name: String = ItemDB.get_item_name(species_id)
	var suffix: String = " ×%d" % amount if amount > 1 else ""
	if legendary:
		Events.notice.emit("Легендарная особь! %s %.1f кг%s" % [fish_name, weight, suffix])
	else:
		Events.notice.emit("Поймано: %s %.1f кг%s" % [fish_name, weight, suffix])
	_spawn_catch(species_id)
	Events.fishing_caught.emit(species_id, weight, legendary)
	_angler = null
	_charge = 0.0
	_bait_chance = 0.0
	_bait_rare = 0
	_cooldown = COOLDOWN
	_set_state(STATE_COOLDOWN)


func _weight_span(species_id: StringName) -> Vector2:
	for entry in SPECIES:
		if entry.get("id", &"") == species_id:
			return Vector2(float(entry.get("wmin", 0.2)), float(entry.get("wmax", 1.0)))
	return Vector2(0.2, 1.0)


func _spawn_catch(species_id: StringName) -> void:
	if not is_inside_tree():
		return
	var holder: Node3D = Node3D.new()
	holder.name = "Catch"
	var parent: Node = get_parent() if get_parent() != null else self
	parent.add_child(holder)
	holder.global_position = global_position + Vector3(0.0, CATCH_HOVER, 0.0)
	if ItemVisual.build(species_id, holder, CATCH_MODEL_SCALE) == null:
		holder.queue_free()
		return
	var start_y: float = holder.position.y
	var tween: Tween = holder.create_tween()
	tween.tween_property(holder, "position:y", start_y + CATCH_RISE, CATCH_TWEEN_TIME)
	tween.tween_property(holder, "position:y", start_y, CATCH_TWEEN_TIME)
	tween.tween_callback(holder.queue_free)


func _rod_tier(actor: Node) -> int:
	if actor == null or not is_instance_valid(actor):
		return 0
	var inv: InventoryComponent = actor.get("inventory") as InventoryComponent
	if inv == null:
		return 0
	var best: int = 0
	var all: Dictionary = inv.get_all()
	for key in all.keys():
		var item_id: StringName = StringName(key)
		if not ItemDB.is_tool(item_id) or ItemDB.get_tool_class(item_id) != &"rod":
			continue
		best = maxi(best, ItemDB.get_tool_tier(item_id))
	return best


func _pick_species(tier: int = 1, dist_bonus: int = 0, night: bool = false) -> StringName:
	var rare_bonus: int = TIER_RARE_BONUS * maxi(tier - 1, 0) + maxi(dist_bonus, 0)
	var weights: Array[int] = []
	var total: int = 0
	for entry in SPECIES:
		var weight: int = maxi(_species_weight(entry, night), 0)
		if weight > 0 and entry.get("id", &"") == &"fish_pike":
			weight += rare_bonus
		weights.append(weight)
		total += weight
	if total <= 0:
		return SPECIES[0].get("id", &"fish_perch") as StringName
	var roll: int = _rng.randi_range(1, total)
	var acc: int = 0
	for i in SPECIES.size():
		acc += weights[i]
		if roll <= acc:
			return SPECIES[i].get("id", &"fish_perch") as StringName
	return SPECIES[0].get("id", &"fish_perch") as StringName


func _species_weight(entry: Dictionary, night: bool) -> int:
	return int(entry.get("night" if night else "day", 0))
