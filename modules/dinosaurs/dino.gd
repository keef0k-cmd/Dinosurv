extends Creature
## Динозавр (этапы 43.2–43.3). Наследует Creature: вид и параметры приходят из
## data/dinosaurs/dinosaurs_data.gd, модель — через BeastVisual (ключ = species;
## пока файла модели нет — фолбэк на процедурную фигурку).
## Q91: при dino_behaviors.AGGRESSION_ENABLED = false hostile всегда false,
## хищник безобидный.

const BEHAVIORS_PATH: String = "res://data/dinosaurs/dino_behaviors.gd"
const DINOS_PATH: String = "res://data/dinosaurs/dinosaurs_data.gd"
const TAME_CHANCE: float = 0.3
const TAME_FOLLOW_MAX: float = 15.0
const TAME_FOLLOW_NEAR: float = 4.0
const TAME_FOE_RADIUS: float = 11.0
const SCAN_CACHE_MS: int = 750
const HOOK_PERIOD: float = 10.0
const CREATURE_CACHE_MS: int = 2500

static var _aggression_flag: int = -1
static var _species_cache: Dictionary = {}
static var _behaviors_cache: Dictionary = {}
static var _foe_cache: Array = []
static var _foe_cache_ms: int = -1
static var _dino_cache: Array = []
static var _dino_cache_ms: int = -1
static var _creature_cache: Array = []
static var _creature_cache_ms: int = -1

var _profile: String = "herd"
var _beh: Dictionary = {}
var _is_leader: bool = false
var _leader: Node3D = null
var _gather_timer: float = 0.0
var _leader_scan_timer: float = 0.0
var _hooked_ids: Dictionary = {}
var _danger: bool = false
var _carcass_pos: Vector3 = Vector3.ZERO
var _has_carcass: bool = false
var _scan_timer: float = 0.0
var _feeding: float = 0.0
var _village: Node3D = null
var _village_timer: float = 0.0
var _village_logged: String = ""
var _village_arrived: bool = false
var tamed: bool = false
var tame_owner: Node3D = null
var ridden: bool = false
var angry_at_player: bool = false
var _tame_check_timer: float = 0.0
var _egg_day: int = -1
var _egg_interval: int = 1
var _egg_item: StringName = &"dino_egg"


func _ready() -> void:
	if not _aggression_enabled():
		hostile = false
	add_to_group("dinosaur")
	# RaidManager._sync_scene_creatures паркует зверей не из списка эпохи, а динозавры
	# живут во всех эпохах (ERA_ANY, Q59); метка не даёт его усыпить.
	set_meta("origin_epoch_parked", true)
	_load_profile()
	super._ready()
	if _profile == "herd":
		_is_leader = bool(get_meta("herd_leader", false))
		_resolve_leader()
	elif _profile == "predator":
		attack_interval = float(_beh.get("attack_interval", attack_interval))
	elif _profile == "flyer":
		var ch: float = float(_beh.get("cruise_height", 14.0))
		global_position.y = Terrain.height_at(global_position.x, global_position.z) + ch
	elif _profile == "scavenger":
		if Events != null:
			Events.creature_killed.connect(_on_creature_killed)


func _load_profile() -> void:
	var d: Dictionary = _species_entry()
	var t: String = String(d.get("type", "herbivore"))
	match t:
		"predator":
			_profile = "predator"
		"scavenger":
			_profile = "scavenger"
		"flyer":
			_profile = "flyer"
		_:
			_profile = "herd"
	var all_b: Dictionary = _load_behaviors()
	var p: Variant = all_b.get(_profile, null)
	_beh = {}
	if typeof(p) == TYPE_DICTIONARY:
		_beh = p as Dictionary


func _species_entry() -> Dictionary:
	if _species_cache.is_empty():
		var s: Script = load(DINOS_PATH) as Script
		if s != null:
			var inst: RefCounted = s.new() as RefCounted
			if inst != null and inst.has_method("get_dinosaurs"):
				var d: Variant = inst.call("get_dinosaurs")
				if typeof(d) == TYPE_DICTIONARY:
					_species_cache = d as Dictionary
	var e: Variant = _species_cache.get(String(species), null)
	if typeof(e) == TYPE_DICTIONARY:
		return e as Dictionary
	return {}


func _load_behaviors() -> Dictionary:
	if _behaviors_cache.is_empty():
		var s: Script = load(BEHAVIORS_PATH) as Script
		if s != null:
			var inst: RefCounted = s.new() as RefCounted
			if inst != null and inst.has_method("get_behaviors"):
				var b: Variant = inst.call("get_behaviors")
				if typeof(b) == TYPE_DICTIONARY:
					_behaviors_cache = b as Dictionary
	return _behaviors_cache


func _aggression_enabled() -> bool:
	if _aggression_flag >= 0:
		return _aggression_flag == 1
	var s: Script = load(BEHAVIORS_PATH) as Script
	var on: bool = false
	if s != null:
		on = bool(s.get_script_constant_map().get("AGGRESSION_ENABLED", false))
	_aggression_flag = 1 if on else 0
	return on


func _physics_process(delta: float) -> void:
	if not _alive:
		return
	if _attack_timer > 0.0:
		_attack_timer -= delta
	var player: Actor = _update_far_player_state(delta)
	var dist: float = INF
	if player != null and is_instance_valid(player):
		dist = global_position.distance_to(player.global_position)
	var throttle: bool = _far_from_player and not _anim_busy()
	if throttle:
		_far_anim_acc += delta
	else:
		_far_anim_acc = 0.0
	if tamed and tame_owner != null and is_instance_valid(tame_owner):
		_tick_tamed(delta)
	else:
		match _profile:
			"herd":
				_tick_herd(delta)
			"predator":
				_tick_predator(player, dist, delta)
			"scavenger":
				_tick_scavenger(delta)
			_:
				_wander(delta)
	if _profile == "flyer":
		_fly_vertical(delta)
		apply_knockback(delta)
		move_and_slide()
		update_movement_feel(delta)
		_dino_anim(delta, throttle)
		return
	if player == null or not is_instance_valid(player):
		move_and_slide()
		_settle_ground()
		_dino_anim(delta, false)
		return
	apply_knockback(delta)
	apply_gravity(delta)
	move_and_slide()
	update_movement_feel(delta)
	_settle_ground()
	_dino_anim(delta, throttle)


func _dino_anim(delta: float, throttle: bool) -> void:
	if throttle and _far_anim_acc < FAR_ANIM_INTERVAL:
		return
	var dt: float = _far_anim_acc if throttle else delta
	if throttle:
		_far_anim_acc = 0.0
	_update_creature_anim(dt)
	if throttle and _anim != null and is_instance_valid(_anim) and not _anim_missing and _anim.is_playing():
		_anim.pause()


func _exit_tree() -> void:
	if _profile == "scavenger" and Events != null:
		if Events.creature_killed.is_connected(_on_creature_killed):
			Events.creature_killed.disconnect(_on_creature_killed)
	super._exit_tree()


func _retrieve_ground() -> void:
	if _profile == "flyer":
		return
	super._retrieve_ground()


# ---------------------------------------------------------------- Приручение

func tame_with_meat(player: Node3D) -> bool:
	if tamed or not is_alive():
		return false
	var chance: float = TAME_CHANCE
	if player.has_method("get_modifier_total"):
		chance += float(player.get_modifier_total("tame_chance_plus"))
	chance = clampf(chance, 0.0, 0.9)
	if randf() < chance:
		tamed = true
		tame_owner = player
		angry_at_player = false
		hostile = false
		remove_from_group("hostile_creature")
		add_to_group("friendly_creature")
		_target = null
		_home = global_position
		_tame_check_timer = 0.0
		_egg_day = WorldClock.get_day() if WorldClock != null else -1
		return true
	angry_at_player = true
	return false


func _tick_tamed(delta: float) -> void:
	if tame_owner == null or not is_instance_valid(tame_owner):
		_wander(delta)
		return
	_tick_tamed_egg()
	if _tame_check_timer > 0.0:
		_tame_check_timer -= delta
	if ridden:
		return
	var foe: Actor = _find_tamed_foe()
	if foe != null:
		_target = foe
		var to_foe: Vector3 = foe.global_position - global_position
		to_foe.y = 0.0
		var fd: float = to_foe.length()
		if fd <= attack_range:
			_face(foe.global_position, delta)
			_bite_foe(foe)
			move_horizontal(Vector3.ZERO, delta)
			return
		if fd > 0.01:
			_face(foe.global_position, delta)
			move_horizontal(to_foe / fd, delta, float(_beh.get("follow_speed_mult", 1.05)))
		return
	_target = null
	var to_owner: Vector3 = tame_owner.global_position - global_position
	to_owner.y = 0.0
	var d: float = to_owner.length()
	if d > TAME_FOLLOW_MAX:
		if d > 0.01:
			move_horizontal(to_owner / d, delta, float(_beh.get("follow_speed_mult", 1.05)))
		return
	if d > TAME_FOLLOW_NEAR:
		if _tame_check_timer <= 0.0:
			_tame_check_timer = 1.0
			_home = tame_owner.global_position
			_pick_wander_target()
		if d > 0.01:
			move_horizontal(to_owner / d, delta, 0.45)
		return
	_wander(delta)


func _bite_foe(foe: Actor) -> void:
	if damage <= 0.0 or _attack_timer > 0.0:
		return
	if foe == null or not is_instance_valid(foe):
		return
	_attack_timer = attack_interval
	play_attack_anim()
	_play_attack_anim_ext()
	_play_sound(_sound_key(), -4.0)
	if foe.has_method("take_damage"):
		foe.call("take_damage", damage, self)
		return
	var n: Variant = foe.get("needs")
	if n != null and n.has_method("damage"):
		n.call("damage", damage)


func _foe_candidates() -> Array:
	var now: int = Time.get_ticks_msec()
	if _foe_cache_ms >= 0 and now - _foe_cache_ms < SCAN_CACHE_MS:
		return _foe_cache
	if get_tree() == null:
		return []
	var fresh: Array = []
	for group in ["hostile_creature", "npc"]:
		for n in get_tree().get_nodes_in_group(group):
			if n == null or not is_instance_valid(n) or not (n is Actor) or not (n is Node3D):
				continue
			if fresh.has(n):
				continue
			fresh.append(n)
	_foe_cache = fresh
	_foe_cache_ms = now
	return _foe_cache


func _find_tamed_foe() -> Actor:
	if get_tree() == null:
		return null
	var radius: float = TAME_FOE_RADIUS
	var best: Actor = null
	var best_d: float = radius * radius
	for n in _foe_candidates():
		if n == null or not is_instance_valid(n) or n == self or n == tame_owner:
			continue
		if not (n is Actor) or not (n is Node3D):
			continue
		if n.get("tamed") == true:
			continue
		var foe: Actor = n as Actor
		if foe is Npc:
			if not (foe as Npc).is_hostile_now():
				continue
		elif foe is Creature:
			if not (foe as Creature)._is_hostile_now():
				continue
		elif foe.get("hostile") != true:
			continue
		if not _foe_alive(foe):
			continue
		var d: Vector3 = (foe as Node3D).global_position - global_position
		d.y = 0.0
		var ds: float = d.length_squared()
		if ds <= best_d:
			best_d = ds
			best = foe
	return best


func _foe_alive(foe: Actor) -> bool:
	if foe is Creature:
		return (foe as Creature).is_alive()
	if foe is Npc:
		return (foe as Npc).is_alive()
	var h: Variant = foe.get("health")
	return float(h) > 0.0 if h != null else true


func _tick_tamed_egg() -> void:
	if WorldClock == null:
		return
	var day: int = WorldClock.get_day()
	if _egg_day < 0:
		_egg_day = day
		return
	if day - _egg_day < _egg_interval:
		return
	if tame_owner == null or not is_instance_valid(tame_owner):
		return
	var inv: Variant = tame_owner.get("inventory")
	if inv == null or not (inv is InventoryComponent):
		return
	var inventory: InventoryComponent = inv as InventoryComponent
	if not inventory.can_add(_egg_item, 1):
		return
	if inventory.add_item(_egg_item, 1):
		_egg_day = day
		if tame_owner != null and is_instance_valid(tame_owner) and tame_owner.has_method("add_xp"):
			tame_owner.add_xp(&"dino_keeping", 2.0)
		var extra: float = 0.0
		if tame_owner != null and is_instance_valid(tame_owner) and tame_owner.has_method("get_modifier_total"):
			extra = float(tame_owner.get_modifier_total("egg_extra_chance"))
		if extra > 0.0 and randf() < extra and inventory.can_add(_egg_item, 1):
			inventory.add_item(_egg_item, 1)


# ---------------------------------------------------------------- Стадо

func _leader_valid() -> bool:
	if _leader == null or not is_instance_valid(_leader):
		return false
	if _leader.is_queued_for_deletion():
		return false
	if _leader.has_method("is_alive") and not bool(_leader.call("is_alive")):
		return false
	return true


func _dino_nodes() -> Array:
	var now: int = Time.get_ticks_msec()
	if _dino_cache_ms >= 0 and now - _dino_cache_ms < SCAN_CACHE_MS:
		return _dino_cache
	if get_tree() == null:
		return []
	var fresh: Array = []
	for n in get_tree().get_nodes_in_group("dinosaur"):
		if n == null or not is_instance_valid(n) or not (n is Node3D):
			continue
		fresh.append(n)
	_dino_cache = fresh
	_dino_cache_ms = now
	return _dino_cache


func _dino_alive(n: Node) -> bool:
	if n is Creature:
		return (n as Creature).is_alive()
	return true


func _resolve_leader() -> void:
	if _is_leader:
		_leader = self
		return
	if _leader != null and _leader != self and _leader_valid():
		return
	if get_tree() == null:
		return
	var mine: String = String(species)
	var best: Node3D = self
	var best_id: int = get_instance_id()
	for n in _dino_nodes():
		if n == self or not is_instance_valid(n) or not (n is Node3D):
			continue
		var other: Node3D = n as Node3D
		if String(other.get("species")) != mine:
			continue
		if other.is_queued_for_deletion():
			continue
		if not _dino_alive(other):
			continue
		if bool(other.get_meta("herd_leader", false)):
			_leader = other
			return
		var oid: int = other.get_instance_id()
		if oid < best_id:
			best = other
			best_id = oid
	if best == self:
		_is_leader = true
		_leader = self
		set_meta("herd_leader", true)
	else:
		_leader = best


func _predator_near() -> bool:
	if get_tree() == null:
		return false
	var r: float = maxf(sight_radius, 1.0)
	for n in _dino_nodes():
		if n == self or not is_instance_valid(n) or not (n is Node3D):
			continue
		var pv: Variant = n.get("_profile")
		if pv == null or String(pv) != "predator":
			continue
		if not _dino_alive(n):
			continue
		if global_position.distance_squared_to((n as Node3D).global_position) <= r * r:
			return true
	return false


func _tick_herd(delta: float) -> void:
	_gather_timer -= delta
	if _gather_timer <= 0.0:
		_gather_timer = float(_beh.get("gather_interval", 4.0))
		_leader_scan_timer = _gather_timer
		_resolve_leader()
		_danger = _predator_near()
	if _is_leader or not _leader_valid():
		_leader_scan_timer -= delta
		if _leader_scan_timer <= 0.0:
			_leader_scan_timer = float(_beh.get("gather_interval", 4.0))
			_resolve_leader()
		if _is_leader or not _leader_valid():
			_wander(delta)
			return
	var d3: Vector3 = _leader.global_position - global_position
	d3.y = 0.0
	var dist: float = d3.length()
	var gr: float = float(_beh.get("gather_radius", 18.0))
	var limit: float = gr * float(_beh.get("danger_radius_mult", 0.55)) if _danger else gr
	if dist > limit and dist > 0.01:
		var mult: float = float(_beh.get("flee_speed_mult", 1.35)) if _danger else float(_beh.get("follow_speed_mult", 1.15))
		move_horizontal(d3 / dist, delta, mult)
		return
	_home = _leader.global_position
	_wander(delta)


# ---------------------------------------------------------------- Хищник

func _tick_predator(player: Actor, dist: float, delta: float) -> void:
	var aggressive_now: bool = _aggression_enabled() and bool(_beh.get("aggressive", false)) and hostile
	if not aggressive_now and not hostile:
		if _tick_village(delta):
			return
	if player == null or not is_instance_valid(player):
		_wander(delta)
		return
	var lose: float = float(_beh.get("lose_radius", 28.0))
	var sight: float = maxf(sight_radius, float(_beh.get("notice_radius", 16.0)))
	if dist > lose:
		_target = null
		_wander(delta)
		return
	if dist > sight and _target == null:
		_wander(delta)
		return
	_target = player
	if aggressive_now:
		var ar: float = float(_beh.get("attack_range", attack_range))
		if dist <= ar:
			_face(player.global_position, delta)
			_attack(player)
			move_horizontal(Vector3.ZERO, delta)
			return
		var da: Vector3 = player.global_position - global_position
		da.y = 0.0
		if da.length_squared() > 0.001:
			move_horizontal(da.normalized(), delta, float(_beh.get("chase_speed_mult", 1.15)))
			_face(player.global_position, delta)
		return
	var watch: float = sight * float(_beh.get("watch_mult", 0.5))
	var stop: float = float(_beh.get("watch_stop", 0.3))
	if dist > watch + stop:
		var dir: Vector3 = player.global_position - global_position
		dir.y = 0.0
		if dir.length_squared() > 0.001:
			move_horizontal(dir.normalized(), delta, 1.0)
	else:
		move_horizontal(Vector3.ZERO, delta)
	_face(player.global_position, delta)


func _tick_village(delta: float) -> bool:
	if _village != null and not is_instance_valid(_village):
		_village = null
		_village_logged = ""
		_village_arrived = false
	_village_timer -= delta
	if _village == null or _village_timer <= 0.0:
		_village_timer = float(_beh.get("village_rescan", 5.0))
		var old: Node3D = _village
		if ForeignVillages != null:
			var nv: Variant = ForeignVillages.get_nearest(global_position)
			if nv != null and is_instance_valid(nv) and nv is Node3D:
				_village = nv as Node3D
		if _village != old:
			_village_logged = ""
			_village_arrived = false
	if _village == null:
		return false
	if not _village.has_method("get_center") or not _village.has_method("get_radius"):
		return false
	var vid: String = str(_village.get("village_id"))
	if vid != _village_logged:
		_village_logged = vid
		print("Dino: %s идёт к деревне %s" % [name, vid])
	var center: Vector3 = _village.call("get_center")
	var radius: float = float(_village.call("get_radius"))
	var dvec: Vector3 = center - global_position
	dvec.y = 0.0
	var d: float = dvec.length()
	var margin: float = float(_beh.get("village_stop_margin", 4.0))
	if d > radius + margin:
		_village_arrived = false
		if d > 0.01:
			move_horizontal(dvec / d, delta, float(_beh.get("village_speed_mult", 0.7)))
		return true
	if not _village_arrived:
		_village_arrived = true
		_home = global_position
		wander_radius = minf(wander_radius, maxf(radius * 0.25, 4.0))
		_pick_wander_target()
	_wander(delta)
	if d < radius + margin * 0.5 and d > 0.01:
		move_horizontal(-dvec / d, delta, float(_beh.get("village_keep_out_speed_mult", 0.5)))
	return true


# ---------------------------------------------------------------- Падальщик

func _on_creature_killed(_creature_id: StringName, killer: Node) -> void:
	if _profile != "scavenger" or not _alive:
		return
	if killer == null or not is_instance_valid(killer) or not (killer is Node3D):
		return
	_set_carcass((killer as Node3D).global_position)


func _on_any_creature_died(c: Creature) -> void:
	if _profile != "scavenger" or not _alive:
		return
	if c == null or not is_instance_valid(c) or c == self:
		return
	var p: Vector3 = c.global_position if c.is_inside_tree() else c.position
	_set_carcass(p)


func _set_carcass(p: Vector3) -> void:
	if _feeding > 0.0:
		return
	if global_position.distance_to(p) > float(_beh.get("carcass_radius", 28.0)):
		return
	if _has_carcass and _carcass_pos.distance_to(p) < 3.0:
		return
	_carcass_pos = p
	_has_carcass = true


func _hook_creatures() -> void:
	if get_tree() == null:
		return
	var cb: Callable = Callable(self, "_on_any_creature_died")
	for id in _hooked_ids.keys():
		if not is_instance_id_valid(int(id)):
			_hooked_ids.erase(id)
			continue
		var old_obj: Object = instance_from_id(int(id))
		if old_obj == null or not is_instance_valid(old_obj):
			_hooked_ids.erase(id)
			continue
		if not old_obj.has_signal("died") or not old_obj.is_connected("died", cb):
			_hooked_ids.erase(id)
	for n in _creature_nodes():
		if n == self or not is_instance_valid(n):
			continue
		var nid: int = n.get_instance_id()
		if not n.has_signal("died"):
			continue
		if n.is_connected("died", cb):
			_hooked_ids[nid] = true
			continue
		if n.connect("died", cb) == OK:
			_hooked_ids[nid] = true


func _creature_nodes() -> Array:
	var now: int = Time.get_ticks_msec()
	if _creature_cache_ms >= 0 and now - _creature_cache_ms < CREATURE_CACHE_MS:
		return _creature_cache
	if get_tree() == null:
		return []
	var fresh: Array = []
	for n in get_tree().get_nodes_in_group("creature"):
		if n == null or not is_instance_valid(n):
			continue
		fresh.append(n)
	_creature_cache = fresh
	_creature_cache_ms = now
	return _creature_cache


func _tick_scavenger(delta: float) -> void:
	_scan_timer -= delta
	if _scan_timer <= 0.0:
		_scan_timer = HOOK_PERIOD
		_hook_creatures()
	if _feeding > 0.0:
		_feeding -= delta
		move_horizontal(Vector3.ZERO, delta)
		if _feeding <= 0.0:
			_has_carcass = false
			_carcass_pos = Vector3.ZERO
		return
	if not _has_carcass:
		_wander(delta)
		return
	var dir: Vector3 = _carcass_pos - global_position
	dir.y = 0.0
	var d: float = dir.length()
	if d <= float(_beh.get("eat_radius", 1.6)):
		_feeding = float(_beh.get("eat_time", 4.0))
		move_horizontal(Vector3.ZERO, delta)
		return
	if d > float(_beh.get("carcass_radius", 28.0)):
		_has_carcass = false
		_wander(delta)
		return
	move_horizontal(dir / d, delta, float(_beh.get("approach_speed_mult", 1.15)))


# ---------------------------------------------------------------- Летающий

func _fly_vertical(delta: float) -> void:
	var g: float = Terrain.height_at(global_position.x, global_position.z)
	var target_y: float = g + float(_beh.get("cruise_height", 14.0))
	var vy: float = clampf((target_y - global_position.y) * float(_beh.get("climb_gain", 1.2)), -float(_beh.get("climb_speed", 2.5)), float(_beh.get("climb_speed", 2.5)))
	velocity.y = move_toward(velocity.y, vy, float(_beh.get("climb_accel", 6.0)) * delta)
