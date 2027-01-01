class_name Creature
extends Actor
## Зверь. Может быть мирным (олень, мамонт) или враждебным (кабан, волк).
##
## Мирные спокойно бродят. Враждебные подходят и бьют.
## Всё поведение задано данными вида, поэтому новый зверь — это строка
## в creatures_data.gd плюс сцена с этим скриптом.

@export var species: StringName = &"deer"
@export var display_name: String = "Зверь"

@export_group("Добыча")
## Что падает с туши: {"meat": 2, "hide": 1}.
@export var drops: Dictionary = {"meat": 2}

@export_group("Бой")
@export var max_health: float = 40.0
@export var damage: float = 0.0
@export var attack_interval: float = 1.2
@export var attack_range: float = 1.6

@export_group("Поведение")
@export var hostile: bool = false
@export var sight_radius: float = 12.0
## Радиус, с которого враждебный зверь замечает игрока и бросается в атаку.
## (отдельно от «пугливости» мирных зверей — те пугаются в 2 раза ближе)
@export var aggro_radius: float = 8.0
@export var flee_speed_multiplier: float = 0.95
@export var wander_radius: float = 8.0
@export var beast_length: float = 0.9
@export var beast_height: float = 0.5
@export var beast_width: float = 0.45

const ATTACK_CLIPS: Array = ["Attack_Headbutt", "Attack_Kick", "Attack"]
const BIOME_LOOT: Dictionary = {
	"forest": 1.2,
	"grass": 1.1,
	"dirt": 1.05,
	"stone": 1.0,
	"river": 1.0,
	"water": 1.0,
	"sand": 0.85,
	"snow": 0.85,
}
const FAR_DISTANCE: float = 45.0
const FAR_PLAYER_TTL: float = 1.0
const FAR_ANIM_INTERVAL: float = 0.5

signal died(creature: Creature)
signal damaged(creature: Creature, amount: float)

var health: float = 40.0
var _alive: bool = true
var _home: Vector3 = Vector3.ZERO
var _wander_target: Vector3 = Vector3.ZERO
var _wander_timer: float = 0.0
var _attack_timer: float = 0.0
var _target: Actor = null
var _player_ref: Actor = null
var _anim: AnimationPlayer = null
var _anim_state: String = ""
var _anim_attack_left: float = 0.0
var _walk_phase: float = 0.0
var _anim_v: float = 0.0
var _anim_blend: float = 0.0
var _proc_anim: bool = false
var _animal: Node3D = null
var _body_rest_y: float = 0.0
var _body_rest_z: float = 0.0
var _body_rest_rot: Vector3 = Vector3.ZERO
var _legs: Array = []
var _anim_map: Dictionary = {}
var _anim_clips: Dictionary = {}
var _anim_missing: bool = false
var _anim_ready: bool = false
var _attack_tween: Tween = null
var _roar_timer: float = 8.0
var _step_timer: float = 0.0
var _sound_player: AudioStreamPlayer3D = null
var _step_player: AudioStreamPlayer3D = null
var _dry_try_ms: int = -100000
var _wander_retry_ms: int = -100000
var _far_from_player: bool = false
var _far_player_timer: float = 0.0
var _far_anim_acc: float = 0.0


func _ready() -> void:
	add_to_group("creature")
	add_to_group("saveable")
	if _is_hostile_now():
		add_to_group("hostile_creature")
	else:
		add_to_group("friendly_creature")
	if is_inside_tree():
		global_position.y = Terrain.height_at(global_position.x, global_position.z)
		if _is_wet_point(global_position.x, global_position.z):
			_relocate_to_dry()
	_home = global_position
	health = max_health
	_build_visual()
	_setup_creature_fx()
	_init_anim()
	_pick_wander_target()


## Враждебен ли зверь сейчас. В мирном режиме (GameRules.PEACEFUL_TESTING) все звери мирные.
func _is_hostile_now() -> bool:
	if GameRules != null and GameRules.is_peaceful():
		return false
	return hostile


## Полоска здоровья над зверем и ссылка на модель (для выпада при укусе).
func _setup_creature_fx() -> void:
	var h: float = BeastVisual.model_height(String(species))
	if h <= 0.0:
		h = beast_height
	var bar_height: float = maxf(h * 1.2, 1.0) + 0.35
	if _health_bar == null or not is_instance_valid(_health_bar):
		_health_bar = HealthBar3D.new()
		_health_bar.name = "HealthBar"
		add_child(_health_bar)
	_health_bar.position = Vector3(0.0, bar_height, 0.0)
	refresh_health_bar()
	if visual != null:
		_model_root = visual.find_child("Model", true, false) as Node3D
	if _sound_player == null or not is_instance_valid(_sound_player):
		_sound_player = AudioStreamPlayer3D.new()
		_sound_player.name = "BeastSound"
		_sound_player.bus = &"SFX"
		_sound_player.unit_size = 4.0
		_sound_player.max_distance = 35.0
		_sound_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		_sound_player.autoplay = false
		_sound_player.max_polyphony = 2
		add_child(_sound_player)
	if _step_player == null or not is_instance_valid(_step_player):
		_step_player = AudioStreamPlayer3D.new()
		_step_player.name = "BeastStep"
		_step_player.bus = &"SFX"
		_step_player.unit_size = 2.5
		_step_player.max_distance = 24.0
		_step_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		_step_player.autoplay = false
		add_child(_step_player)


func _exit_tree() -> void:
	for p in [_sound_player, _step_player]:
		var ap: AudioStreamPlayer3D = p as AudioStreamPlayer3D
		if ap != null and is_instance_valid(ap):
			ap.stop()
			ap.stream = null


func _init_anim() -> void:
	_anim = BeastVisual.find_anim(_model_root) if _model_root != null else null
	_anim_map = _model_root.get_meta("anim_map", {}) if _model_root != null else {}
	_anim_clips.clear()
	_anim_missing = false
	_anim_ready = false
	if _anim != null and is_instance_valid(_anim):
		for a in _anim.get_animation_list():
			var nm: String = String(a)
			if nm == "RESET":
				continue
			if not _anim_clips.has(nm):
				_anim_clips[nm] = nm
			var seg: String = nm.get_slice("|", nm.get_slice_count("|") - 1)
			if not _anim_clips.has(seg):
				_anim_clips[seg] = nm
	if _anim != null:
		_proc_anim = false
	else:
		_proc_anim = true
		if _model_root != null:
			_animal = _model_root.find_child("Animal", true, false) as Node3D
		if _animal != null:
			_body_rest_y = _animal.position.y
			_body_rest_z = _animal.position.z
			_body_rest_rot = _animal.rotation
		_legs.clear()
		if _model_root != null:
			for item in _model_root.get_meta("legs", []):
				var d: Dictionary = item as Dictionary
				var node: Node3D = d.get("node") as Node3D
				if node == null or not is_instance_valid(node):
					continue
				d["rest_rot"] = node.rotation
				d["axis_z"] = String(d.get("axis", "x")) == "z"
				_legs.append(d)
	_anim_v = 0.0
	_anim_blend = 0.0
	_anim_state = "Idle"
	_anim_ready = true
	_apply_state_anim()
	_roar_timer = randf_range(6.0, 14.0)


func get_health_current() -> float:
	return health


func get_health_max() -> float:
	return max_health


func _build_visual() -> void:
	if visual == null:
		return
	for child in visual.get_children():
		child.queue_free()
	BeastVisual.build(visual, body_color, String(species), beast_length, beast_height, beast_width)


# ---------------------------------------------------------------- Состояние

func is_alive() -> bool:
	return _alive


func get_health_ratio() -> float:
	if max_health <= 0.0:
		return 0.0
	return clampf(health / max_health, 0.0, 1.0)


func take_damage(amount: float, from: Node = null) -> void:
	if not _alive or amount <= 0.0:
		return
	health = maxf(0.0, health - amount)
	damaged.emit(self, amount)
	refresh_health_bar()
	flash_damage()
	if from is Node3D:
		push_from((from as Node3D).global_position, 2.5)

	if _is_hostile_now() and _target == null and is_instance_valid(from) and from is Actor:
		_target = from as Actor

	if health <= 0.0:
		_die(from)


func _die(killer: Node = null) -> void:
	_alive = false
	if is_inside_tree():
		_play_death_sound()
	if _attack_tween != null and is_instance_valid(_attack_tween):
		_attack_tween.kill()
	if killer != null:
		_grant_rewards(killer)
	died.emit(self)
	if not is_inside_tree():
		return
	var parent: Node = get_parent()
	if parent != null:
		parent.remove_child(self)
	queue_free()


## Опыт и добыча достаются убийце.
func _grant_rewards(killer: Node) -> void:
	if killer == null:
		return
	var loot_bonus: float = 1.0
	if killer.has_method("get_modifier_total"):
		loot_bonus += float(killer.get_modifier_total("loot_bonus"))
	if killer.has_method("add_xp"):
		var skill: StringName = &"combat" if hostile else &"hunting"
		var xp: float = maxf(1.0, max_health * 0.08)
		if killer.has_method("get_modifier_total"):
			xp *= 1.0 + float(killer.get_modifier_total("kill_xp_bonus"))
		killer.add_xp(skill, xp)
	if killer.has_method("collect_resource"):
		var has_knife: bool = not killer.has_method("has_tool") or bool(killer.has_tool(&"knife", 1))
		var skin_mult: float = 1.0
		if has_knife and killer is Actor:
			var actor: Actor = killer as Actor
			if actor.skills != null:
				skin_mult += 0.03 * float(actor.skills.get_level(&"skinning"))
		var skin_needed: bool = false
		var skinned: bool = false
		var biome: String = Terrain.biome_at_height(global_position.x, global_position.z, global_position.y)
		var biome_mult: float = float(BIOME_LOOT.get(biome, 1.0))
		for item in drops.keys():
			var key: String = String(item)
			var is_hide: bool = key == "hide" or key == "dino_hide" or key == "dried_hide"
			if is_hide and not has_knife:
				skin_needed = true
				continue
			var count: int = _loot_count(float(drops[item]), loot_bonus * (skin_mult if is_hide else 1.0), biome_mult)
			if count > 0:
				killer.collect_resource(StringName(key), count)
				if is_hide:
					skinned = true
		if skinned and killer.has_method("add_xp"):
			killer.add_xp(&"skinning", 2.0)
		if skin_needed:
			Events.notice.emit("Нужен нож, чтобы снять шкуру")
	var killed_id: StringName = species
	Events.notice.emit("Добыто: %s" % display_name)
	Events.creature_killed.emit(killed_id, killer)


## Количество добычи: целая часть сразу, дробный остаток — шансом;
## если в дропе задана целая единица, множитель её не обнуляет.
func _loot_count(raw: float, loot_bonus: float, biome_mult: float) -> int:
	var total: float = raw * loot_bonus * biome_mult
	var count: int = int(floor(total))
	if randf() < (total - float(count)):
		count += 1
	return maxi(1, count) if raw >= 1.0 else count


# ---------------------------------------------------------------- Мозги

func _physics_process(delta: float) -> void:
	if not _alive:
		return
	if _attack_timer > 0.0:
		_attack_timer -= delta

	var player: Actor = _update_far_player_state(delta)
	var dist_to_player: float = INF
	if player != null:
		dist_to_player = global_position.distance_to(player.global_position)
	var throttle: bool = _far_from_player and player != null and is_instance_valid(player) and not _anim_busy()
	if throttle:
		_far_anim_acc += delta
	else:
		_far_anim_acc = 0.0

	if player == null or not is_instance_valid(player):
		_wander(delta)
		move_and_slide()
		_settle_ground()
		_creature_anim(delta, throttle)
		return

	if _is_hostile_now():
		_act_hostile(player, dist_to_player, delta)
	else:
		_act_peaceful(player, dist_to_player, delta)

	apply_knockback(delta)
	apply_gravity(delta)
	move_and_slide()
	update_movement_feel(delta)
	_settle_ground()
	_creature_anim(delta, throttle)


func _update_far_player_state(delta: float) -> Actor:
	_far_player_timer -= delta
	if _far_player_timer > 0.0 and (_player_ref == null or is_instance_valid(_player_ref)):
		return _player_ref
	_far_player_timer = FAR_PLAYER_TTL
	var player: Actor = _find_player()
	_far_from_player = player == null or visual == null or not visual.visible or global_position.distance_to(player.global_position) > FAR_DISTANCE
	return player


func _anim_busy() -> bool:
	if _target != null and is_instance_valid(_target):
		return true
	return _anim_attack_left > 0.0


func _creature_anim(delta: float, throttle: bool) -> void:
	if throttle and _far_anim_acc < FAR_ANIM_INTERVAL:
		return
	var dt: float = _far_anim_acc if throttle else delta
	if throttle:
		_far_anim_acc = 0.0
	_update_creature_anim(dt)


func _retrieve_ground() -> void:
	if is_in_water() and Time.get_ticks_msec() - _dry_try_ms >= 400:
		_relocate_to_dry()
	if velocity.y > 0.0:
		return
	var ground: float = Terrain.height_at(global_position.x, global_position.z)
	if global_position.y < ground - 0.5:
		global_position.y = ground
		velocity.y = 0.0


func _settle_ground() -> void:
	if is_on_floor() and not is_in_water():
		return
	_retrieve_ground()


func _update_creature_anim(delta: float) -> void:
	var v: float = Vector2(velocity.x, velocity.z).length()
	_anim_v = lerpf(_anim_v, v, clampf(delta * 8.0, 0.0, 1.0))
	var state: String = "Idle"
	if _anim_v >= 0.15:
		state = "Walk" if _anim_v < move_speed * 0.6 else "Gallop"
	if state != _anim_state:
		_anim_state = state
		if _anim_attack_left <= 0.0:
			_apply_state_anim()
	if _anim_attack_left > 0.0:
		_anim_attack_left -= delta
		if _anim_attack_left <= 0.0:
			_apply_state_anim()
	elif _anim != null and is_instance_valid(_anim) and not _anim_missing and not _anim.is_playing():
		_apply_state_anim()
	if _proc_anim:
		_update_proc_anim(delta, _anim_v, state)
	_update_creature_sounds(delta, v, state)


func _anim_name(base: String) -> String:
	if _anim == null or not is_instance_valid(_anim) or not _anim_ready:
		return ""
	return String(_anim_clips.get(base, ""))


func _play_attack_anim_ext() -> void:
	if _anim_attack_left > 0.0:
		return
	for n in ATTACK_CLIPS:
		var clip: String = _anim_name(String(n))
		if clip == "" and _anim_map.has("Attack"):
			clip = _anim_name(String(_anim_map["Attack"]))
		if clip == "":
			continue
		_anim.play(clip)
		_anim_attack_left = maxf(0.2, _anim.get_animation(clip).length)
		return
	if _proc_anim and _animal != null and is_instance_valid(_animal):
		_anim_attack_left = 0.35
		if _attack_tween != null and is_instance_valid(_attack_tween):
			_attack_tween.kill()
		_attack_tween = create_tween()
		_attack_tween.tween_property(_animal, "position:z", _body_rest_z + 0.22, 0.09)
		_attack_tween.tween_property(_animal, "position:z", _body_rest_z, 0.18)


func _apply_state_anim() -> void:
	var an: String = _anim_name(_anim_state)
	if an == "" and _anim_map.has(_anim_state):
		an = _anim_name(String(_anim_map[_anim_state]))
	if an == "" and _anim_state == "Idle":
		an = _anim_name("Idle_2")
	if an == "" and _anim_state == "Idle":
		an = _anim_name("Idle_2_HeadLow")
	if an == "" and _anim_state == "Gallop":
		an = _anim_name("Run")
	if an == "":
		an = _anim_name("Walk")
	if an == "" and _anim_state == "Idle":
		an = _anim_name("Run")
	if an == "":
		_anim_missing = true
		return
	_anim_missing = false
	if _anim.is_playing() and _anim.current_animation == an:
		return
	var a: Animation = _anim.get_animation(an)
	if a != null and a.loop_mode != Animation.LOOP_LINEAR:
		a.loop_mode = Animation.LOOP_LINEAR
	_anim.play(an)


func _update_proc_anim(delta: float, v: float, state: String) -> void:
	if _animal == null or not is_instance_valid(_animal):
		return
	var attacking: bool = _anim_attack_left > 0.0
	var k: float = clampf(delta * 8.0, 0.0, 1.0)
	var freq: float = 2.8 / maxf(beast_height, 0.3)
	var amp: float = 0.02
	var roll: float = 0.04
	var amp_leg: float = clampf(0.4 * v / maxf(move_speed, 0.1), 0.0, 0.6)
	if state == "Gallop":
		freq *= 1.6
		amp = 0.04
		roll = 0.07
		amp_leg = 0.85
	_anim_blend = lerpf(_anim_blend, 0.0 if state == "Idle" else 1.0, k)
	if state != "Idle":
		_walk_phase += delta * maxf(v, 0.5) * freq
	var w: float = _anim_blend
	var bob: float = absf(sin(_walk_phase)) * amp * maxf(beast_height, 0.3)
	if not attacking:
		_animal.position.y = _body_rest_y + bob * w
		_animal.rotation.z = lerpf(_animal.rotation.z, _body_rest_rot.z + sin(_walk_phase) * roll * w, k)
		_animal.rotation.x = lerpf(_animal.rotation.x, _body_rest_rot.x + sin(_walk_phase * 2.0) * 0.03 * w, k)
	for item in _legs:
		var d1: Dictionary = item as Dictionary
		var n1: Node3D = d1.get("node") as Node3D
		if n1 == null or not is_instance_valid(n1):
			continue
		var rr1: Vector3 = d1.get("rest_rot", Vector3.ZERO)
		var off: float = 0.0 if bool(d1.get("front", false)) == bool(d1.get("left", false)) else PI
		var ang: float = sin(_walk_phase + off) * amp_leg * w
		if bool(d1.get("axis_z", false)):
			n1.rotation.z = rr1.z + ang
		else:
			n1.rotation.x = rr1.x + ang


func _sound_key() -> StringName:
	match String(species):
		"boar_angry":
			return &"boar"
		"cave_bear":
			return &"bear"
	return StringName(species)


func _stream_for(key: StringName) -> AudioStream:
	if not Audio.has_sound(key):
		return null
	var n: int = Audio.variant_count(key)
	var cands: Array = []
	for i in range(1, n + 1):
		var vk: StringName = StringName("%s_%d" % [String(key), i])
		if Audio.has_sound(vk):
			cands.append(vk)
	if cands.size() > 0:
		return Audio.get_stream(cands[randi() % cands.size()])
	return Audio.get_stream(key)


func _play_sound(key: StringName, volume_db: float = 0.0, pitch_lo: float = 0.92, pitch_hi: float = 1.08) -> void:
	if _sound_player == null or not is_instance_valid(_sound_player):
		return
	var stream: AudioStream = _stream_for(key)
	if stream == null:
		return
	_sound_player.stream = stream
	_sound_player.volume_db = volume_db
	_sound_player.pitch_scale = randf_range(pitch_lo, pitch_hi)
	_sound_player.play()


func _update_creature_sounds(delta: float, v: float, state: String) -> void:
	_roar_timer -= delta
	if _roar_timer <= 0.0:
		_roar_timer = randf_range(6.0, 14.0)
		if _alive and not is_queued_for_deletion():
			_play_sound(_sound_key(), -4.0, 0.95, 1.05)
	if v > 0.5 and is_on_floor():
		_step_timer -= delta
		if _step_timer <= 0.0:
			var interval: float = clampf(1.2 - v * 0.1, 0.25, 0.6)
			if state == "Gallop":
				interval *= 0.6
			_step_timer = interval
			_play_step_sound()
	else:
		_step_timer = 0.0


func _play_step_sound() -> void:
	if _step_player == null or not is_instance_valid(_step_player):
		return
	var stream: AudioStream = null
	if _anim_state == "Gallop":
		var rk: StringName = StringName("footstep_run_%d" % randi_range(1, 4))
		if Audio.has_sound(rk):
			stream = Audio.get_stream(rk)
	if stream == null:
		var gk: StringName = StringName("footstep_grass_%d" % randi_range(1, 10))
		if Audio.has_sound(gk):
			stream = Audio.get_stream(gk)
	if stream == null:
		stream = Audio.get_stream(&"footstep_grass")
	if stream == null:
		return
	_step_player.stream = stream
	_step_player.volume_db = -10.0
	_step_player.pitch_scale = randf_range(0.85, 1.1)
	_step_player.play()


func _play_death_sound() -> void:
	var key: StringName = _sound_key()
	if not Audio.has_sound(key):
		key = &"hit_flesh"
	var stream: AudioStream = _stream_for(key)
	if stream == null:
		return
	var host: Node = get_parent()
	if host == null or not is_inside_tree():
		return
	var p: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	p.stream = stream
	p.bus = &"SFX"
	p.unit_size = 4.0
	p.max_distance = 35.0
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p.pitch_scale = randf_range(0.85, 1.0)
	host.add_child(p)
	p.global_position = global_position + Vector3(0.0, 0.5, 0.0)
	p.play()
	p.finished.connect(p.queue_free)


func _act_hostile(player: Actor, dist: float, delta: float) -> void:
	# Убежал далеко — бросает погоню.
	if _target != null and dist > aggro_radius * 1.8:
		_target = null
	if dist <= aggro_radius or _target != null:
		_target = player
		if dist <= attack_range:
			_face(player.global_position, delta)
			_attack(player)
			move_horizontal(Vector3.ZERO, delta)
			return
		var dir: Vector3 = player.global_position - global_position
		dir.y = 0.0
		move_horizontal(dir.normalized(), delta)
		return
	_target = null
	_wander(delta)


func _act_peaceful(_player: Actor, _dist: float, delta: float) -> void:
	_wander(delta)


func _wander(delta: float) -> void:
	_wander_timer -= delta
	if _wander_timer <= 0.0 or global_position.distance_to(_wander_target) < 0.6:
		var now_ms: int = Time.get_ticks_msec()
		if now_ms - _wander_retry_ms >= 600:
			_wander_retry_ms = now_ms
			if not _pick_wander_target():
				_wander_timer = randf_range(1.0, 2.0)
	if _wander_target == Vector3.ZERO:
		move_horizontal(Vector3.ZERO, delta)
		return
	var dir: Vector3 = _wander_target - global_position
	dir.y = 0.0
	if dir.length_squared() < 0.01:
		move_horizontal(Vector3.ZERO, delta)
		return
	move_horizontal(dir.normalized(), delta, 0.35)


func _pick_wander_target() -> bool:
	for attempt in 10:
		var angle: float = randf() * TAU
		var radius: float = randf() * maxf(1.0, wander_radius)
		var tx: float = _home.x + cos(angle) * radius
		var tz: float = _home.z + sin(angle) * radius
		var h: float = _dry_height(tx, tz)
		if is_nan(h):
			continue
		_wander_target = Vector3(tx, h, tz)
		_wander_timer = randf_range(3.0, 7.0)
		return true
	return false


func _dry_height(x: float, z: float) -> float:
	var h: float = Terrain.height_at(x, z)
	if h <= Terrain.SEA_LEVEL:
		var sc: Vector3 = Terrain.spawn_center
		var dx: float = x - sc.x
		var dz: float = z - sc.z
		if dx * dx + dz * dz > Terrain.FLAT_RADIUS * Terrain.FLAT_RADIUS:
			return NAN
	if not is_inside_tree():
		return h
	for node in Actor._waters():
		if not is_instance_valid(node):
			continue
		if float(node.call("depth_at", Vector3(x, h, z))) >= 0.5:
			return NAN
	return h


func _is_wet_point(x: float, z: float) -> bool:
	return is_nan(_dry_height(x, z))


func _relocate_to_dry() -> bool:
	_dry_try_ms = Time.get_ticks_msec()
	for rad in [2.0, 3.5, 5.0, 6.5, 8.0]:
		for i in 8:
			var ang: float = float(i) * TAU / 8.0
			var x: float = global_position.x + cos(ang) * float(rad)
			var z: float = global_position.z + sin(ang) * float(rad)
			var h: float = _dry_height(x, z)
			if is_nan(h):
				continue
			global_position = Vector3(x, h, z)
			velocity.y = 0.0
			_home = global_position
			return true
	return false


func _attack(player: Actor) -> void:
	if damage <= 0.0 or _attack_timer > 0.0:
		return
	_attack_timer = attack_interval
	play_attack_anim()
	_play_attack_anim_ext()
	_play_sound(_sound_key(), -4.0)
	if player.needs != null:
		var dealt: float = damage
		if player.has_method("take_hit"):
			dealt = float(player.call("take_hit", damage))
		else:
			player.needs.damage(damage)
		Events.action_failed.emit("%s укусил вас на %d" % [display_name, int(round(dealt))])
		if player.has_method("flash_damage"):
			player.call("flash_damage")
		if player.has_method("push_from"):
			player.call("push_from", global_position, 2.0)


func _face(point: Vector3, delta: float) -> void:
	var dir: Vector3 = point - global_position
	dir.y = 0.0
	if dir.length_squared() > 0.001:
		rotate_visual_toward(dir, delta)


func _find_player() -> Actor:
	if _player_ref != null and is_instance_valid(_player_ref):
		return _player_ref
	_player_ref = null
	var node: Node = get_tree().get_first_node_in_group("player")
	if node is Actor:
		_player_ref = node as Actor
	return _player_ref


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	var data: Dictionary = super.get_save_data()
	data["species"] = String(species)
	data["health"] = health
	data["alive"] = _alive
	return data


func load_save_data(data: Dictionary) -> void:
	super.load_save_data(data)
	health = float(data.get("health", max_health))
	_alive = bool(data.get("alive", true))
	refresh_health_bar()
